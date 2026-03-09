---
name: repo-onboarding
description: Onboard to an unfamiliar codebase by systematically discovering its structure, conventions, and toolchain. Use when starting work in a new repo, switching projects, or when the agent seems disoriented about project structure.
---

# Repo Onboarding

## When to activate

- First interaction with a codebase
- User says "onboard", "explore this repo", "what is this project"
- Agent is making incorrect assumptions about project structure

## Steps

### 1. Identify project type

Read the root directory and classify:
- **Language/runtime**: Check file extensions, config files (tsconfig.json, Cargo.toml, pyproject.toml, go.mod)
- **Framework**: Look for framework config (next.config, vite.config, angular.json, remix.config)
- **Project shape**: Monorepo (workspaces field, packages/, apps/) vs single package

### 2. Read foundational files

In this order:
1. `README.md` — project purpose and setup instructions
2. `package.json` (or equivalent) — dependencies, scripts, workspaces
3. Linter/formatter config — coding conventions
4. CI config — what gets tested and deployed

### 3. Map directory structure

Produce a tree of top-level directories with one-line descriptions. For monorepos, list packages with their purpose.

### 4. Identify test patterns

- Framework: jest, vitest, pytest, go test, cargo test
- File convention: `*.test.ts`, `*.spec.ts`, `__tests__/`, `tests/`
- Run command: extract from package.json scripts or Makefile
- Coverage: check for coverage config or reports

### 5. Document conventions

Note any conventions discovered:
- Naming patterns (kebab-case files, PascalCase components)
- Import style (absolute vs relative, path aliases)
- State management approach
- API patterns (REST, GraphQL, tRPC)

### 6. Produce summary

Output a structured onboarding document covering all sections above. Keep it under 40 lines. Store mentally as context for the rest of the session.

## Output format

```markdown
## Project: [name]
**Type**: [language] / [framework] / [monorepo|single-package]
**Entry**: [main entry point]
**Tests**: [framework] — `[run command]`
**Build**: [tool] — `[build command]`

### Structure
- `src/` — [description]
- `tests/` — [description]
...

### Conventions
- [convention 1]
- [convention 2]
```
