# CCDciel

This add-on packages the genuine, unmodified **CCDciel** astronomical
image-capture application by Patrick Chevalley
(<https://github.com/pchev/ccdciel>, GPLv3) so it runs inside Home Assistant,
with its real desktop UI available as a sidebar panel. See `CREDITS.md` in
the repository root for full attribution and licensing details. This is an
**unofficial** packaging - it is not produced, reviewed or endorsed by
Patrick Chevalley or the CCDciel project.

## What this add-on does, and does not, do

- It does **not** contain any CCDciel source code. At build time, the
  Dockerfile adds Patrick Chevalley's own apt repository
  (`vega.ap-i.net/apt`, signed with his published GPG key) and installs the
  official `ccdciel-qt6` `.deb` package from it, exactly as the
  [official installation instructions](https://www.ap-i.net/ccdciel/en/documentation/installation_on_ubuntu)
  describe for Debian/Ubuntu.
- It runs that official binary (`/usr/bin/ccdciel`) on a small virtual
  desktop (Xvfb + Openbox, kiosk-style: one maximized, undecorated window)
  and streams it into the Home Assistant sidebar over noVNC, via ingress.
- It does **not** bundle an INDI server. CCDciel is only a client: point it,
  from inside its own UI, at an INDI server already running on your
  telescope/camera rig (or anywhere reachable on your network).
- It runs with `host_network: true` (shares the Home Assistant host's
  network directly, no Docker NAT) so that ASCOM Alpaca's UDP broadcast
  discovery actually works - behind Docker's normal bridge network,
  broadcast/multicast traffic never reaches your real LAN. `usb: true` and
  `udev: true` are also enabled for USB device visibility, in case you want
  to plug equipment directly into the Home Assistant host in the future;
  CCDciel itself still has no bundled INDI/ASCOM drivers to use USB
  directly today - see **Known limitations**.

## First run

1. Start the add-on and open it from the Home Assistant sidebar.
2. CCDciel's own **Equipment Profile Wizard** appears (same as on a normal
   desktop install). Enter your INDI server's host/port there - the add-on
   configuration page below is only a reminder of what you typed in, it does
   not configure CCDciel for you.
3. In CCDciel's **Preferences > Files** tab, set the capture folder to the
   `storage_path` you configured below (default `/share/ccdciel`).

Everything you configure inside CCDciel itself (profiles, equipment,
sequences, capture path, etc.) is saved under `/data`, which Home Assistant
keeps as this add-on's own persistent storage, so it survives restarts and
add-on updates.

## Configuration

### `vnc_password`

Optional - but note why it matters here. With `host_network: true`, this
container's noVNC port (6080) binds directly on the Home Assistant host's
real network interface, not behind Docker's usual NAT, so it's reachable to
anyone on your LAN who tries `http://<your-ha-host>:6080`, not just through
Home Assistant's own ingress/login. Because of that, if you leave this
empty, the add-on **generates a random 8-character password itself** on
first start (logged as a warning, and written to `/data/ADDON_README.txt`
and `/data/.vnc_generated_password`) rather than running with no password
at all. Set your own here if you want to choose or change it. It is never
embedded in the page served to the sidebar, so it's a real secret: the
viewer prompts you for it once per browser session instead of connecting
automatically. Limited to 8 characters either way - a hard limit of classic
VNC's authentication scheme itself (x11vnc/the RFB protocol only ever use
the first 8 characters of any password). If your LAN itself isn't trusted,
don't rely on this alone.

### `timezone`

Optional IANA timezone name, e.g. `Europe/Madrid`. Leave empty (the
default) to use Home Assistant's own configured timezone automatically.

### `screen_width` / `screen_height`

Resolution of the virtual display CCDciel runs on. 1600x900 fits most
browser/tablet windows comfortably; increase it if you want more screen
space for FITS previews, sequence editors, etc.

### `indi_server_host` / `indi_server_port`

Just a convenience reminder shown on first run (see above) - not applied
automatically. Point this at the INDI server your mount/camera/focuser are
connected to.

### `storage_path`

Where captured images should be kept. Defaults to `/share/ccdciel`, which
is visible to other add-ons (e.g. Samba, File editor) through Home
Assistant's `/share`. To use an external USB or network drive instead, add
it under **Settings > System > Storage** in Home Assistant first, then set
this to `/media/<your mount name>/ccdciel`. Either way, set the exact same
path as the capture folder inside CCDciel's own Preferences.

## Known limitations

- Only `amd64` and `aarch64` are supported.
- This add-on is a client only; even with `usb`/`udev` access enabled, it
  has no bundled INDI/ASCOM drivers to actually talk to USB-connected
  equipment itself - use a remote INDI/Alpaca server for that.
- `host_network: true` means this add-on's noVNC port is reachable to
  anyone on your LAN, not just through Home Assistant ingress - an
  auto-generated password protects it by default if you don't set your
  own `vnc_password` (see above).
- Because CCDciel is a full desktop application rendered over VNC, it needs
  noticeably more CPU/RAM than a typical Home Assistant add-on, especially
  on a Raspberry Pi.
