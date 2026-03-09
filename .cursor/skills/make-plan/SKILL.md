---
name: make-plan
description: Produce a scoped implementation plan before writing any code. Use when the user describes a task and wants a plan before implementation.
disable-model-invocation: true
---

# Make Plan

Given the task described, produce a scoped implementation plan before writing any code.

## Plan structure

1. **Goal** — One sentence describing what this change accomplishes.
2. **Files to modify** — List each file with a brief note on what changes.
3. **Files to create** — List any new files with their purpose.
4. **Order of operations** — Numbered steps in the order they should be executed, with reasoning for the sequence.
5. **Risks** — What could break, what assumptions are being made, edge cases to watch for.
6. **Verification** — How to confirm the change works (specific tests to run, endpoints to hit, things to visually check).

## Constraints

- Be specific. Name files, functions, and line ranges where possible.
- If the task is ambiguous, list your assumptions and ask for clarification before proceeding.
- If the change affects multiple packages in a monorepo, note cross-package impacts.
- Keep the plan under 30 lines. This is a checklist, not a design document.

## After planning

Wait for confirmation before implementing. If I say "go", execute the plan step by step.
