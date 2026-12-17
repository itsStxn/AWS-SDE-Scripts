#!/usr/bin/env bash
# Print the full region name for a region via RIP.
# Usage: ripfullname.sh <REGION>

set -euo pipefail

ripfullname() {
    local region="${1:-}"
    ripcli -r "$region" -a long_name
}

ripfullname "$@"
