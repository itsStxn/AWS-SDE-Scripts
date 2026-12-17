#!/usr/bin/env bash
# Open an image in Eye of GNOME, detached from the terminal.
# Usage: pic.sh <FILE>

set -euo pipefail

pic() {
    local file="${1:-}"
    eog >/dev/null 2>&1 "$file" & disown
}

pic "$@"
