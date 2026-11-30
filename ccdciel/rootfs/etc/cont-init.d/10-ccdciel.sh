#!/usr/bin/with-contenv bashio
# ==============================================================================
# Resolve add-on options once, persist them for the other s6 services, and
# prepare the persistent CCDciel home/storage directories.
# ==============================================================================

CONTENV_DIR="/var/run/s6/container_environment"
mkdir -p "${CONTENV_DIR}"

TIMEZONE=$(bashio::config 'timezone')
SCREEN_WIDTH=$(bashio::config 'screen_width')
SCREEN_HEIGHT=$(bashio::config 'screen_height')
INDI_HOST=$(bashio::config 'indi_server_host')
INDI_PORT=$(bashio::config 'indi_server_port')
STORAGE_PATH=$(bashio::config 'storage_path')
VNC_PASSWORD=$(bashio::config 'vnc_password')

bashio::log.info "Setting timezone to ${TIMEZONE}"
if [ -f "/usr/share/zoneinfo/${TIMEZONE}" ]; then
    ln -snf "/usr/share/zoneinfo/${TIMEZONE}" /etc/localtime
    echo "${TIMEZONE}" > /etc/timezone
    # Supervisor injects its own TZ into every add-on container, which (per
    # glibc rules) takes priority over /etc/localtime for any process that
    # inherits it. Overwrite it here, via the real s6 container-environment
    # directory, so every service (with-contenv bashio) picks up the
    # add-on's own selected timezone, not Supervisor's.
    printf '%s' "${TIMEZONE}" > "${CONTENV_DIR}/TZ"
else
    bashio::log.warning "Unknown timezone '${TIMEZONE}', leaving container default."
fi

bashio::log.info "Preparing persistent CCDciel home at /data"
mkdir -p /data/.config /data/.cache
chmod 700 /data/.config /data/.cache

bashio::log.info "Preparing capture storage at ${STORAGE_PATH}"
mkdir -p "${STORAGE_PATH}" || bashio::log.warning "Could not create ${STORAGE_PATH} (check the storage_path option and that /share or /media is mapped)."

cat > /data/ADDON_README.txt <<EOF
This add-on only packages the official CCDciel application (by Patrick
Chevalley, https://github.com/pchev/ccdciel) - nothing about CCDciel itself
was changed. See /CREDITS.md in the add-on repository for full attribution.

On first run, use CCDciel's own "Equipment Profile Wizard" (Tools menu, or
shown automatically on first start) to finish setup:

  INDI server host : ${INDI_HOST:-<not set - enter your INDI server address here>}
  INDI server port : ${INDI_PORT}

Then, in CCDciel's own Preferences -> Files tab, set the capture folder
to:

  ${STORAGE_PATH}

so your captures land in the storage you chose in the add-on's
configuration (Home Assistant's /share, or a USB/network drive mounted
under /media), and survive add-on restarts and updates.

Your CCDciel settings/profiles themselves (this file included) live under
/data, which Home Assistant keeps as this add-on's own persistent storage.
EOF

# Real s6 container-environment files: with-contenv (the shebang on every
# service run/cont-init script here) exports these to every process it
# wraps automatically - no manual "source" needed anywhere else.
printf '%s' "${SCREEN_WIDTH}" > "${CONTENV_DIR}/SCREEN_WIDTH"
printf '%s' "${SCREEN_HEIGHT}" > "${CONTENV_DIR}/SCREEN_HEIGHT"
printf '%s' "${VNC_PASSWORD}" > "${CONTENV_DIR}/VNC_PASSWORD"
chmod 600 "${CONTENV_DIR}/VNC_PASSWORD"

bashio::log.info "CCDciel add-on initialised (INDI target: ${INDI_HOST:-<unset>}:${INDI_PORT}, storage: ${STORAGE_PATH})"
