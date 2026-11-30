# syntax=docker/dockerfile:1
ARG BUILD_FROM
FROM ${BUILD_FROM}

# ---------------------------------------------------------------------------
# CCDciel is NOT written here. This image only installs the *official*,
# unmodified ccdciel-qt6 .deb package published by its author, Patrick
# Chevalley, from his own apt repository, plus a minimal virtual-desktop
# stack (Xvfb + Openbox + x11vnc + noVNC) to show its real UI inside the
# Home Assistant ingress panel. See /CREDITS.md in the repo root.
# ---------------------------------------------------------------------------

ENV LANG=C.UTF-8 \
    DEBIAN_FRONTEND=noninteractive \
    HOME=/data \
    DISPLAY=:1

# Patrick Chevalley's apt repository signing key (keyserver.ubuntu.com,
# key id 8B8B57C1AA716FC2), used for both skychart and ccdciel packages.
ARG APINET_KEY_ID=8B8B57C1AA716FC2

RUN set -eux; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        wget \
        gnupg \
        ca-certificates \
    ; \
    wget --no-verbose -O /tmp/apinet.key \
        "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x${APINET_KEY_ID}"; \
    gpg --dearmor -o /usr/share/keyrings/ap-i-net.gpg /tmp/apinet.key; \
    rm -f /tmp/apinet.key; \
    printf '%s\n' \
        'Types: deb' \
        'URIs: https://vega.ap-i.net/apt/' \
        'Suites: unstable' \
        'Components: main' \
        'Signed-By: /usr/share/keyrings/ap-i-net.gpg' \
        > /etc/apt/sources.list.d/ap-i-net.sources; \
    apt-get update; \
    apt-get install -y --no-install-recommends \
        ccdciel-qt6 \
        xvfb \
        x11-utils \
        openbox \
        x11vnc \
        novnc \
        websockify \
        dbus-x11 \
        libgl1 \
        fonts-dejavu-core \
        tzdata \
    ; \
    apt-get purge -y wget gnupg; \
    apt-get autoremove -y; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

COPY rootfs /

RUN chmod -R +x /etc/cont-init.d /etc/services.d

WORKDIR /data
