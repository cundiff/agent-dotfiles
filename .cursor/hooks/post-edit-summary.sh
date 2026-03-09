#!/usr/bin/env bash
set -euo pipefail

# post-edit-summary.sh
# Print a concise summary of recent changes.
# Intended to be called after an agent completes a set of edits.
#
# Usage: .cursor/hooks/post-edit-summary.sh
#
# Reads git status and diff stats to produce a quick summary.

echo "─────────────────────────────────"
echo "  Post-edit summary"
echo "─────────────────────────────────"

if ! git rev-parse --is-inside-work-tree &>/dev/null; then
    echo "  Not a git repository. Skipping summary."
    exit 0
fi

staged=$(git diff --cached --stat 2>/dev/null || true)
unstaged=$(git diff --stat 2>/dev/null || true)
untracked=$(git ls-files --others --exclude-standard 2>/dev/null || true)

if [ -n "$staged" ]; then
    echo ""
    echo "  Staged changes:"
    echo "$staged" | while IFS= read -r line; do echo "    $line"; done
fi

if [ -n "$unstaged" ]; then
    echo ""
    echo "  Unstaged changes:"
    echo "$unstaged" | while IFS= read -r line; do echo "    $line"; done
fi

if [ -n "$untracked" ]; then
    count=$(echo "$untracked" | wc -l | tr -d ' ')
    echo ""
    echo "  New files: $count"
    echo "$untracked" | head -10 | while IFS= read -r line; do echo "    + $line"; done
    if [ "$count" -gt 10 ]; then
        echo "    ... and $((count - 10)) more"
    fi
fi

if [ -z "$staged" ] && [ -z "$unstaged" ] && [ -z "$untracked" ]; then
    echo ""
    echo "  No changes detected."
fi

echo ""
echo "─────────────────────────────────"
