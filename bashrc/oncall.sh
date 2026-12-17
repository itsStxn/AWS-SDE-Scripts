#!/usr/bin/env bash
# Open today's oncall notes file (YYYY-MM-DD.txt) in nano.
# Usage: oncall.sh

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"

oncall() {
    local dir="${ONCALL_DIR:?ONCALL_DIR not set in .env}"
    local today
    today="$(date +%F)"

    mkdir -p "$dir"
    cd "$dir"
    nano "${today}.txt"
}

oncall "$@"
