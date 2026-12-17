#!/usr/bin/env bash
# Open a document in Evince, detached from the terminal.
# Usage: doc.sh <FILE>

set -euo pipefail

doc() {
    local file="${1:-}"
    evince >/dev/null 2>&1 "$file" & disown
}

doc "$@"
