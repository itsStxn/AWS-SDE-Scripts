#!/usr/bin/env bash
# Print a Kiro Crew dashboard sign-in URL on 127.0.0.1 instead of localhost.
# Usage: kctoken.sh
#
# Why: the gateway pins a session to the client IP it first sees, and
# "localhost" can reach it over IPv6 (::1) or IPv4 (127.0.0.1) per connection,
# which breaks the session ("gateway isn't running"). 127.0.0.1 is IPv4 only.

set -euo pipefail

kctoken() {
    local url

    url="$(kirocrew token 2>/dev/null | grep -m1 '^http://localhost:' || true)"
    if [[ -z "$url" ]]; then
        echo "kctoken: no sign-in URL (is the gateway running?)" >&2
        return 1
    fi

    echo "${url/\/\/localhost:/\/\/127.0.0.1:}"
}

kctoken "$@"
