---
name: review-diff
description: Review staged changes or the most recent commit with a structured checklist. Use when the user wants a code review of recent changes.
disable-model-invocation: true
---

# Review Diff

Review the current staged changes (or the most recent commit if nothing is staged).

## Review checklist

For each changed file, evaluate:

1. **Correctness** — Does the change do what it claims? Are there logic errors, off-by-one mistakes, or missing edge cases?
2. **Error handling** — Are errors caught and handled appropriately? Are there unhandled promise rejections, unchecked nulls, or silent failures?
3. **Security** — Any hardcoded secrets, SQL injection risks, XSS vectors, or unsafe deserialization?
4. **Testing** — Are there new or updated tests? If not, should there be?
5. **Style** — Does the change follow the project's existing conventions? Any inconsistent naming, formatting, or patterns?
6. **Scope** — Does the diff contain unrelated changes, debug logging, or commented-out code that should be removed?

## Output format

For each issue found:

```
[severity] file:line — description
```

Severity levels: `critical`, `warning`, `nit`

End with a one-line summary: number of issues by severity, and whether the change is ready to merge.

If the diff is clean, say so. Don't invent issues to fill space.
