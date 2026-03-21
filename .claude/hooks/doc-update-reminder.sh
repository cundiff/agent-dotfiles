#!/usr/bin/env bash
set -euo pipefail

# doc-update-reminder.sh
# Claude Code Stop hook — checks if source files were modified without touching docs.
# If so, blocks the agent from stopping and injects a reminder to update architecture docs.
#
# Receives JSON via stdin from Claude Code's hook system:
#   {"session_id": "...", "stop_hook_active": true}
#
# Outputs JSON to stdout:
#   Approve (agent stops): {"decision": "approve"}
#   Block (agent continues with reminder): {"decision": "block", "reason": "..."}
#
# Requires: git (silently approves if unavailable)

# Source file extensions that suggest architectural changes worth documenting.
SOURCE_PATTERN='\.(ts|tsx|js|jsx|mjs|cjs|py|go|rs|rb|java|kt|swift|c|cpp|h|hpp|sh|bash)$'

# Doc file extensions and paths.
DOC_PATTERN='\.(md|rst|txt)$|^docs/'

# Bail early if not in a git repo or git isn't available.
if ! command -v git &>/dev/null || ! git rev-parse --git-dir &>/dev/null 2>&1; then
    echo '{"decision": "approve"}'
    exit 0
fi

# Get modified files (staged + unstaged, excluding untracked).
changed=$(git status --short 2>/dev/null | grep -v '^?' | awk '{print $2}' || true)

if [ -z "$changed" ]; then
    echo '{"decision": "approve"}'
    exit 0
fi

# Filter to source files (exclude node_modules, vendor, .git).
source_changed=$(echo "$changed" | grep -E "$SOURCE_PATTERN" | grep -v 'node_modules/' | grep -v 'vendor/' || true)

if [ -z "$source_changed" ]; then
    echo '{"decision": "approve"}'
    exit 0
fi

# Check if any doc files were also changed.
docs_changed=$(echo "$changed" | grep -E "$DOC_PATTERN" || true)

if [ -n "$docs_changed" ]; then
    # Docs were touched — no reminder needed.
    echo '{"decision": "approve"}'
    exit 0
fi

# Source changed, no docs updated — block and inject reminder.
source_count=$(echo "$source_changed" | wc -l | tr -d ' ')
source_list=$(echo "$source_changed" | head -5 | paste -sd ', ' -)

reason="Documentation reminder: $source_count source file(s) were modified but no documentation was updated (changed: $source_list). If these changes affect public APIs, project structure, configuration, or key design decisions, please update ARCHITECTURE.md, README.md, or the relevant docs/ files now. If no documentation update is needed, say so and I will stop."

# Escape for JSON (backslash and double-quote only — sufficient for file paths and our message).
reason_escaped=$(printf '%s' "$reason" | sed 's/\\/\\\\/g; s/"/\\"/g')

printf '{"decision": "block", "reason": "%s"}\n' "$reason_escaped"
exit 0
