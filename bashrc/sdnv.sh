#!/usr/bin/env bash
# SSH into a cloud desktop.
# Usage: sdnv.sh <arm|x86>

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sdnv() {
    local env
    if ! env=$("$SCRIPT_DIR/pdnv.sh" "${1:-}"); then
        echo "pdnv failed" >&2
        return 1
    fi

    ssh "$env"
}

sdnv "$@"
