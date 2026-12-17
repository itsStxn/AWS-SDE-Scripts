#!/usr/bin/env bash
# List accessible devspaces and SSH into the selected one.
# Usage: sdsp.sh

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sdsp() {
    local session
    if ! session=$("$SCRIPT_DIR/pdsp.sh"); then
        echo "pdsp failed" >&2
        return 1
    fi

    ssh "$session"
}

sdsp
