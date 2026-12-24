# Fumibashi: official Proton Mail Bridge only.
# Vendor .deb + sha256 are literals so a build-arg cannot swap the artifact.
# Do not COPY Hub forks.
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        dbus \
        dbus-x11 \
        fonts-dejavu \
        gnome-keyring \
        libegl1 \
        libfido2-1 \
        libgcc-s1 \
        libglib2.0-0 \
        libglx-mesa0 \
        libopengl0 \
        libpulse-mainloop-glib0 \
        libsecret-1-0 \
        libstdc++6 \
        libxcb-cursor0 \
        python3 \
        python3-secretstorage \
    && curl -fsSL -o /tmp/bridge.deb \
        https://proton.me/download/bridge/protonmail-bridge_3.27.2-1_amd64.deb \
    && echo "cf08332dcc4a332c3592476855e2007e6daadbcdac11fab6af83470a3255a8dc  /tmp/bridge.deb" \
        | sha256sum -c - \
    && { dpkg -i /tmp/bridge.deb || apt-get install -y --no-install-recommends -f; } \
    && apt-get purge -y curl \
    && apt-get autoremove -y \
    && rm -f /tmp/bridge.deb \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 10000 --create-home --home-dir /home/bridge --shell /usr/sbin/nologin bridge \
    && test -x /usr/lib/protonmail/bridge/bridge

COPY entrypoint.sh /usr/local/bin/fumibashi-entrypoint
COPY ensure_secret_collection.py /usr/local/bin/fumibashi-ensure-secret-collection
RUN chmod 0755 /usr/local/bin/fumibashi-entrypoint /usr/local/bin/fumibashi-ensure-secret-collection

USER 10000:10000
WORKDIR /home/bridge
EXPOSE 1143 1025
ENTRYPOINT ["/usr/local/bin/fumibashi-entrypoint"]
