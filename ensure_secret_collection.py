"""Ensure Secret Service has an unlocked default collection named login."""

from __future__ import annotations

import secretstorage


def main() -> None:
    bus = secretstorage.dbus_init()
    try:
        collection = secretstorage.get_default_collection(bus)
    except Exception:
        collection = secretstorage.create_collection(bus, "login", "login")
    if collection.is_locked():
        collection.unlock()


if __name__ == "__main__":
    main()
