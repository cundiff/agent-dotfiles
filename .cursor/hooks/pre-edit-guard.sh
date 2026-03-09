#!/usr/bin/env bash
set -euo pipefail

# pre-edit-guard.sh
# Lightweight scope check before file edits.
# Intended to be called before an agent modifies a file.
#
# Usage: .cursor/hooks/pre-edit-guard.sh <filepath>
#
# Exit codes:
#   0 — safe to proceed
#   1 — protected file, agent should confirm with the user

# Basename patterns — matched against the filename only, not the full path.
# For path-based patterns, add a dedicated case block below.
PROTECTED_PATTERNS=(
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

file="${1:-}"

if [ -z "$file" ]; then
    echo "[pre-edit-guard] No file specified."
    exit 0
fi

filename=$(basename "$file")

for pattern in "${PROTECTED_PATTERNS[@]}"; do
    # shellcheck disable=SC2254
    case "$filename" in
        $pattern)
            echo "[pre-edit-guard] ⚠ Protected file: $file"
            echo "  This file affects build, CI, or security configuration."
            echo "  Confirm this edit is within the agreed scope before proceeding."
            exit 1
            ;;
    esac
done

case "$file" in
    .github/workflows/*)
        echo "[pre-edit-guard] ⚠ CI workflow file: $file"
        echo "  Changes to CI pipelines can have broad impact. Confirm scope."
        exit 1
        ;;
esac

echo "[pre-edit-guard] ✓ $file — no restrictions"
exit 0
