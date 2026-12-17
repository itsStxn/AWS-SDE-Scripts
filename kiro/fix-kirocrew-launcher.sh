#!/usr/bin/env bash
#
# fix-kirocrew-launcher.sh
#
# Fixes the Kiro Crew desktop launcher on Ubuntu 24.04, where clicking the
# app-grid icon does nothing. Root cause: Ubuntu 24.04 blocks unprivileged
# user namespaces (kernel.apparmor_restrict_unprivileged_userns=1), which breaks
# Electron/Chromium's sandbox, so the app aborts instantly on a .desktop launch.
#
# This installs a minimal AppArmor profile that grants ONLY the `userns`
# capability to the Kiro Crew launcher (flags=(unconfined) means no other
# confinement is added or removed -- file/network access stay exactly as today).
# The profile is keyed to the stable Toolbox shim glob, so it survives
# `toolbox update` and needs no reapplying.
#
# Requires sudo. Installs nothing -- AppArmor and apparmor_parser already ship
# with Ubuntu 24.04.

set -euo pipefail

PROFILE_PATH="/etc/apparmor.d/kirocrew-desktop"
SHIM="$HOME/.toolbox/bin/kirocrew-desktop"
DESKTOP_ENTRY="$HOME/.local/share/applications/kirocrew.desktop"

echo "==> Installing AppArmor profile at $PROFILE_PATH"
sudo tee "$PROFILE_PATH" >/dev/null <<EOF
abi <abi/4.0>,
include <tunables/global>
profile kirocrew-desktop ${HOME}/.toolbox/**/kirocrew-desktop flags=(unconfined) {
  userns,
  include if exists <local/kirocrew-desktop>
}
EOF

echo "==> Loading the profile into the kernel"
sudo apparmor_parser -r "$PROFILE_PATH"

echo "==> Verifying the profile is active"
if sudo aa-status 2>/dev/null | grep -q kirocrew; then
  echo "    OK: kirocrew-desktop profile is loaded."
else
  echo "    WARNING: profile not found in aa-status output. Check for errors above."
fi

echo "==> Resetting the launcher entry (drops any stale --no-sandbox edit)"
rm -f "$DESKTOP_ENTRY"
if [ -x "$SHIM" ]; then
  "$SHIM" --prepare || true
  echo "    Regenerated $DESKTOP_ENTRY from the clean template."
else
  echo "    WARNING: shim not found at $SHIM -- skipping regeneration."
fi

echo
echo "Done. Click the Kiro Crew icon in your app grid -- it should launch now."
echo "If it still does nothing, run the launcher from a terminal to see the error:"
echo "    $SHIM"
