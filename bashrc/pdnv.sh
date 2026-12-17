#!/usr/bin/env bash
# Print the hostname of a cloud desktop.
# Usage: pdnv.sh <arm|x86>   (hostnames come from DNV_*_HOST in .env)

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"

pdnv() {
    local -A envs

    envs[arm]="${DNV_ARM_HOST:-}"
    envs[x86]="${DNV_X86_HOST:-}"

    local name="${1:-}"

    # Check for empty first: an empty key is an invalid associative-array subscript.
    if [[ -z "$name" || -z "${envs[$name]:-}" ]]; then
        echo "pdnv: unknown cloud desktop '$name' (use: ${!envs[*]})" >&2
        return 1
    fi

    echo "${envs[$name]}"
}

pdnv "$@"
