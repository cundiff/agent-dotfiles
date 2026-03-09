#!/usr/bin/env bash
set -euo pipefail

# post-edit-summary.sh
# Cursor stop hook — prints a concise summary of changes when the agent loop ends.
#
# Receives JSON via stdin from Cursor's hook system (status, loop_count).
# Outputs to stderr for visibility (stdout is reserved for JSON response to Cursor).

input=$(cat)

status=$(echo "$input" | jq -r '.status // "unknown"')

# Only summarize on completed runs, not aborts or errors.
if [ "$status" != "completed" ]; then
    echo '{}' 
    exit 0
fi

summary=""

if git rev-parse --is-inside-work-tree &>/dev/null; then
    staged=$(git diff --cached --shortstat 2>/dev/null || true)
    unstaged=$(git diff --shortstat 2>/dev/null || true)
    untracked_count=$(git ls-files --others --exclude-standard 2>/dev/null | wc -l | tr -d ' ')

    if [ -n "$staged" ]; then
        summary+="Staged:${staged}. "
    fi
    if [ -n "$unstaged" ]; then
        summary+="Unstaged:${unstaged}. "
    fi
    if [ "$untracked_count" -gt 0 ]; then
        summary+="New files: ${untracked_count}. "
    fi
    if [ -z "$summary" ]; then
        summary="No changes detected."
    fi
else
    summary="Not a git repository."
fi

# Log to stderr for developer visibility.
echo "[post-edit-summary] $summary" >&2

echo '{}'
exit 0
