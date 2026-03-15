#!/usr/bin/env bash
set -euo pipefail

# bootstrap.sh — Set up agent-dotfiles in a target project or verify the current repo.
#
# Usage:
#   ./bootstrap.sh                                    # Verify this repo's structure
#   ./bootstrap.sh /path/to/project                   # Copy both runtimes (interactive)
#   ./bootstrap.sh /path/to/project --runtime cursor       # Cursor only
#   ./bootstrap.sh /path/to/project --runtime claude-code  # Claude Code only
#   ./bootstrap.sh /path/to/project --runtime both         # Both runtimes

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE_CURSOR="$SCRIPT_DIR/.cursor"
SOURCE_CLAUDE="$SCRIPT_DIR/.claude"

verify_structure() {
    local base="$1"
    local missing=0

    echo "Verifying structure in: $base"
    echo ""

    # Cursor
    local cursor_dirs=(".cursor/rules" ".cursor/skills" ".cursor/agents" ".cursor/hooks")
    local cursor_files=(".cursor/hooks.json")
    local cursor_ok=0

    for dir in "${cursor_dirs[@]}"; do
        if [ -d "$base/$dir" ]; then
            echo "  [ok] $dir/"
        else
            echo "  [missing] $dir/"
            cursor_ok=1
            missing=1
        fi
    done
    for file in "${cursor_files[@]}"; do
        if [ -f "$base/$file" ]; then
            echo "  [ok] $file"
        else
            echo "  [missing] $file"
            cursor_ok=1
            missing=1
        fi
    done

    # Claude Code
    local claude_dirs=(".claude/hooks")
    local claude_files=(".claude/settings.json" ".claude/hooks/pre-edit-guard.sh")

    for dir in "${claude_dirs[@]}"; do
        if [ -d "$base/$dir" ]; then
            echo "  [ok] $dir/"
        else
            echo "  [missing] $dir/"
            missing=1
        fi
    done
    for file in "${claude_files[@]}"; do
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

copy_cursor() {
    local target="$1"

    if [ -d "$target/.cursor" ]; then
        echo "Warning: $target/.cursor already exists."
        read -rp "Overwrite? (y/N) " confirm
        if [[ "$confirm" != [yY] ]]; then
            echo "Skipping .cursor/."
            return 0
        fi
    fi

    cp -R "$SOURCE_CURSOR" "$target/.cursor"
    chmod +x "$target/.cursor/hooks/"*.sh 2>/dev/null || true
    echo "Copied .cursor/ to $target"
}

copy_claude() {
    local target="$1"

    if [ -d "$target/.claude" ]; then
        echo "Warning: $target/.claude already exists."
        read -rp "Overwrite? (y/N) " confirm
        if [[ "$confirm" != [yY] ]]; then
            echo "Skipping .claude/."
            return 0
        fi
    fi

    cp -R "$SOURCE_CLAUDE" "$target/.claude"
    chmod +x "$target/.claude/hooks/"*.sh 2>/dev/null || true
    echo "Copied .claude/ to $target"
}

copy_to_target() {
    local target="$1"
    local runtime="${2:-}"

    if [ ! -d "$target" ]; then
        echo "Error: Target directory does not exist: $target"
        exit 1
    fi

    # Prompt if no runtime specified
    if [ -z "$runtime" ]; then
        echo "Which runtime(s) would you like to install?"
        echo "  1) cursor"
        echo "  2) claude-code"
        echo "  3) both"
        read -rp "Choice [1/2/3]: " choice
        case "$choice" in
            1) runtime="cursor" ;;
            2) runtime="claude-code" ;;
            3) runtime="both" ;;
            *) echo "Invalid choice. Aborted."; exit 1 ;;
        esac
    fi

    case "$runtime" in
        cursor)
            copy_cursor "$target"
            echo ""
            echo "Also copy AGENTS.md if your toolchain supports it:"
            echo "  cp $SCRIPT_DIR/AGENTS.md $target/"
            ;;
        claude-code)
            copy_claude "$target"
            echo ""
            echo "Also copy CLAUDE.md to your project root:"
            echo "  cp $SCRIPT_DIR/CLAUDE.md $target/"
            ;;
        both)
            copy_cursor "$target"
            copy_claude "$target"
            echo ""
            echo "Also copy the behavior contracts to your project root:"
            echo "  cp $SCRIPT_DIR/AGENTS.md $target/"
            echo "  cp $SCRIPT_DIR/CLAUDE.md $target/"
            ;;
        *)
            echo "Error: Unknown runtime '$runtime'. Use cursor, claude-code, or both."
            exit 1
            ;;
    esac

    echo ""
    verify_structure "$target"
}

main() {
    echo "agent-dotfiles bootstrap"
    echo "========================"
    echo ""

    if [ $# -eq 0 ]; then
        if verify_structure "$SCRIPT_DIR"; then
            echo "Structure is valid."
        else
            echo "Some items are missing. Check the repo."
            exit 1
        fi
        chmod +x "$SCRIPT_DIR/.cursor/hooks/"*.sh 2>/dev/null || true
        chmod +x "$SCRIPT_DIR/.claude/hooks/"*.sh 2>/dev/null || true
        echo "Hook scripts are executable."
        return
    fi

    local target="$1"
    local runtime=""

    # Parse --runtime flag if present
    shift
    while [ $# -gt 0 ]; do
        case "$1" in
            --runtime)
                runtime="${2:-}"
                shift 2
                ;;
            *)
                echo "Error: Unknown argument '$1'"
                exit 1
                ;;
        esac
    done

    copy_to_target "$target" "$runtime"
}

main "$@"
