#!/usr/bin/env bash
# Midway authentication for China: copy the China cookie to a cloud desktop.
# Usage: dnvmwchina.sh <arm|x86>

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

COOKIE="$HOME/.midway/cookie"
COOKIE_CHINA="$HOME/.midway/cookie-china"

# Always remove the China cookie on exit, however we leave: success, failure,
# or interruption. Keeps the China cookie off the laptop. Defined at script
# scope (not inside the function) so it is still in scope when the trap fires.
trap 'rm -f "$COOKIE_CHINA"' EXIT

dnvmwchina() {
    local name="${1:-}"

    if [[ -z "$name" ]]; then
        echo "dnvmwchina: missing cloud desktop (use: arm|x86)" >&2
        return 1
    fi

    local dnv
    dnv="$(bash "$SCRIPT_DIR/pdnv.sh" "$name")"

    # Authenticate against China and stash that cookie aside.
    mwinit -f --cn
    cp "$COOKIE" "$COOKIE_CHINA"

    # Re-authenticate against the default realm, then push the China cookie
    # to the cloud desktop's default cookie location.
    mwinit -f
    scp "$COOKIE_CHINA" "$dnv:~/.midway/cookie"
}

dnvmwchina "$@"
