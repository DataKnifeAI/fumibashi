#!/usr/bin/env python3
"""Ensure Secret Service has an unlocked default collection named login."""

from __future__ import annotations

import sys

import secretstorage
from secretstorage.exceptions import ItemNotFoundException, LockedException


def main() -> int:
    bus = secretstorage.dbus_init()
    try:
        collection = secretstorage.get_default_collection(bus)
    except ItemNotFoundException:
        collection = secretstorage.create_collection(bus, "login", "login")
    if collection.is_locked():
        try:
            collection.unlock()
        except LockedException:
            print("fumibashi: could not unlock Secret Service login collection", file=sys.stderr)
            return 1
    if collection.is_locked():
        print("fumibashi: Secret Service login collection is still locked", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
