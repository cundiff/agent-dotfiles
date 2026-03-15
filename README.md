# agent-dotfiles

A starter kit of guardrails and workflows for developers coding with AI agents.

Rules, skills, subagents, and hooks that make agent behavior more predictable — orient before acting, plan before coding, change incrementally, verify the work.

Supports **Cursor** and **Claude Code**.

## Why this exists

AI coding agents are powerful but unpredictable. Without guardrails, they guess at project conventions, make sweeping changes without verification, and skip the planning that prevents most mistakes.

This kit gives agents a behavioral contract they'll follow by default — without you having to explain it every session.

## Quick start

```bash
git clone https://github.com/cundiff/agent-dotfiles.git
./agent-dotfiles/bootstrap.sh /path/to/your-project
```

The bootstrap script prompts for your runtime (Cursor, Claude Code, or both), copies the relevant directory, and makes hook scripts executable.

### Cursor

```bash
./bootstrap.sh /path/to/your-project --runtime cursor
# Optionally: cp AGENTS.md /path/to/your-project/
```

### Claude Code

```bash
./bootstrap.sh /path/to/your-project --runtime claude-code
# Optionally: cp CLAUDE.md /path/to/your-project/
```

For **global** Claude Code use (all projects on this machine), copy `.claude/` to your home directory instead:

```bash
cp -R .claude ~/
cp CLAUDE.md ~/.claude/
chmod +x ~/.claude/hooks/*.sh
```

Then wire the hooks in `~/.claude/settings.json` (the `settings.json` in this repo uses relative paths — update to absolute paths for global use).

## What's inside

```
.cursor/                 Cursor runtime
├── rules/               Passive guardrails — applied automatically
├── skills/              Workflows — auto-discovered or /slash-commands
├── agents/              Specialist subagents
├── hooks/               Shell scripts for pre-edit checks
└── hooks.json           Hook configuration

.claude/                 Claude Code runtime
├── hooks/               Shell scripts for pre-edit checks
└── settings.json        Hook configuration

CLAUDE.md                Behavioral contract for Claude Code (project root)
AGENTS.md                Portable behavioral contract (any runtime)
```

### Rules (Cursor)

Applied automatically. The agent reads them without any user action.

| File | Purpose |
|------|---------|
| `repo-discovery.mdc` | Orient in unfamiliar codebases before making changes |
| `planning-first.mdc` | Require a plan before implementing non-trivial changes |
| `safe-refactors.mdc` | Enforce incremental, verified refactoring |

### Skills

Skills are invoked explicitly as `/slash-commands`, or auto-discovered by the agent based on context.

| Skill | How to invoke | What it does |
|-------|--------------|--------------|
| `onboard-repo` | `/onboard-repo` or automatic | Scan the repo and produce a structured onboarding summary |
| `make-plan` | `/make-plan` | Produce a scoped implementation plan before writing any code |
| `review-diff` | `/review-diff` | Review staged changes with a structured checklist (correctness, security, style, scope) |

### Subagents (Cursor)

Specialist personas the main agent delegates to.

| Agent | Role |
|-------|------|
| `verifier` | Post-implementation check — verifies the agent's own work against the original intent |

### Hooks

Shell scripts triggered by editor events. Identical protected-file logic, different wire protocol per runtime.

| Hook | Runtime | Event | Purpose |
|------|---------|-------|---------|
| `.cursor/hooks/pre-edit-guard.sh` | Cursor | `preToolUse` (Write/Delete) | Block edits to protected files |
| `.claude/hooks/pre-edit-guard.sh` | Claude Code | `PreToolUse` (Write/Edit/MultiEdit) | Block edits to protected files |

**Protected by default:** lock files, `.env` and secrets, CI/CD configs, `Dockerfile`, `Makefile`, `tsconfig.json`, `*.config.{js,ts,mjs}`, `.github/workflows/**`.

Both hooks require `jq`. The Cursor version returns `{"permission": "allow/deny"}`. The Claude Code version returns `{"continue": true/false, "stopReason": "..."}`.

## Example workflow

```
1. /onboard-repo
   → Structured summary: stack, entry points, test runner, conventions

2. Describe the task: "Add a useDebounce hook to the shared UI package"

3. /make-plan
   → Files to create/modify, order of operations, risks, verification strategy
   → Review and say "go"

4. Agent implements the change, runs lint and tests after each file

5. /review-diff
   → Structured review: correctness, error handling, security, testing, style, scope
   → Severity-labeled issues: critical / warning / nit

6. Agent delegates to verifier
   → Confirms changes match intent, no unintended side effects, tests pass
```

## CLAUDE.md vs AGENTS.md

**`CLAUDE.md`** is a working contract for Claude Code. It's loaded automatically from the project root (or `~/.claude/CLAUDE.md` globally) and covers orientation, planning, safe editing, protected files, and safety constraints.

**`AGENTS.md`** is a portable principles doc any agent runtime can read. Copy it to your project root if you're using a runtime other than Cursor or Claude Code.

## Customization

This is a starter kit — adapt it to your project:

- **Add project-specific rules** — New `.mdc` files in `.cursor/rules/` for your language, framework, or team conventions.
- **Write new skills** — Add directories to `.cursor/skills/` with a `SKILL.md`. Set `disable-model-invocation: true` for explicit slash commands.
- **Tune subagent prompts** — Edit `.cursor/agents/` markdown files to reflect your project's standards.
- **Extend hooks** — Add scripts to `.cursor/hooks/` or `.claude/hooks/` and register them in the respective config file.

## License

Apache 2.0 — see [LICENSE](LICENSE).
