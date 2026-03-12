---
name: onboard-repo
description: Scan an unfamiliar codebase and produce a structured onboarding summary. Use when starting work in a new repo, switching projects, when the agent seems disoriented about project structure, or when the user says "onboard" or "explore this repo".
---

# Onboard Repo

Systematically discover a repository's structure, conventions, and toolchain. Produce a concise onboarding summary.

## Steps

### 1. Identify project type

Read the root directory and classify:
- **Language/runtime**: Check file extensions, config files (tsconfig.json, Cargo.toml, pyproject.toml, go.mod)
- **Framework**: Look for framework config (next.config, vite.config, angular.json, remix.config)
- **Project shape**: Monorepo (workspaces field, packages/, apps/) vs single package

### 2. Read foundational files

In this order:
1. `README.md` and any CONTRIBUTING guide
2. `package.json` (or equivalent) — dependencies, scripts, workspaces
3. Linter/formatter config (eslint, prettier, biome, ruff)
4. CI config (.github/workflows, .gitlab-ci.yml, Jenkinsfile)
5. `AGENTS.md`, `.cursor/rules/`, `.cursor/skills/` — existing agent instructions and conventions

### 3. Map directory structure

Produce a tree of top-level directories with one-line descriptions. For monorepos, list packages with their purpose.

### 4. Identify test patterns

- Framework: jest, vitest, pytest, go test, cargo test
- File convention: `*.test.ts`, `*.spec.ts`, `__tests__/`, `tests/`
- Run command: extract from package.json scripts or Makefile

### 5. Document conventions

Note what you discover:
- Naming patterns (kebab-case files, PascalCase components)
- Import style (absolute vs relative, path aliases)
- Build tool (vite, webpack, turbopack, esbuild)
- API patterns (REST, GraphQL, tRPC)

If a convention cannot be determined from config files, say "Not found" rather than guessing.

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

Adapt the template to the project type. Drop sections that don't apply rather than printing "Not found" for every one. Keep the summary under 40 lines. Prefer bullet points over prose.
