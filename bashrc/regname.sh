#!/usr/bin/env bash
# Print the region name for a region via RIP.
# Usage: ripname.sh <REGION>

set -euo pipefail

ripname() {
    local region="${1:-}"
    ripcli -r "$region" -a region_name
}

ripname "$@"
