# syntax=docker/dockerfile:1
ARG BUILD_FROM
FROM ${BUILD_FROM}

# Installs the genuine ccdciel-qt6 .deb from Patrick Chevalley's own apt repo
# (no CCDciel source lives in this repo). See /CREDITS.md for attribution.

ENV LANG=C.UTF-8 \
    DEBIAN_FRONTEND=noninteractive \
    HOME=/data \
    DISPLAY=:1

# ap-i.net repo signing key, from keyserver.ubuntu.com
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
        gosu \
        numlockx \
    ; \
    apt-get purge -y wget gnupg; \
    apt-get autoremove -y; \
    apt-get clean; \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*; \
    useradd --uid 1000 --home-dir /data --shell /usr/sbin/nologin --no-create-home ccdciel

COPY rootfs /

RUN chmod -R +x /etc/cont-init.d /etc/services.d

WORKDIR /data
