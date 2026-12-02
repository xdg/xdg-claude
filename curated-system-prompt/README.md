# curated-system-prompt

A Claude Code plugin that injects a cut-down replacement for Claude Code's default system prompt at session start and on subagent dispatch. Use it with `--system-prompt "."`, which replaces the default prompt with a single period.

## What it does

On `SessionStart` and `SubagentStart`, the plugin's hook reads `hooks/references/curated-system-prompt.md` and injects it as `additionalContext`. The text keeps the default prompt's harness rules and drops the rest:

- **Trust boundaries:** system-reminders versus function results, hook output as user feedback, and how to treat `<pasted_content>`.
- **Actions and reporting:** respect permission denials, confirm hard-to-reverse or outward-facing actions, look before deleting, and report outcomes faithfully.
- **Privacy:** keep the user's personal and project details out of requests to outside services.
- **Pace:** act once you have enough information, and don't wrap up early because of context length.
- **Output:** terminal markdown and `file_path:line_number` references.

Tool definitions and CLAUDE.md content arrive through their own channels; this plugin does not replace them.

## Usage

```bash
claude --system-prompt "."
```

Without `--system-prompt`, the hook still fires and the curated text is added on top of the full default prompt, which duplicates most of it.

## Installation

```bash
claude plugin install curated-system-prompt@xdg-claude
```

Requires the `xdg-claude` marketplace to be added first; see the [top-level README](../README.md#installation).

`SubagentStart` is Claude Code-specific; on platforms that lack the event the hook is harmless and only the session-level injection fires.
