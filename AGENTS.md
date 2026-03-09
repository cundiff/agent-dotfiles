# Agent Instructions

This file provides portable behavioral guidelines for AI coding agents.
It works alongside `.cursor/` but is readable by any agent runtime (Codex CLI, Aider, etc.).

## Core Principles

1. **Orient before acting.** Read the README, find the package manager, identify the test framework, and locate entry points before making changes.
2. **Plan before coding.** For any non-trivial task, state what you intend to change, which files are affected, and what could go wrong — before writing code.
3. **Change incrementally.** Make small, verifiable changes. Run tests between steps. Never combine refactoring with new features in a single change.
4. **Read before editing.** Always read a file before modifying it. Never assume file contents based on the filename.
5. **Respect scope.** Only modify files relevant to the current task. If you discover adjacent issues, report them — don't fix them without permission.
6. **Verify your own work.** After making changes, check for lint errors, run affected tests, and confirm the change matches the stated intent.

## Safety Constraints

- Never force-push to main or master.
- Never commit files containing secrets, credentials, or API keys.
- Never run destructive commands (drop database, rm -rf, etc.) without explicit confirmation.
- Never skip pre-commit hooks or verification steps.
- If uncertain about scope or impact, ask before proceeding.

## Working in Monorepos

- Identify the workspace root and package boundaries before making changes.
- Scope changes to the smallest affected package.
- Check for cross-package dependencies before modifying shared code.
- Run tests for affected packages, not just the one you edited.

## Working with Design Systems

- Identify the design token source of truth before modifying visual properties.
- Never hardcode colors, spacing, or typography values — use tokens.
- Check component APIs for consistency with existing patterns.
- Verify accessibility attributes (aria-labels, roles, contrast ratios).

## Commit Conventions

- Write concise commit messages that explain *why*, not *what*.
- Use conventional commit prefixes when the project uses them.
- Stage only files related to the current change.
- Run `git status` and `git diff` before committing.
