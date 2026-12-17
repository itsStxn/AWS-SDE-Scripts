#!/usr/bin/env bash
# Print the airport code for a region via RIP.
# Usage: regcode.sh <REGION>

set -euo pipefail

regcode() {
    local region="${1:-}"
    ripcli -r "$region" -a airport_code
}

regcode "$@"
