#!/bin/sh
set -eu
export HOME=/home/bridge
export GNUPGHOME="${GNUPGHOME:-$HOME/.gnupg}"
export PASSWORD_STORE_DIR="${PASSWORD_STORE_DIR:-$HOME/.password-store}"
mkdir -p "$GNUPGHOME"
chmod 0700 "$GNUPGHOME"

if ! command -v pass >/dev/null; then
  echo "fumibashi: pass is required for the Bridge keychain" >&2
  exit 1
fi

# Bridge's own Linux default is pass when `pass` is on PATH.
# Empty GPG passphrase wraps the store only. Not a Proton password.
printf 'allow-loopback-pinentry\npinentry-program /usr/bin/pinentry-curses\n' >"$GNUPGHOME/gpg-agent.conf"

has_key() {
  gpg --batch --list-secret-keys --with-colons 2>/dev/null | grep -q 'fumibashi@local'
}

if ! has_key; then
  gpg --batch --pinentry-mode loopback --passphrase '' \
    --quick-gen-key "Fumibashi Bridge <fumibashi@local>" default default never
fi
if ! has_key; then
  echo "fumibashi: gpg key for fumibashi@local is missing" >&2
  exit 1
fi
fpr="$(gpg --batch --list-secret-keys --with-colons fumibashi@local 2>/dev/null | awk -F: '/^fpr:/ { print $10; exit }')"
if [ -z "$fpr" ]; then
  echo "fumibashi: gpg fingerprint for fumibashi@local is empty" >&2
  exit 1
fi
if [ ! -s "$PASSWORD_STORE_DIR/.gpg-id" ]; then
  pass init "$fpr"
fi
if [ ! -s "$PASSWORD_STORE_DIR/.gpg-id" ]; then
  echo "fumibashi: pass store is not initialized" >&2
  exit 1
fi

# Core binary, not the GUI launcher (bridge-gui needs libGLX and a display).
exec /usr/lib/protonmail/bridge/bridge --noninteractive "$@"
