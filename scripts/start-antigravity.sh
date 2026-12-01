#!/usr/bin/env bash
set -euo pipefail

BIN=$(find /opt/antigravity -maxdepth 2 -type f -name antigravity | head -n1)
[ -n "$BIN" ] || { echo "antigravity binary not found in /opt/antigravity"; exit 1; }

exec dbus-run-session -- "$BIN" \
  --ozone-platform=wayland \
  --enable-features=WaylandWindowDecorations \
  --no-sandbox \
  --password-store=basic \
  "${@:-/workspace}"
