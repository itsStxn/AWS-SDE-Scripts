#!/usr/bin/env bash
# Run snapshot.sh, then lockout.sh.
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

"$DIR/snapshot.sh"
"$DIR/lockout.sh"
