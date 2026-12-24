# Fumibashi: official Proton Mail Bridge only.
# Pin the vendor artifact and checksum before this image is publishable.
# Do not COPY Hub forks or unofficial bridge binaries.
FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# TODO: install Proton Mail Bridge from the official Linux package + checksum.
# This skeleton fails closed so an unpinned image cannot ship.
RUN echo "fumibashi: pin official Proton Mail Bridge before build" >&2 && exit 1

USER 65532:65532
# Bridge default local ports (IMAP / SMTP). ClusterIP only in deploy/.
EXPOSE 1143 1025
