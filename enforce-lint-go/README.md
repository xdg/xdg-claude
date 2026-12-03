# enforce-lint-go

Enforce `golangci-lint` discipline in Claude Code sessions on Go projects.

## What it does

Three hooks:

- **Stop → `go-lint.sh`.** When Claude finishes a turn, find every changed Go file (staged, unstaged, or untracked), group them by their nearest ancestor `go.mod`, and run `golangci-lint run --new-from-rev=HEAD ./...` once per module directory. Only issues introduced since `HEAD` count; existing lint debt in a touched module does not. On failure, block with the per-module lint output so Claude must fix issues before stopping. Works for root-level Go, single-subdir layouts (e.g. `backend/`), and multi-module monorepos with no configuration.
  - **Loop guard:** Claude gets one forced continuation per stop. If lint still fails after that attempt, the stop goes through and you see a warning, so Claude can always end its turn to escalate.
- **PreToolUse `Bash` → `pre-commit-lint.sh`.** Intercept any command that runs `git commit`, including `git add -A && git commit ...` and `git -C dir commit ...`, and run the same lint check. Failures deny the command.
- **PreToolUse `Edit|Write|MultiEdit` → `no-nolint.sh`.** Block two evasions:
  - Edits to `.golangci.yml` / `.golangci.yaml` / `.golangci.toml`.
  - Adding bypass directives in code: `//nolint`, `// #nosec`, `//lint:ignore`, `//revive:disable`, `//exhaustive:ignore`, `//exhaustruct:ignore`, `//nosemgrep`, `//noinspection`, `//nolintlint`.

Both blocks tell Claude to explain the problem to the user and end its turn rather than work around the failure.

## Requirements

- `golangci-lint` on `PATH` (the Stop / pre-commit hook skips linting and shows a notice if missing).
- `jq` on `PATH`.
- Run inside a git working tree.

## Install

Install per-project, not globally. The hooks fire on every Stop, Bash, and Edit/Write call — running `golangci-lint` and applying Go-specific bypass-directive rules in a Python or JS repo is at best wasted work and at worst confusing failures.

From the project root:

```
claude plugin marketplace add xdg-dev/xdg-claude --scope project
claude plugin install enforce-lint-go@xdg-claude --scope project
```

Both commands write to the repo's `.claude/settings.json`. Commit it so the whole team picks the plugin up automatically.

Equivalent in-session: `/plugin marketplace add xdg-dev/xdg-claude` then `/plugin install enforce-lint-go@xdg-claude` -- but the interactive `/plugin install` defaults to `user` scope (machine-wide), which you do **not** want for a language-specific enforcement plugin. Stick to the CLI with `--scope project`, or edit `.claude/settings.json` directly:

```json
{
  "enabledPlugins": {
    "enforce-lint-go@xdg-claude": true
  }
}
```
