# agent-dotfiles

A Cursor-native starter kit for safer AI-assisted software development.

Rules, commands, skills, subagents, and hooks that improve how coding agents work in real codebases — monorepos, design systems, frontend platforms, and enterprise projects.

## Why this exists

AI coding agents are powerful but unpredictable. Without guardrails, they guess at project conventions, make sweeping changes without verification, and struggle with large or unfamiliar codebases.

This repo provides a reusable `.cursor/` directory that you can drop into any project to make agent behavior more predictable:

- **Rules** teach the agent how to behave (orient before acting, plan before coding, change incrementally).
- **Commands** give you structured prompts for common workflows (onboard, plan, implement, review).
- **Skills** package multi-step processes the agent can discover and follow automatically.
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
├── commands/       Slash commands (triggered with /command-name)
├── skills/         Multi-step workflows (auto-discovered by the agent)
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

### Commands

Commands are explicit actions you trigger with `/command-name` in Cursor.

| Command | What it does |
|---------|-------------|
| `/onboard-repo` | Scan the repo and produce a structured onboarding summary |
| `/make-plan` | Produce a scoped implementation plan for a given task |
| `/implement-scoped-change` | Execute a change with scope confirmation and verification |
| `/review-diff` | Review staged changes with a structured checklist |

### Skills

Skills are multi-step workflows the agent discovers automatically when relevant. Each lives in its own directory with a `SKILL.md` file.

| Skill | Trigger |
|-------|---------|
| `repo-onboarding` | First interaction with a codebase, or agent seems disoriented |
| `design-system-analysis` | Working with component libraries, design tokens, or theming |
| `safe-refactor` | Any refactoring request (rename, extract, move, restructure) |

### Subagents

Subagents are specialist personas the main agent delegates to. Each has a focused system prompt and isolated context.

| Agent | Role |
|-------|------|
| `verifier` | Post-change verification — checks the agent's own work |
| `repo-cartographer` | Codebase mapping — produces structural maps and dependency graphs |
| `design-system-reviewer` | Design system compliance — reviews token usage, API consistency, accessibility |

### Hooks

Lightweight shell scripts for checks around edit operations.

| Hook | Trigger | Purpose |
|------|---------|---------|
| `pre-edit-guard.sh` | Before editing a file | Warns if the file is a protected config, lock file, or CI workflow |
| `post-edit-summary.sh` | After completing edits | Prints a concise git-aware summary of what changed |

`hooks.json` maps hook events to scripts. Hooks are a convention in this repo, not a native Cursor lifecycle feature — see [Hooks note](#a-note-on-hooks).

## Cursor concepts explained

**Rules** (`.cursor/rules/*.mdc`) — Passive instructions the agent follows automatically. Applied based on file glob patterns or always. Think of them as `.editorconfig` for agent behavior.

**Commands** (`.cursor/commands/*.md`) — Prompt templates triggered explicitly by the developer. The filename becomes the slash command name. Like shell aliases for AI prompts.

**Skills** (`.cursor/skills/<name>/SKILL.md`) — Discoverable capability packages. The agent finds them based on the description field and follows the multi-step instructions. Like runbooks the agent can self-serve.

**Subagents** (`.cursor/agents/*.md`) — Separate AI personas with their own system prompt. The main agent delegates to them for specialized tasks. Like calling in a specialist during a project.

**Hooks** (`.cursor/hooks/`) — Shell scripts called around edit operations. Lightweight, composable, and safe.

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
- **Modify commands** — Edit the prompt templates in `.cursor/commands/` to match your team's review checklist or planning format.
- **Write new skills** — Add directories to `.cursor/skills/` for workflows specific to your stack (deployment, migration, data pipeline, etc.).
- **Tune subagent prompts** — Edit the system prompts in `.cursor/agents/` to reflect your project's standards.
- **Extend hooks** — Add new scripts to `.cursor/hooks/` and register them in `hooks.json`.

## A note on hooks

`.cursor/hooks/` and `hooks.json` are a convention established by this repo. Cursor does not currently have a native hook lifecycle for agent edit operations. The hook scripts work as standalone tools — you can call them manually, integrate them into git hooks, or reference them from rules and commands. They are designed to be useful regardless of whether Cursor adds native hook support.

## A note on subagents

Subagents (`.cursor/agents/`) are a newer Cursor feature. The delegation mechanism — when and how the main agent invokes a subagent — may evolve. The subagent definitions in this repo are written to be stable across changes: focused prompts, clear responsibilities, structured output formats.

## Portability

The `.cursor/` directory is Cursor-specific. For teams using other AI coding tools, `AGENTS.md` provides a portable alternative — it contains the same core principles in a format any agent runtime can read.

## License

Apache 2.0 — see [LICENSE](LICENSE).
