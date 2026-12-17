#!/usr/bin/env bash
# Loads .env from the repo root into the environment. Source it, don't run it:
#   source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"
# Returns non-zero if .env is missing (copy .env.example to .env and fill it in).

__env_file="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/.env"

if [[ ! -f "$__env_file" ]]; then
    echo "env.sh: missing ${__env_file} (copy .env.example to .env and fill it in)" >&2
    unset __env_file
    return 1
fi

set -a
# shellcheck source=/dev/null
source "$__env_file"
set +a
unset __env_file
