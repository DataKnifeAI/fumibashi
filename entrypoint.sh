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
# --start and --unlock are incompatible. Start, then empty unlock (not a Proton password).
gnome-keyring-daemon --start --components=secrets >"$keyring_env"
# shellcheck disable=SC1090
. "$keyring_env"
rm -f "$keyring_env"
printf '' | gnome-keyring-daemon --unlock
if ! python3 /usr/local/bin/fumibashi-ensure-secret-collection; then
  echo "fumibashi: Secret Service login collection is required" >&2
  exit 1
fi
# Core binary, not the GUI launcher (bridge-gui needs libGLX and a display).
exec /usr/lib/protonmail/bridge/bridge --noninteractive "$@"
