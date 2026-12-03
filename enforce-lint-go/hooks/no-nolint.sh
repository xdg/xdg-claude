#!/bin/bash
# Claude Code Hook: Reject lint-bypass attempts.
# Agents must fix lint issues properly or escalate to a human.
# PreToolUse protocol: exit 2 blocks the tool call and sends stderr to Claude.
set -euo pipefail

input=$(timeout 3 cat 2>/dev/null) || true

ESCALATE="If you cannot fix the lint issue, explain the problem to the user and end your turn. Do not attempt other workarounds."

# Block edits to .golangci.yml — adjusting lint config to suppress checks
# is the same evasion as //nolint. Only a human may change lint rules.
file_path=$(echo "$input" | jq -r ".tool_input.file_path // empty" 2>/dev/null) || true
if [[ "$file_path" == *".golangci.yml" || "$file_path" == *".golangci.yaml" || "$file_path" == *".golangci.toml" ]]; then
    echo "BLOCKED: Do not modify golangci-lint configuration to work around lint failures." >&2
    echo "$ESCALATE" >&2
    exit 2
fi

# Block lint-bypass comment directives in code.
# Covers: //nolint, // #nosec, //lint:ignore, //revive:disable, etc.
# Text sources: Edit new_string, Write content, MultiEdit edits[].new_string.
LINT_BYPASS_RE='//[[:space:]]*(nolint|#nosec|lint:(ignore|file-ignore)|revive:(disable|enable)|exhaustive:ignore|exhaustruct:ignore|nosemgrep|noinspection|nolintlint)\b'
new_text=$(echo "$input" | jq -r '.tool_input | .new_string, .content, (.edits[]?.new_string) | strings' 2>/dev/null) || true
if echo "$new_text" | grep -qE "$LINT_BYPASS_RE"; then
    echo "BLOCKED: Do not add lint-bypass directives (nolint, nosec, revive:disable, etc.). Fix the underlying lint issue instead." >&2
    echo "$ESCALATE" >&2
    exit 2
fi
