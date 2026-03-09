#!/usr/bin/env bash
set -euo pipefail

# bootstrap.sh — Set up agent-dotfiles in a target project or verify the current repo.
#
# Usage:
#   ./bootstrap.sh              # Verify this repo's structure
#   ./bootstrap.sh /path/to/project  # Copy .cursor/ into a target project

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_CURSOR="$SCRIPT_DIR/.cursor"

verify_structure() {
    local base="$1"
    local missing=0

    local dirs=(
        ".cursor/rules"
        ".cursor/commands"
        ".cursor/skills"
        ".cursor/agents"
        ".cursor/hooks"
    )

    local files=(
        ".cursor/hooks.json"
    )

    echo "Verifying structure in: $base"
    echo ""

    for dir in "${dirs[@]}"; do
        if [ -d "$base/$dir" ]; then
            echo "  [ok] $dir/"
        else
            echo "  [missing] $dir/"
            missing=1
        fi
    done

    for file in "${files[@]}"; do
        if [ -f "$base/$file" ]; then
            echo "  [ok] $file"
        else
            echo "  [missing] $file"
            missing=1
        fi
    done

    echo ""
    return $missing
}

copy_to_target() {
    local target="$1"

    if [ ! -d "$target" ]; then
        echo "Error: Target directory does not exist: $target"
        exit 1
    fi

    if [ -d "$target/.cursor" ]; then
        echo "Warning: $target/.cursor already exists."
        read -rp "Overwrite? (y/N) " confirm
        if [[ "$confirm" != [yY] ]]; then
            echo "Aborted."
            exit 0
        fi
    fi

    cp -R "$SOURCE_CURSOR" "$target/.cursor"
    chmod +x "$target/.cursor/hooks/"*.sh 2>/dev/null || true

    echo "Copied .cursor/ to $target"
    echo ""
    verify_structure "$target"
    echo "Done. You can also copy AGENTS.md if your toolchain supports it:"
    echo "  cp $SCRIPT_DIR/AGENTS.md $target/"
}

main() {
    echo "agent-dotfiles bootstrap"
    echo "========================"
    echo ""

    if [ $# -eq 0 ]; then
        if verify_structure "$SCRIPT_DIR"; then
            echo "Structure is valid."
        else
            echo "Some items are missing. Run the full setup or check the repo."
            exit 1
        fi

        chmod +x "$SCRIPT_DIR/.cursor/hooks/"*.sh 2>/dev/null || true
        echo "Hook scripts are executable."
    else
        copy_to_target "$1"
    fi
}

main "$@"
