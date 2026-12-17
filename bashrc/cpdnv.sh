#!/usr/bin/env bash
# Copy local files/directories to a cloud desktop.
# Usage: cpdnv.sh FILE... <arm|x86>:[LOCATION]
#   LOCATION is the remote destination; empty (e.g. "arm:") defaults to ~/
# Examples:
#   cpdnv.sh ./file.txt ./dir arm:~/workplace/
#   cpdnv.sh ./file.txt x86:

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: cpdnv FILE... <arm|x86>:[LOCATION]" >&2
    return 1
}

cpdnv() {
    (( $# >= 2 )) || usage

    local target="${!#}"
    [[ "$target" == *:* ]] || usage

    local env
    if ! env=$("$SCRIPT_DIR/pdnv.sh" "${target%%:*}"); then
        echo "pdnv failed" >&2
        return 1
    fi

    local location="${target#*:}"
    [[ -z "$location" ]] && location='~/'

    scp -r "${@:1:$#-1}" "${env}:${location}"
}

cpdnv "$@"
