---
name: safe-refactor
description: Perform safe, incremental refactoring with verification at each step. Use when the user requests a refactor, rename, extraction, or structural change to existing code.
---

# Safe Refactor

## When to activate

- User requests a refactoring (rename, extract, move, restructure)
- User asks to "clean up" or "improve" existing code
- Agent identifies code that needs restructuring to complete a task

## Pre-flight checks

Before any refactoring begins:

### 1. Assess test coverage

- Search for test files covering the code to be refactored.
- If tests exist, run them to establish a green baseline.
- If no tests exist, inform the user:
  > "No tests cover this code. Refactoring without tests increases risk. Options: (1) write tests first, (2) proceed carefully with manual verification, (3) skip the refactor."
- Do not proceed without acknowledgment if tests are missing.

### 2. Map the blast radius

- Search for all references to the symbols being changed.
- List every file that imports, calls, or extends the affected code.
- For monorepos, check cross-package references.
- Note any dynamic references (string-based imports, reflection, config files) that static search won't catch.

### 3. Create a mental checkpoint

State clearly:
- What the code looks like now
- What it should look like after
- Which files will be touched

## Execution

### 4. Make changes incrementally

One logical change per step:
- Rename a symbol → verify
- Move a function → update imports → verify
- Extract a module → re-export from original location → verify → remove re-export

Never batch multiple refactoring operations into a single edit.

### 5. Verify after each step

After each incremental change:
- Run the linter on modified files
- Run affected tests
- Confirm no type errors (if applicable)

If any verification fails, fix the issue before continuing. Do not accumulate broken state.

### 6. Handle renames carefully

When renaming symbols:
1. Find all references (grep for the symbol name)
2. Update the definition
3. Update all references
4. Search again to confirm zero remaining references to the old name
5. Check for string literals, comments, and documentation that reference the old name

## Post-refactor

### 7. Final verification

- Run the full test suite for affected packages
- Run the linter across all modified files
- Review the diff to confirm no unintended changes

### 8. Summary

Produce:
```
## Refactor summary
**What changed**: [description]
**Files modified**: [count] ([list])
**Tests**: [pass/fail] ([count] tests run)
**Breaking changes**: [none | description]
```
