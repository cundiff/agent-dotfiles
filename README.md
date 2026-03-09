# agent-dotfiles

A Cursor-native starter kit for safer AI-assisted software development.

Rules, skills, subagents, and hooks that improve how coding agents work in real codebases — monorepos, design systems, frontend platforms, and enterprise projects.

## Why this exists

AI coding agents are powerful but unpredictable. Without guardrails, they guess at project conventions, make sweeping changes without verification, and struggle with large or unfamiliar codebases.

This repo provides a reusable `.cursor/` directory that you can drop into any project to make agent behavior more predictable:

- **Rules** teach the agent how to behave (orient before acting, plan before coding, change incrementally).
- **Skills** package workflows the agent can discover automatically or you can invoke as slash commands.
- **Subagents** provide specialist personas for verification, mapping, and design review.
- **Hooks** add lightweight checks around edit operations.

## Quick start

```bash
# Clone the repo
git clone https://github.com/cundiff/agent-dotfiles.git

# Copy .cursor/ into your project
cp -R agent-dotfiles/.cursor /path/to/your-project/

# Or use the bootstrap script
./agent-dotfiles/bootstrap.sh /path/to/your-project
```

The bootstrap script copies the `.cursor/` directory, makes hook scripts executable, and verifies the structure.

Optionally, copy `AGENTS.md` to your project root for compatibility with non-Cursor agent runtimes (Codex CLI, Aider, etc.).

## What's inside

```
.cursor/
├── rules/          Passive guardrails (auto-applied by the agent)
├── skills/         Workflows — auto-discovered or invoked as /slash-commands
├── agents/         Specialist subagents (delegated to by the main agent)
├── hooks/          Shell scripts for pre/post edit checks
└── hooks.json      Hook configuration
```

### Rules

Rules are applied automatically based on context. The agent reads them without any user action.

| File | Purpose |
|------|---------|
| `repo-discovery.mdc` | Orient in unfamiliar codebases before making changes |
| `planning-first.mdc` | Require a plan before implementing non-trivial changes |
| `safe-refactors.mdc` | Enforce incremental, verified refactoring |
| `demo-mode.mdc` | Verbose step-by-step mode for demos and onboarding (opt-in) |

Rules use the `.mdc` format with YAML frontmatter. Three are `alwaysApply: true` (active in every session). `demo-mode.mdc` is opt-in — activate it by mentioning "demo mode" in your prompt.

### Skills

Skills are portable capability packages. Each lives in its own directory with a `SKILL.md` file. The agent discovers them automatically based on context, or you can invoke them explicitly with `/skill-name`.

**Auto-discovered skills** — the agent activates these when it detects a relevant context:

| Skill | Trigger |
|-------|---------|
| `repo-onboarding` | First interaction with a codebase, or agent seems disoriented |
| `design-system-analysis` | Working with component libraries, design tokens, or theming |
| `safe-refactor` | Any refactoring request (rename, extract, move, restructure) |

**Slash command skills** — invoke these explicitly with `/name` in chat:

| Command | What it does |
|---------|-------------|
| `/onboard-repo` | Scan the repo and produce a structured onboarding summary |
| `/make-plan` | Produce a scoped implementation plan for a given task |
| `/implement-scoped-change` | Execute a change with scope confirmation and verification |
| `/review-diff` | Review staged changes with a structured checklist |

Slash command skills use `disable-model-invocation: true` so they only run when you explicitly invoke them. This matches how Cursor is converging commands and skills into a single system.

### Subagents

Subagents are specialist personas the main agent delegates to. Each has a focused system prompt and isolated context.

| Agent | Role |
|-------|------|
| `verifier` | Post-change verification — checks the agent's own work |
| `repo-cartographer` | Codebase mapping — produces structural maps and dependency graphs |
| `design-system-reviewer` | Design system compliance — reviews token usage, API consistency, accessibility |

### Hooks

Lightweight shell scripts for checks around edit operations.

