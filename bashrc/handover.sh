#!/usr/bin/env bash
# Generate and publish the NL ops handover wiki page.
# Usage: handover.sh

set -euo pipefail

source "$(dirname "${BASH_SOURCE[0]}")/../env.sh"

handover() {
    cd "${HANDOVER_DIR:?HANDOVER_DIR not set in .env}"
    brazil-runtime-exec nl-ops-wiki generate --publish
}

handover "$@"
