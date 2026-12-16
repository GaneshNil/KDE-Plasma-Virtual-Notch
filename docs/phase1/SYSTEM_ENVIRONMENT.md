# Test environment record

The original Phase 1 review used an x86-64 Fedora KDE session with Plasma
6.8.2, Qt 6.11.2 and Wayland. This is one historical configuration.

For each reproducible test environment record these fields:

| Field | Record |
| --- | --- |
| Distribution and release | `ID` and `VERSION_ID` from `/etc/os-release` |
| Desktop and session | Plasma, KWin, Frameworks and Qt versions, Wayland or X11 |
| Dependencies | KPackage version, available QML modules, and service availability |
| Display | Number of outputs, logical dimensions, scale and refresh rate |
| Graphics | GPU vendor, driver, rendering mode and software or hardware acceleration |
| Hardware features | Presence of audio, battery, Bluetooth, network and telemetry providers |
| Isolation | VM, disposable session, or synthetic fixture |
| Revision | Source commit, artifact version and test date |

Use generic device descriptions in shared results. Keep local paths, output
serials, installed widget inventories and full desktop configs in private logs.
