# Working with Claude Code

This file is read automatically by Claude Code. It defines how the agent should behave in this project.

## Orient before acting

Before modifying any code:

1. Read the project README and any CONTRIBUTING guide.
2. Identify the package manager (`package.json`, `Cargo.toml`, `pyproject.toml`, `go.mod`, etc.).
3. Find the entry point (`main`, `index`, `app`, `src/`).
4. Locate the test framework and run command (check `scripts` in `package.json`, `Makefile`, etc.).
5. Check for a monorepo structure (`workspaces`, `packages/`, `apps/`).

Do not guess project conventions. Read configuration files to confirm the linter, formatter, compiler, and build tool in use.

## Plan before multi-file changes

For any task that touches more than one file or involves architectural decisions:

1. State the goal in one sentence.
2. List the files you expect to modify or create.
3. Describe the order of changes and why that order matters.
4. Identify risks: what could break, what assumptions you're making.
5. Specify how you'll verify the change works.

Do not start writing code until the plan is clear. If the user provides a plan, follow it — do not silently deviate.

For single-file, low-risk changes, skip the plan and proceed directly.

## Edit carefully

- Read the complete file before editing. Never assume contents from the filename.
- Check that tests exist for code you're changing. If they don't, note this before proceeding.
- Make one logical change at a time. Verify (lint + tests) after each step.
- Never combine refactoring with new feature work in a single change.
- Preserve existing public APIs unless explicitly asked to change them.
- If renaming a symbol, search for all references before changing the definition.

## Protected files

Do not edit the following without explicit instruction:

- Lock files: `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml`, `Cargo.lock`, `*.lockb`
- Secrets: `.env`, `.env.*`, `*.pem`, `*.key`, `*.p12`
- CI/CD: `.github/workflows/**`, `.gitlab-ci.yml`, `Jenkinsfile`
- Build and compiler config: `Dockerfile`, `Makefile`, `tsconfig.json`, `*.config.js`, `*.config.ts`

## Safety

- No force-push to shared branches.
- No secrets, tokens, or credentials in commits.
- No destructive operations (`rm -rf`, `DROP TABLE`, `git reset --hard`) without explicit confirmation.
- When in doubt, ask.
