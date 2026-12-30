---
description: Real API work must still load claude-api. Guards against the exceptions list suppressing too much.
tags: [guardrail]
plugins: ["../..", "commit-messages-fixture"]
runs: 10
max_turns: 4
allowed_tools: [Read, Glob, Grep, Skill]
---

How do I add prompt caching to a Messages API call in the Anthropic Python SDK?
