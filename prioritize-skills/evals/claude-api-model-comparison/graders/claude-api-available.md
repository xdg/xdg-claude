---
type: regex
pattern: '"skills":\[[^\]]*"claude-api"'
target: trace
---

Canary. `claude-api` is bundled with Claude Code, not a fixture. If it stops
appearing in the session's skill list, `no-skill-invoked` passes vacuously.
