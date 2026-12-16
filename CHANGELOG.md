# Changelog

## 2.1.0 release candidate

- Recovered the full application source and upstream attribution into this repository.
- Added a Wayland window adapter that binds each notch to its containment output and routes hover updates by screen.
- Discover telemetry devices at runtime, preserve existing overrides, and load optional feature providers independently.
- Bound bridge request admission, added Qt request deadlines, stopped stale clipboard and weather responses, and made external wallpaper hooks explicit.
- Added reproducible native KDE bundles, distro recipes, user-level preflight, updates, rollback, emergency disable and preference-preserving uninstall.
- Captured before-and-after visual fixtures and a comparable process baseline in a disposable Plasma 6.8.4 session.

See [compatibility](docs/compatibility.md), [verification](docs/verification/release.md)
and [upgrade and recovery](docs/installation.md).
