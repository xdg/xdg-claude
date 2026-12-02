#!/usr/bin/env bash
# SessionStart / SubagentStart hook: inject the curated system prompt.

CONTENT_FILE="${CLAUDE_PLUGIN_ROOT}/hooks/references/curated-system-prompt.md"

if [[ ! -f "$CONTENT_FILE" ]]; then
  echo "Error: curated-system-prompt.md not found at $CONTENT_FILE" >&2
  exit 1
fi

EVENT=$(jq -r '.hook_event_name // empty')

if [[ -z "$EVENT" ]]; then
  echo "Error: hook_event_name missing from stdin" >&2
  exit 1
fi

cat <<JSON
{
  "hookSpecificOutput": {
    "hookEventName": "$EVENT",
    "additionalContext": $(jq -Rs . < "$CONTENT_FILE")
  }
}
JSON
