---
name: onboard-repo
description: Scan a repository and produce a structured onboarding summary. Use when starting work in a new repo or when the user says "onboard", "explore this repo", or "what is this project".
disable-model-invocation: true
---

# Onboard Repo

Scan this repository and produce a structured onboarding summary.

## What to include

1. **Tech stack** — Language(s), framework(s), runtime version requirements.
2. **Directory layout** — Top-level structure with a one-line description of each directory.
3. **Entry points** — Where the application starts (main files, index files, route definitions).
4. **Package management** — Package manager, workspace configuration (if monorepo), key dependencies.
5. **Testing** — Test framework, run command, test file conventions, approximate coverage.
6. **Build & deploy** — Build tool, CI/CD pipeline, deployment targets.
7. **Code conventions** — Linter, formatter, naming patterns, commit conventions (infer from config files).

## Output format

Use a single markdown document with headers matching the sections above. Keep each section to 2-4 lines. Prefer bullet points over prose.

If a section cannot be determined from the repo contents, say "Not found" rather than guessing.

## How to gather this information

- Read README.md, CONTRIBUTING.md, and any docs/ directory.
- Inspect package.json (or equivalent) for scripts, dependencies, and workspaces.
- Check for config files: tsconfig.json, .eslintrc, .prettierrc, biome.json, Makefile, Dockerfile.
- Look at .github/workflows/ or equivalent CI config.
- Sample 2-3 source files to confirm conventions.
