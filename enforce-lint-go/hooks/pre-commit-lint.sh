#!/bin/bash
# Claude Code Hook: Block `git commit` if golangci-lint fails (PreToolUse on Bash).
set -euo pipefail

input=$(timeout 3 cat 2>/dev/null) || true

command_str=$(echo "$input" | jq -r '.tool_input.command // empty' 2>/dev/null) || true

# `git commit` anywhere in the command: after &&, ;, |, or a subshell paren,
# and with global options between (`git -C dir commit`, `git --no-pager commit`).
GIT_COMMIT_RE='(^|[;&|({[:space:]])git([[:space:]]+-[^[:space:]]+([[:space:]]+[^-[:space:]][^[:space:]]*)?)*[[:space:]]+commit([[:space:]]|$)'

if [[ "$command_str" =~ $GIT_COMMIT_RE ]]; then
    exec "$(dirname "$0")/go-lint.sh" <<< "$input"
fi
exit 0
