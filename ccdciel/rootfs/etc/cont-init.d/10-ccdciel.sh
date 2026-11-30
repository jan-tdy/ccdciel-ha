#!/usr/bin/with-contenv bashio
# ==============================================================================
# Resolve add-on options once, persist them for the other s6 services, and
# prepare the persistent CCDciel home/storage directories.
# ==============================================================================

ENV_FILE="/var/run/s6/container_environment_resolved"
mkdir -p "$(dirname "${ENV_FILE}")"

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

Then, in CCDciel's own Preferences -> Capture tab, set the image save
directory to:

  ${STORAGE_PATH}

so your captures land in the storage you chose in the add-on's
configuration (Home Assistant's /share, or a USB/network drive mounted
under /media), and survive add-on restarts and updates.

Your CCDciel settings/profiles themselves (this file included) live under
/data, which Home Assistant keeps as this add-on's own persistent storage.
EOF

{
    printf 'export SCREEN_WIDTH=%q\n' "${SCREEN_WIDTH}"
    printf 'export SCREEN_HEIGHT=%q\n' "${SCREEN_HEIGHT}"
    printf 'export VNC_PASSWORD=%q\n' "${VNC_PASSWORD}"
} > "${ENV_FILE}"
chmod 600 "${ENV_FILE}"

bashio::log.info "CCDciel add-on initialised (INDI target: ${INDI_HOST:-<unset>}:${INDI_PORT}, storage: ${STORAGE_PATH})"
