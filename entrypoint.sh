#!/bin/sh
set -eu
export HOME=/home/bridge
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/runtime-bridge}"
mkdir -p "$XDG_RUNTIME_DIR"
# Session bus + Secret Service so Bridge can store the vault key.
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
  eval "$(dbus-launch --sh-syntax)"
fi
gnome-keyring-daemon --start --components=secrets >/tmp/keyring.env
# shellcheck disable=SC1091
. /tmp/keyring.env
rm -f /tmp/keyring.env
# Core binary, not the GUI launcher (bridge-gui needs libGLX and a display).
exec /usr/lib/protonmail/bridge/bridge --noninteractive "$@"
