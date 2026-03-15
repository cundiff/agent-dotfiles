#!/usr/bin/env bash
set -euo pipefail

# pre-edit-guard.sh
# Claude Code PreToolUse hook — checks if a file is protected before Write, Edit, MultiEdit, or NotebookEdit.
#
# Receives JSON via stdin from Claude Code's hook system:
#   {"session_id": "...", "tool_name": "Write", "tool_input": {"file_path": "..."}}
#
# Outputs JSON to stdout:
#   Allow: {"continue": true}
#   Block: {"continue": false, "stopReason": "..."}
#
# Requires: jq

input=$(cat)

file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

if [ -z "$file_path" ]; then
    echo '{"continue": true}'
    exit 0
fi

filename=$(basename "$file_path")

# Basename patterns — matched against the filename only.
PROTECTED_BASENAMES=(
    "*.lock"
    "*.lockb"
    "package-lock.json"
    "yarn.lock"
    "pnpm-lock.yaml"
    "bun.lockb"
    ".env"
    ".env.*"
    "*.pem"
    "*.key"
    ".gitlab-ci.yml"
    "Jenkinsfile"
    "Dockerfile"
    "docker-compose*.yml"
    "Makefile"
    "tsconfig.json"
    "*.config.js"
    "*.config.ts"
    "*.config.mjs"
)

for pattern in "${PROTECTED_BASENAMES[@]}"; do
    # shellcheck disable=SC2254
    case "$filename" in
        $pattern)
            echo "{\"continue\": false, \"stopReason\": \"Protected file: $file_path is a build, CI, or security config. Ask the user for explicit permission before editing.\"}"
            exit 0
            ;;
    esac
done

# Path-based patterns for directories.
case "$file_path" in
    */.github/workflows/*)
        echo "{\"continue\": false, \"stopReason\": \"Protected file: $file_path is a CI workflow file. Changes to CI pipelines can have broad impact. Ask the user for explicit permission before editing.\"}"
        exit 0
        ;;
esac

echo '{"continue": true}'
exit 0
