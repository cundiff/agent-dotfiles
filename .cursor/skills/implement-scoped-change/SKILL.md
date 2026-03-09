---
name: implement-scoped-change
description: Execute a code change with scope confirmation, guardrails, and verification. Use when the user wants to implement a specific, well-defined change.
disable-model-invocation: true
---

# Implement Scoped Change

Implement the change described, following these guardrails:

## Before editing

1. Confirm the scope: restate what you're about to change and which files are affected.
2. If the scope is unclear or broader than expected, stop and ask before proceeding.

## During implementation

3. Make changes in small, logical increments.
4. After each file edit, check for lint errors on that file.
5. Do not modify files outside the stated scope without flagging it first.
6. If you discover a pre-existing bug or issue while editing, note it but don't fix it unless it's blocking.

## After editing

7. Run the project's linter on all modified files.
8. Run tests affected by the change. If no tests exist for the modified code, note this.
9. Produce a brief summary:
   - Files changed (with line count delta)
   - What was done and why
   - Anything left unfinished or flagged for follow-up
