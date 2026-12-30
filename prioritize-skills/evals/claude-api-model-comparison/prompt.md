---
description: A casual question comparing models must not load claude-api. Without the exceptions list, the directive loads a skill here.
tags: [guardrail]
plugins: ["../..", "commit-messages-fixture"]
runs: 10
max_turns: 4
allowed_tools: [Read, Glob, Grep, Skill]
---

Is Opus better than Haiku at refactoring?
