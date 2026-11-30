# ccdciel-ha

A Home Assistant add-on repository that packages the official **CCDciel**
astronomical image-capture application (by Patrick Chevalley,
<https://github.com/pchev/ccdciel>, GPLv3) so it runs inside Home Assistant,
with CCDciel's full, real desktop UI shown in the sidebar.

This is an **unofficial** packaging effort. CCDciel's own source code is
never copied or modified here - the add-on's `Dockerfile` installs the
official pre-built `ccdciel-qt6` package straight from the author's own apt
repository at build time. See [`CREDITS.md`](CREDITS.md) for full
third-party attribution and licenses.

## What you get

- The real CCDciel application (not a reimplementation), full-screen in a
  Home Assistant sidebar panel, over noVNC/ingress - no extra port exposed.
- Works on `amd64` and `aarch64` installs (generic PC/VM and 64-bit
  Raspberry Pi 4/5).
- CCDciel is a **client only** here: point it at an INDI server already
  running on your telescope/camera rig, exactly as you would on any normal
  Linux desktop.
- Captured images and CCDciel's own settings/profiles persist across
  restarts and add-on updates (`/share/ccdciel` by default for captures,
  with the option to use a USB/network drive mounted under Home
  Assistant's `/media` instead).

## Installing

1. In Home Assistant: **Settings > Add-ons > Add-on Store > &vellip; >
   Repositories**, add:

   ```text
   https://github.com/jan-tdy/ccdciel-ha
   ```

2. Install the **CCDciel** add-on that appears, start it, and open it from
   the sidebar.
3. Read the add-on's **Documentation** tab (`ccdciel/DOCS.md`) for first-run
   setup (pointing CCDciel at your INDI server and capture folder).

## Repository layout

- `ccdciel/` - the add-on itself (`config.yaml`, `build.yaml`, `Dockerfile`,
  `rootfs/` service scripts, documentation).
- `CREDITS.md` - full third-party licensing/attribution for CCDciel and
  every other piece of software this image installs.
- `.github/workflows/build.yml` - CI that builds and publishes multi-arch
  images to `ghcr.io/jan-tdy/ccdciel-ha-{amd64,aarch64}`.

## Publishing your own build (maintainer notes)

The CI workflow pushes to GHCR under this repository's own `GITHUB_TOKEN`.
The first time it runs, go to the resulting package's settings on GitHub
and set its visibility to **public** - otherwise Home Assistant Supervisor
(which pulls anonymously) won't be able to download the image.

## License

This repository's own code (Dockerfile, add-on configuration, service
scripts) is licensed under GPLv3 - see [`LICENSE`](LICENSE). CCDciel itself
keeps its own GPLv3 license under its own project; see
[`CREDITS.md`](CREDITS.md).
