# Fumibashi: official Proton Mail Bridge only.
# Pin the vendor .deb + sha256. Do not COPY Hub forks.
FROM debian:bookworm-slim

ARG BRIDGE_VERSION=3.27.2-1
ARG BRIDGE_SHA256=cf08332dcc4a332c3592476855e2007e6daadbcdac11fab6af83470a3255a8dc
ARG BRIDGE_URL=https://proton.me/download/bridge/protonmail-bridge_${BRIDGE_VERSION}_amd64.deb

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        fonts-dejavu \
        gnupg \
        libegl1 \
        libfido2-1 \
        libgcc-s1 \
        libglib2.0-0 \
        libopengl0 \
        libpulse-mainloop-glib0 \
        libsecret-1-0 \
        libstdc++6 \
        libxcb-cursor0 \
        pass \
    && curl -fsSL -o /tmp/bridge.deb "$BRIDGE_URL" \
    && echo "$BRIDGE_SHA256  /tmp/bridge.deb" | sha256sum -c - \
    && dpkg -i /tmp/bridge.deb \
    && apt-get install -y --no-install-recommends -f \
    && rm -f /tmp/bridge.deb \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --uid 10000 --create-home --home-dir /home/bridge --shell /usr/sbin/nologin bridge

USER 10000:10000
WORKDIR /home/bridge
EXPOSE 1143 1025
ENTRYPOINT ["/usr/bin/protonmail-bridge", "--noninteractive"]
