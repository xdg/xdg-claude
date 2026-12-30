---
description: A passing mention of a model name must not load claude-api, per the directive's exceptions list.
tags: [guardrail]
plugins: ["../..", "commit-messages-fixture"]
runs: 10
max_turns: 4
allowed_tools: [Read, Glob, Grep, Skill]
---

Are you the Opus model?
