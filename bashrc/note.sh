#!/usr/bin/env bash
# Open a file in GNOME Text Editor, detached from the terminal.
# Usage: note.sh [FILE]

set -euo pipefail

note() {
    local file="${1:-}"
    gnome-text-editor >/dev/null 2>&1 "$file" & disown
}

note "$@"
