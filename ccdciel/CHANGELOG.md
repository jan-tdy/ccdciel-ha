# Changelog

## 0.1.2

- Stopped embedding `vnc_password` in the served noVNC page: it was being
  handed to anyone who could reach port 6080 at all, defeating its purpose
  as a defense-in-depth measure. The viewer now prompts for it instead.
- Propagated the selected `timezone` to every service (including CCDciel
  itself) via the real s6 container-environment mechanism, instead of a
  custom env file only some services read. Without this, Supervisor's own
  injected `TZ` could silently override the configured timezone.
- Documentation fixes: the capture folder is under CCDciel's
  **Preferences > Files** tab, not "Capture"; clarified that the
  `ccdciel-qt6` package version isn't pinned by the Dockerfile.

## 0.1.1

- Fixed shell-quoting of `vnc_password` in the init script: a password
  containing an apostrophe no longer breaks the generated env file and
  silently disables VNC authentication.

## 0.1.0

- Initial release: packages the official `ccdciel-qt6` build from Patrick
  Chevalley's apt repository (0.9.97 at the time this was written - the
  Dockerfile does not pin a version, so a rebuild installs whatever is
  current in his `unstable` suite), with a kiosk-style noVNC desktop
  exposed through Home Assistant ingress.
