# Changelog

## 0.1.1

- Fixed shell-quoting of `vnc_password` in the init script: a password
  containing an apostrophe no longer breaks the generated env file and
  silently disables VNC authentication.

## 0.1.0

- Initial release: packages the official `ccdciel-qt6` 0.9.97 build from
  Patrick Chevalley's apt repository, with a kiosk-style noVNC desktop
  exposed through Home Assistant ingress.
