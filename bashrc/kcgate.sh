#!/usr/bin/env bash
# Start the Kiro Crew gateway in the background and open the dashboard on
# 127.0.0.1 (not localhost). Reuses a gateway that is already running.
# Usage: kcgate.sh [PORT]   (PORT defaults to 5476)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

kcgate() {
    local port="${1:-5476}"
    local health="http://127.0.0.1:${port}/api/health"
    local tries=60 url

    if ! curl -fs -m 2 "$health" >/dev/null 2>&1; then
        # --no-open: the gateway would open localhost; we open 127.0.0.1 below.
        nohup kirocrew gateway --no-open --port "$port" >/dev/null 2>&1 &

        until curl -fs -m 2 "$health" >/dev/null 2>&1; do
            if (( --tries == 0 )); then
                echo "kcgate: gateway did not come up on port ${port}" >&2
                return 1
            fi
            sleep 1
        done
    fi

    # /api/health answers before the gateway can mint sign-in URLs, so retry.
    tries=30
    until url="$("$SCRIPT_DIR/kctoken.sh" 2>/dev/null)"; do
        if (( --tries == 0 )); then
            echo "kcgate: gateway is up but no sign-in URL was issued" >&2
            return 1
        fi
        sleep 1
    done

    firefox "$url" >/dev/null 2>&1 &
}

kcgate "$@"
