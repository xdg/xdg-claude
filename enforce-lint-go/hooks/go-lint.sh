#!/bin/bash
# Claude Code Hook: Run golangci-lint in every Go module touched by current changes.
# Used for both Stop (instruct to fix) and PreToolUse/git commit (block commit).
#
# Discovery: find changed .go files (staged, unstaged, untracked), walk up from
# each to the nearest ancestor go.mod, dedupe, lint each module from its own dir.
# This handles root-level Go, single-subdir layouts (e.g. backend/), and
# multi-module monorepos with no configuration.
#
# Only issues introduced since HEAD count, so pre-existing lint debt in a
# touched module doesn't hold Claude hostage.
#
# Loop guard: on Stop, Claude gets one forced continuation to fix issues. If
# lint still fails when stop_hook_active is set, the stop goes through with a
# warning to the user, so Claude can always escalate by ending its turn.
set -euo pipefail

input=$(timeout 3 cat 2>/dev/null) || true
event=$(echo "$input" | jq -r '.hook_event_name // empty' 2>/dev/null) || true
stop_hook_active=$(echo "$input" | jq -r '.stop_hook_active // false' 2>/dev/null) || true

# allow [notice]: let the action proceed, optionally showing the user a notice.
allow() {
    if [ -n "${1:-}" ]; then
        jq -n --arg m "$1" '{systemMessage: $m}'
    fi
    exit 0
}

# deny <reason>: refuse the action and send reason to Claude, in the output
# format the calling event expects.
deny() {
    if [ "$event" = "PreToolUse" ]; then
        jq -n --arg r "$1" '{hookSpecificOutput: {hookEventName: "PreToolUse", permissionDecision: "deny", permissionDecisionReason: $r}}'
    elif [ "$stop_hook_active" = "true" ]; then
        allow "enforce-lint-go: golangci-lint still reports issues after Claude's fix attempt; allowing stop to avoid a loop."
    else
        jq -n --arg r "$1" '{decision: "block", reason: $r}'
    fi
    exit 0
}

# Anchor at repo root so paths returned by git are interpretable.
repo_root=$(git rev-parse --show-toplevel 2>/dev/null) || allow
cd "$repo_root"

changed_files=$(
    {
        git diff --name-only --diff-filter=ACM 2>/dev/null | grep '\.go$' || true
        git diff --cached --name-only --diff-filter=ACM 2>/dev/null | grep '\.go$' || true
        git ls-files --other --exclude-standard 2>/dev/null | grep '\.go$' || true
    } | sort -u
)

[ -z "$changed_files" ] && allow

file_count=$(echo "$changed_files" | wc -l | tr -d ' ')

# Walk up from each changed file to its nearest ancestor go.mod directory.
# Output module dirs (relative to repo root), deduped.
module_dirs=$(
    while IFS= read -r f; do
        [ -z "$f" ] && continue
        dir=$(dirname "$f")
        while :; do
            if [ -f "$dir/go.mod" ]; then
                echo "$dir"
                break
            fi
            [ "$dir" = "." ] && break
            parent=$(dirname "$dir")
            [ "$parent" = "$dir" ] && break
            dir=$parent
        done
    done <<< "$changed_files" | sort -u
)

[ -z "$module_dirs" ] && allow "enforce-lint-go: $file_count changed Go file(s) but no enclosing go.mod found; skipping lint"

command -v golangci-lint >/dev/null 2>&1 || allow "enforce-lint-go: golangci-lint not found on PATH; skipping lint"

lint_args=(run)
# A repo with no commits has no HEAD to diff against; lint everything.
if git rev-parse --verify --quiet HEAD >/dev/null; then
    lint_args+=(--new-from-rev=HEAD)
fi

aggregate_output=""
aggregate_exit=0
while IFS= read -r mod_dir; do
    [ -z "$mod_dir" ] && continue
    out=""
    code=0
    out=$(cd "$mod_dir" && golangci-lint "${lint_args[@]}" ./... 2>&1) || code=$?
    if [ "$code" -ne 0 ]; then
        aggregate_exit=$code
        if [ -n "$aggregate_output" ]; then
            aggregate_output+=$'\n\n'
        fi
        aggregate_output+="=== $mod_dir ==="$'\n'"$out"
    fi
done <<< "$module_dirs"

mod_count=$(echo "$module_dirs" | wc -l | tr -d ' ')

if [ "$aggregate_exit" -ne 0 ]; then
    deny "golangci-lint found issues across $mod_count module(s) covering $file_count changed Go file(s). Fix these before continuing:

$aggregate_output"
fi
allow
