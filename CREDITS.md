# Credits & third-party licenses

This repository is an **unofficial** Home Assistant add-on that packages
other people's software. It is not affiliated with, endorsed by, or
reviewed by any of the projects below.

## CCDciel

- **Author:** Patrick Chevalley
- **Project:** <https://github.com/pchev/ccdciel> /
  <https://www.ap-i.net/ccdciel/>
- **License:** GNU General Public License v3.0 (GPLv3)
- **What this repo does with it:** nothing. No CCDciel source code is
  vendored, copied, or modified anywhere in this repository. The Dockerfile
  in `ccdciel/Dockerfile` adds the author's own apt repository
  (`https://vega.ap-i.net/apt/`, suite `unstable`, signed with his published
  GPG key `8B8B57C1AA716FC2`) and installs his official, pre-built
  `ccdciel-qt6` `.deb` package at container build time, exactly as described
  on the official
  [installation page](https://www.ap-i.net/ccdciel/en/documentation/installation_on_ubuntu).
  The resulting binary (`/usr/bin/ccdciel`) runs unmodified.

## libpasastro

- **Author:** Patrick Chevalley
- **Project:** <https://sourceforge.net/projects/libpasastro/>
- **License:** GPLv3
- Installed automatically as a dependency of `ccdciel-qt6`, from the same
  apt repository.

## noVNC

- **Project:** <https://github.com/novnc/noVNC>
- **License:** Mozilla Public License 2.0 (MPL-2.0)
- Provides the HTML5 VNC client served to the Home Assistant ingress panel
  (`/usr/share/novnc`, Debian `novnc` package).

## websockify

- **Project:** <https://github.com/novnc/websockify>
- **License:** GNU Lesser General Public License v3.0 (LGPLv3)
- Bridges the WebSocket connection from noVNC to the local VNC server.

## x11vnc

- **Project:** <https://github.com/LibVNC/x11vnc>
- **License:** GNU General Public License v2.0 (GPLv2)

## Openbox

- **Project:** <http://openbox.org/>
- **License:** GNU General Public License v2.0 (GPLv2)
- Provides the minimal kiosk window manager that maximizes CCDciel's own
  windows and removes decorations.

## Xvfb / X.Org

- **Project:** <https://www.x.org/>
- **License:** MIT-style X11 license

## Home Assistant base images

- **Project:** <https://github.com/home-assistant/docker-base>
- **License:** Apache License 2.0
- Provides the Debian-based images this add-on's `Dockerfile` builds on, and
  the `bashio`/s6-overlay tooling used by the `rootfs/` scripts.

---

This repository's own code (the `Dockerfile`, add-on configuration, and
`rootfs/` service scripts) is original work and is licensed under the
GNU General Public License v3.0 - see `LICENSE`.
