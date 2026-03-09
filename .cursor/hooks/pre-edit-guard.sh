#!/usr/bin/env bash
set -euo pipefail

# pre-edit-guard.sh
# Cursor preToolUse hook — checks if a file is protected before Write or Delete.
#
# Receives JSON via stdin from Cursor's hook system.
# Returns JSON to stdout with permission decision.
#
# Requires: jq

input=$(cat)

file_path=$(echo "$input" | jq -r '.tool_input.path // .tool_input.file_path // empty')

if [ -z "$file_path" ]; then
    echo '{"permission": "allow"}'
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
            cat <<EOF
{
  "permission": "deny",
  "user_message": "Blocked: $file_path is a protected file (build/CI/security config).",
  "agent_message": "This file is protected by pre-edit-guard. It affects build, CI, or security configuration. Ask the user for explicit permission before retrying this edit."
}
EOF
            exit 0
            ;;
    esac
done

# Path-based patterns for directories.
case "$file_path" in
    */.github/workflows/*)
        cat <<EOF
{
  "permission": "deny",
  "user_message": "Blocked: $file_path is a CI workflow file. Changes to CI pipelines can have broad impact.",
  "agent_message": "This is a CI workflow file protected by pre-edit-guard. Changes to CI pipelines can have broad impact. Ask the user for explicit permission before retrying this edit."
}
EOF
        exit 0
        ;;
esac

echo '{"permission": "allow"}'
exit 0