| Hook | Event | Purpose |
|------|-------|---------|
| `pre-edit-guard.sh` | `preToolUse` (Write/Delete) | Blocks edits to protected files (lock files, CI configs, secrets) until the user explicitly approves |
| `post-edit-summary.sh` | `stop` | Prints a git-aware change summary when the agent loop completes |

`hooks.json` uses Cursor's native hook format. Scripts receive JSON via stdin and return JSON via stdout. Hook scripts require `jq` for JSON parsing. See [Cursor Hooks docs](https://cursor.com/docs/agent/hooks) for the full event reference.

## Cursor concepts explained

**Rules** (`.cursor/rules/*.mdc`) — Passive instructions the agent follows automatically. Applied based on file glob patterns or always. Think of them as `.editorconfig` for agent behavior.

**Skills** (`.cursor/skills/<name>/SKILL.md`) — Portable capability packages. The agent discovers them based on the `description` field and follows the multi-step instructions. Skills with `disable-model-invocation: true` act as explicit slash commands — only invoked when you type `/skill-name`. This is Cursor's unified model for both auto-discovered workflows and explicit commands.

**Subagents** (`.cursor/agents/*.md`) — Separate AI personas with their own system prompt and isolated context. The main agent delegates to them for specialized tasks. Like calling in a specialist during a project.

**Hooks** (`.cursor/hooks.json` + `.cursor/hooks/`) — Scripts triggered by Cursor's hook lifecycle (e.g., `preToolUse`, `afterFileEdit`, `stop`). They receive JSON via stdin and return JSON to stdout. Can allow, deny, or modify agent behavior.

## Example workflow

A typical session using these tools:

```
1. Open a new project in Cursor

2. /onboard-repo
   → Agent scans the repo using the repo-onboarding skill
   → Produces a structured summary: stack, structure, tests, conventions

3. "Add a useDebounce hook to the shared UI package"

4. /make-plan
   → Agent produces a scoped plan: files to create, order, test strategy
   → You review and say "go"

5. /implement-scoped-change
   → Agent confirms scope, implements the hook, runs lints and tests
   → Produces a change summary

6. /review-diff
   → Agent reviews the staged changes for correctness, security, style
   → Outputs a structured review with severity levels

7. Agent delegates to the verifier subagent for a final check
   → Verifier confirms changes match intent, tests pass, no side effects
```

## Ideal use cases

- **Monorepos** — Agent respects package boundaries, scopes changes correctly, checks cross-package deps. See [examples/monorepo.md](examples/monorepo.md).
- **Design systems** — Agent uses tokens, checks component API consistency, verifies accessibility. See [examples/design-system.md](examples/design-system.md).
- **Enterprise codebases** — Rules prevent destructive operations, enforce planning, and require verification.
- **Team onboarding** — New team members can use demo mode and `/onboard-repo` to understand a codebase quickly.
- **Pair programming** — Demo mode makes agent reasoning visible, useful when working alongside the AI.

## Customization

This is a starter kit. Adapt it to your project:

- **Add project-specific rules** — Create new `.mdc` files in `.cursor/rules/` for your language, framework, or team conventions.
- **Write new skills** — Add directories to `.cursor/skills/` for workflows specific to your stack. Use `disable-model-invocation: true` for explicit slash commands, or leave it off for auto-discovered workflows.
- **Tune subagent prompts** — Edit the system prompts in `.cursor/agents/` to reflect your project's standards.
- **Extend hooks** — Add new scripts to `.cursor/hooks/` and register them in `hooks.json`.

## A note on subagents

Subagents (`.cursor/agents/`) are a newer Cursor feature. The delegation mechanism — when and how the main agent invokes a subagent — may evolve. The subagent definitions in this repo are written to be stable across changes: focused prompts, clear responsibilities, structured output formats.

## Portability

The `.cursor/` directory is Cursor-specific. For teams using other AI coding tools, `AGENTS.md` provides a portable alternative — it contains the same core principles in a format any agent runtime can read.

## License

Apache 2.0 — see [LICENSE](LICENSE).
