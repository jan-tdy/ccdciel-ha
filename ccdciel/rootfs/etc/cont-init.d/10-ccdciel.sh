#!/usr/bin/with-contenv bashio
# Resolves add-on options once and hands them to the other services.

CONTENV_DIR="/var/run/s6/container_environment"
mkdir -p "${CONTENV_DIR}"

TIMEZONE=$(bashio::config 'timezone')
SCREEN_WIDTH=$(bashio::config 'screen_width')
SCREEN_HEIGHT=$(bashio::config 'screen_height')
INDI_HOST=$(bashio::config 'indi_server_host')
INDI_PORT=$(bashio::config 'indi_server_port')
STORAGE_PATH=$(bashio::config 'storage_path')
VNC_PASSWORD=$(bashio::config 'vnc_password')

# With host_network enabled, noVNC is reachable to anyone on the LAN, not
# just through Home Assistant's ingress login - never run it with -nopw.
# If the user hasn't set a password, generate one and persist it across
# restarts, instead of silently defaulting to no authentication at all.
GEN_PW_FILE="/data/.vnc_generated_password"
if [ -z "${VNC_PASSWORD}" ]; then
    if [ -f "${GEN_PW_FILE}" ]; then
        VNC_PASSWORD=$(cat "${GEN_PW_FILE}")
    else
        VNC_PASSWORD=$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 8)
        printf '%s' "${VNC_PASSWORD}" > "${GEN_PW_FILE}"
        chmod 600 "${GEN_PW_FILE}"
    fi
    bashio::log.warning "No vnc_password set - generated one automatically: ${VNC_PASSWORD} (also in /data/.vnc_generated_password). Set your own vnc_password option to change it."
fi

# Empty option -> use Home Assistant's own configured timezone.
if [ -z "${TIMEZONE}" ]; then
    TIMEZONE=$(bashio::info.timezone 2>/dev/null || true)
fi

if [ -n "${TIMEZONE}" ] && [ -f "/usr/share/zoneinfo/${TIMEZONE}" ]; then
    bashio::log.info "Setting timezone to ${TIMEZONE}"
    ln -snf "/usr/share/zoneinfo/${TIMEZONE}" /etc/localtime
    echo "${TIMEZONE}" > /etc/timezone
    # Supervisor's own injected TZ otherwise overrides /etc/localtime for
    # any process that inherits it - put ours in the real s6
    # container-environment dir so every with-contenv service gets it.
    printf '%s\n' "${TIMEZONE}" > "${CONTENV_DIR}/TZ"
else
    bashio::log.warning "No usable timezone found ('${TIMEZONE}'), leaving container default."
fi

bashio::log.info "Preparing persistent CCDciel home at /data"
mkdir -p /data/.config /data/.cache
chmod 700 /data/.config /data/.cache
# CCDciel itself runs as the unprivileged "ccdciel" user (see services.d/ccdciel/run).
chown -R ccdciel:ccdciel /data

bashio::log.info "Preparing capture storage at ${STORAGE_PATH}"
if mkdir -p "${STORAGE_PATH}"; then
    chown -R ccdciel:ccdciel "${STORAGE_PATH}"
else
    bashio::log.warning "Could not create ${STORAGE_PATH} (check the storage_path option and that /share or /media is mapped)."
fi

cat > /data/ADDON_README.txt <<EOF
This add-on packages the genuine CCDciel application (by Patrick Chevalley,
https://github.com/pchev/ccdciel) unmodified. Unofficial packaging - see
/CREDITS.md in the add-on repository for full attribution.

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

VNC password for the sidebar panel: $([ -f "${GEN_PW_FILE}" ] && echo "${VNC_PASSWORD} (auto-generated - set your own vnc_password option to change it)" || echo "set via the vnc_password option")
EOF

# with-contenv exports these to every service automatically. A trailing
# newline matters: a truly empty (0-byte) file means "unset" to s6, not
# "set to empty string", which would leave e.g. VNC_PASSWORD undefined
# (and crash any script referencing it under bashio's `set -u`).
printf '%s\n' "${SCREEN_WIDTH}" > "${CONTENV_DIR}/SCREEN_WIDTH"
printf '%s\n' "${SCREEN_HEIGHT}" > "${CONTENV_DIR}/SCREEN_HEIGHT"
printf '%s\n' "${VNC_PASSWORD}" > "${CONTENV_DIR}/VNC_PASSWORD"
chmod 600 "${CONTENV_DIR}/VNC_PASSWORD"

bashio::log.info "CCDciel add-on initialised (INDI target: ${INDI_HOST:-<unset>}:${INDI_PORT}, storage: ${STORAGE_PATH})"
