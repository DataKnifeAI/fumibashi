#!/bin/sh
set -eu
export HOME=/home/bridge
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/tmp/runtime-bridge}"
mkdir -p "$XDG_RUNTIME_DIR"
chmod 0700 "$XDG_RUNTIME_DIR"
# Session bus + Secret Service so Bridge can store the vault key.
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
  eval "$(dbus-launch --sh-syntax)"
fi
keyring_env="$(mktemp "$XDG_RUNTIME_DIR/keyring.XXXXXX")"
# Empty unlock creates the default "login" collection. Not a Proton password.
printf '' | gnome-keyring-daemon --start --components=secrets --unlock >"$keyring_env"
# shellcheck disable=SC1090
. "$keyring_env"
rm -f "$keyring_env"
# Core binary, not the GUI launcher (bridge-gui needs libGLX and a display).
exec /usr/lib/protonmail/bridge/bridge --noninteractive "$@"
