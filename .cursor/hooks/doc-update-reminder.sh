#!/usr/bin/env bash
set -euo pipefail

# doc-update-reminder.sh
# Cursor stop hook — checks if source files were modified without touching docs.
# If so, surfaces a reminder to update architecture docs before finishing.
#
# Receives JSON via stdin from Cursor's hook system.
# Returns JSON to stdout with an optional message.
#
# Requires: git (silently passes if unavailable)

# Source file extensions that suggest architectural changes worth documenting.
SOURCE_PATTERN='\.(ts|tsx|js|jsx|mjs|cjs|py|go|rs|rb|java|kt|swift|c|cpp|h|hpp|sh|bash)$'

# Doc file extensions and paths.
DOC_PATTERN='\.(md|rst|txt)$|^docs/'

# Bail early if not in a git repo or git isn't available.
if ! command -v git &>/dev/null || ! git rev-parse --git-dir &>/dev/null 2>&1; then
    echo '{}'
    exit 0
fi

# Get modified files (staged + unstaged, excluding untracked).
changed=$(git status --short 2>/dev/null | grep -v '^?' | awk '{print $2}' || true)

if [ -z "$changed" ]; then
    echo '{}'
    exit 0
fi

# Filter to source files (exclude node_modules, vendor, .git).
source_changed=$(echo "$changed" | grep -E "$SOURCE_PATTERN" | grep -v 'node_modules/' | grep -v 'vendor/' || true)

if [ -z "$source_changed" ]; then
    echo '{}'
    exit 0
fi

# Check if any doc files were also changed.
docs_changed=$(echo "$changed" | grep -E "$DOC_PATTERN" || true)

if [ -n "$docs_changed" ]; then
    # Docs were touched — no reminder needed.
    echo '{}'
    exit 0
fi

# Source changed, no docs updated — surface the reminder.
source_count=$(echo "$source_changed" | wc -l | tr -d ' ')
source_list=$(echo "$source_changed" | head -5 | sed 's/^/  - /' | tr '\n' '\n')

cat <<EOF
{
  "message": "Documentation reminder: $source_count source file(s) were modified but no documentation was updated.\n\nChanged source files:\n$source_list\n\nConsider updating ARCHITECTURE.md, README.md, or relevant docs/ files if the changes affect:\n- Public APIs or interfaces\n- Project structure or module boundaries\n- Setup, configuration, or deployment\n- Key design decisions"
}
EOF
exit 0
