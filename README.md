<h1 align="center">Virtual Notch — Dynamic Island for KDE Plasma</h1>

<p align="center">
  A native, adaptive Dynamic Island and system control center for KDE Plasma 6.6+ Wayland.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/KDE%20Plasma-6.6%2B%20Wayland-1D99F3?style=flat-square&logo=kde&logoColor=white" alt="KDE Plasma 6.6+ Wayland">
  <img src="https://img.shields.io/badge/Wayland-Candidate-FCC624?style=flat-square&logo=wayland&logoColor=black" alt="Wayland">
  <img src="https://img.shields.io/badge/Qt-6-41CD52?style=flat-square&logo=qt&logoColor=white" alt="Qt 6">
  <img src="https://img.shields.io/badge/Python-3-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/Version-2.1.0-blueviolet?style=flat-square" alt="Version">
  <img src="https://img.shields.io/badge/License-GPL--2.0%2B-blue?style=flat-square" alt="License">
</p>

<p align="center">
  <a href="#features">Features</a> •
  <a href="#installation">Installation</a> •
  <a href="#architecture">Architecture</a> •
  <a href="#customization">Customization</a> •
  <a href="#testing">Testing</a> •
  <a href="#contributors">Contributors</a>
</p>

## Overview

Virtual Notch is a native desktop enhancement for KDE Plasma 6 on Wayland, inspired by modern dynamic desktop interfaces.

It transforms a compact virtual notch into an adaptive desktop companion that provides system information, media playback, privacy indicators, notifications, system controls and wallpaper management through a unified interface.

The notch automatically adapts to system activity while remaining unobtrusive during everyday desktop use.

Originally created by [@wnibraj](https://github.com/wnibraj), this extended implementation by [@GaneshNil](https://github.com/GaneshNil) focuses on transforming the original virtual notch into a modular Dynamic Island and native KDE system control center, with additional emphasis on security, accessibility, performance and maintainability.

This repository is an extended fork of the original Virtual Notch project, with all verified features and improvements consolidated on the `main` branch.

## Preview

### Compact Dynamic Island

| Idle state | Media playback | Microphone activity |
|---|---|---|
| ![Idle state](docs/screenshots/notch-idle.png) | ![Media playback](docs/screenshots/notch-music.png) | ![Microphone activity](docs/screenshots/notch-mic.png) |

### Expanded Dynamic Island

| System telemetry | Media player | Control center |
|---|---|---|
| ![System telemetry](docs/screenshots/notch-card.png) | ![Media player](docs/screenshots/notch-media.png) | ![Control center](docs/screenshots/notch-controls.png) |

<p align="center">
  <img src="docs/demo.gif" alt="Virtual Notch demonstration" width="720">
</p>

> Repository screenshots and demonstration assets may be rendered from QML using sample data. The demonstration GIF may represent an earlier version of the interface.

## Features

### Adaptive Dynamic Island

- Compact top-center desktop notch.
- Context-aware expansion and contraction.
- Animated capsule transitions.
- Click-through overlay behavior.
- Automatic slide-away behavior near the pointer.
- Configurable hover and dwell activation.
- Contextual activity indicators.
- Reduced-motion support.
- Customizable dimensions and appearance.

### System Monitoring

Monitor supported hardware and system metrics directly from the **Stats** panel:

- CPU temperature and utilization.
- GPU temperature and utilization.
- GPU thermal and sleep states.
- RAM usage.
- SSD temperature.
- Battery information.
- Fan speed.
- System uptime.
- Docker-related statistics where available.

Hardware information depends on sensors and services available on the host system.

### Media Experience

- Native MPRIS media player integration.
- Track and artist information.
- Album artwork.
- Artwork-adaptive accent colors.
- Play and pause controls.
- Previous and next track.
- Wavy playback progress indicator.
- Seeking where supported.
- Animated playback indicators.
- Integration with compatible desktop media players.

### Native System Control Center

Access supported KDE system controls from one interface.

| Category | Capabilities |
|---|---|
| Network | Wi-Fi state and network management |
| Bluetooth | Device connectivity and management |
| Audio | Output volume and device controls |
| Microphone | Input controls and activity indicators |
| Display | Screen brightness and supported display actions |
| Power | Battery information and power profiles |
| Notifications | Notification activity and Do Not Disturb |
| Clipboard | Optional clipboard integration |

Individual operations depend on the installed KDE services, permissions and hardware capabilities.

### Wallpaper Gallery

- Integrated wallpaper browsing.
- Image previews.
- Wallpaper folder selection.
- Favorite wallpapers.
- Recently used wallpapers.
- Wallpaper application.
- Configurable transition effects.
- Integration with KDE wallpaper management.

### Notifications and Privacy

- Microphone-in-use indicators.
- Application activity information.
- Notification integration.
- Contextual activity events.
- Opt-in clipboard functionality.
- Local-first system control architecture.

### Weather and Clock

- Current time.
- Local weather information.
- Weather condition icons.
- Configurable city.
- Open-Meteo integration without an API key.

## Installation

The release candidate targets KDE Plasma 6.6 LTS and 6.8 on Wayland.
See the [compatibility matrix](docs/compatibility.md) for the exact
configurations tested.

Extract the combined archive or open the source checkout in your Plasma
session. For a rootless installation, run:

```bash
./install.sh --check
./install.sh --dry-run
./install.sh
```

Open KDE’s widget picker and add **Virtual Notch Dynamic Island** to a panel
or desktop on the intended output. Confirm that **Virtual Notch hover** is
enabled under System Settings → Window Management → KWin Scripts. Keep the
applet instance when upgrading and run `./install.sh --update` from the new
bundle. The applet settings let you enable weather and choose your city.

The [installation guide](docs/installation.md) covers dependencies, distro
packages, optional bridge setup and project-only recovery.

## Usage

| Interaction | Behavior |
|---|---|
| Normal desktop usage | Displays the compact notch |
| Move the pointer near the notch | Slides away when enabled |
| Hold the pointer near the top activation edge | Expands the Dynamic Island |
| Select **Stats** | Opens system telemetry |
| Select **Media** | Opens media playback controls |
| Select **Controls** | Opens the native control center |
| Select **Wallpapers** | Opens the wallpaper gallery |
| Move outside the active area | Collapses according to the configured behavior |
| Microphone becomes active | Displays a privacy indicator |
| Media begins playing | Displays contextual playback information |

The default dwell duration is 600 milliseconds and can be configured.

## Architecture

Virtual Notch uses a native, modular architecture rather than Electron or a browser-based desktop interface.

```mermaid
flowchart TD
    A["KDE Plasma Desktop"] --> B["KWin Cursor Tracking"]
    B --> C["Dynamic Island State Controller"]
    C --> D["QML Island Interface"]
    D --> E["Stats Panel"]
    D --> F["Media Panel"]
    D --> G["Controls Panel"]
    D --> H["Wallpaper Gallery"]
    E --> I["KSystemStats"]
    F --> J["MPRIS"]
    G --> K["Backend Bridge"]
    H --> K
    K --> L["Python Control Service"]
    L --> M["Session and System D-Bus"]
    M --> N["Network and Bluetooth"]
    M --> O["Audio and Power Services"]
    M --> P["KDE System Services"]
```

### Core components

| Component | Responsibility |
|---|---|
| Qt Quick / QML | Native interface and component rendering |
| KDE Plasma | Desktop integration and system services |
| KWin JavaScript | Cursor tracking and hover interaction |
| LayerShell | Wayland overlay window |
| Python | Local backend control service |
| D-Bus | Communication with system services |
| MPRIS | Media player integration |
| KSystemStats | Hardware telemetry |
| `systemd` | User-level backend service management |
| `pytest` | Automated backend and regression testing |

### Project structure

| Directory | Contents |
| --- | --- |
| `package/` | Plasma applet, KConfig schema, QML cards and platform adapters |
| `kwin-script/` | KWin package and hover helper |
| `backend/` | Python control bridge and user service |
| `scripts/` | Capability checks, validation, package builds and transactional deployment |
| `packaging/` | Fedora, Debian/Ubuntu, Arch and openSUSE recipes |
| `tests/` and `tools/` | Regression suite and offscreen previews |
| `docs/` | Installation, compatibility, verification and historical design records |

## Customization

Virtual Notch provides configurable appearance, behavior and feature modules.

### Appearance

- Island width and height.
- Expanded card width.
- Corner radius.
- Background color and opacity.
- Custom accent color.
- KDE system accent integration.
- Artwork-adaptive media accents.
- Rim glow.
- Compact layout.

### Interaction and motion

- Hover activation.
- Dwell duration.
- Activity display duration.
- Slide-away behavior.
- Reduced-motion mode.
- Wallpaper transitions.

### Feature modules

Available configuration options include:

- Media.
- Microphone.
- Notifications.
- System monitoring.
- Audio.
- Network.
- Bluetooth.
- Battery.
- Clipboard.
- Weather.

The configuration schema is available in:

- `package/contents/config/main.xml`

### Default configuration

| Setting | Default |
|---|---|
| Notch width | `136` |
| Notch height | `32` |
| Expanded card width | `420` |
| Dwell duration | `600 ms` |
| Activity duration | `3500 ms` |
| Background | `#0B0C10` |
| Accent | `#C084FC` |
| Artwork accent | Enabled |
| Clipboard | Disabled |
| Reduced motion | Disabled |

## Performance

The application is designed to remain active throughout the desktop session while minimizing unnecessary resource consumption.

Optimization strategies include:

- Visibility-aware hardware monitoring.
- Conditional sensor updates.
- Native KDE integrations.
- Event-driven system activity where supported.
- Configurable animations.
- Reduced-motion support.
- Resource-aware component management.
- Avoidance of Electron and embedded browser runtimes.
- Hover-state and IPC optimization.

The [performance comparison](docs/verification/wayland.md#process-comparison) records the measured CPU and RSS samples.

## Security and privacy

The extended implementation introduces additional security protections around the local control bridge.

Security measures include:

- The bridge service, applet and deployment health check use the fixed loopback endpoint
  `127.0.0.1:19842`. A production `VIRTUALNOTCH_BRIDGE_PORT` override is unsupported.
- Token-based authentication.
- Restricted runtime directory permissions.
- Protected authentication token files.
- HTTP request header validation.
- Host and origin validation.
- Restricted cross-origin access.
- Disabled token-discovery endpoint.
- Wallpaper filesystem containment checks.
- Kernel-level file locking.
- Controlled access to system services.
- Opt-in clipboard integration.

The backend is intended for local desktop integration, not remote network access.

When enabled with a city, weather sends the selected city and forecast coordinates to Open-Meteo. See the [security report](docs/verification/security.md) for the integration and privacy details.

For suspected security issues, contact the maintainers privately rather than publishing credentials, authentication tokens or sensitive logs.

## Testing

The repository includes automated regression tests covering backend functionality, security, deployment and selected UI contracts.

| Test file | Coverage area |
|---|---|
| `test_bridge_concurrency_and_routes.py` | Concurrent requests and HTTP routing |
| `test_bridge_security.py` | Authentication and security boundaries |
| `test_install_rollback.py` | Installation and rollback |
| `test_kwin_and_ui_contracts.py` | KWin interaction and UI contracts |
| `test_environment.py` | Capability, sensor selection and filesystem behavior |
| `test_thermal_state.py` | Hardware thermal state handling |

### Run automated tests

Install `pytest` in an appropriate Python development environment.

From the repository root:

```bash
python3 -m pytest -v
```

### Backend preflight

```bash
python3 backend/control_bridge.py --health
```

Automated tests complement real KDE runtime testing. Passing static and mocked tests alone does not guarantee that every hardware-dependent system operation works on every distribution.

## Troubleshooting

- **Dynamic Island does not appear.** Confirm that you are using Wayland (`echo "$XDG_SESSION_TYPE"`), inspect logs with `journalctl --user -b | grep -i virtualnotch`, and verify that the Virtual Notch KWin helper is enabled under KDE System Settings.
- **System controls are unavailable.** Check the backend service (`systemctl --user status virtualnotch-bridge.service`), inspect backend logs (`journalctl --user -u virtualnotch-bridge.service -b`), and verify that the relevant KDE services and Python D-Bus bindings are installed.
- **Hardware metrics are missing.** Check available system sensors (`busctl --user call org.kde.ksystemstats1 /org/kde/ksystemstats1 org.kde.ksystemstats1 allSensors`). Some hardware does not expose all temperature, fan or power sensors.
- **Hover activation is not working.** Check whether the KWin helper script is enabled and review the configured notch dimensions and activation behavior.
- **Weather is unavailable.** Check your internet connection and configured city name (`./install.sh --city "Your City"`).
- **Installation fails.** Review the installation output and backend logs. Do not manually remove unrelated KDE configuration files while troubleshooting.

## Uninstallation

Run `./uninstall.sh` for a user-level installation. Available preferences are
saved. Use `./uninstall.sh --disable` to disable the overlay and helper in a
running Plasma session. When Plasma is offline, this disables the KWin helper
and keeps the applet installed. Use the applet settings after logging in to
disable its overlay. The bridge is stopped when the user service manager is
reachable. Use `./install.sh --rollback` to restore the previous deployment. Purge is an
explicit option and removes saved preferences and rollback data.
See the [recovery guide](docs/installation.md#disable-recover-or-uninstall).

## Compatibility and limitations

Isolated Wayland verification covers Plasma 6.8.4 on Fedora and a native graphics smoke test on Plasma 6.6.7 on Ubuntu.
Host hardware, compositor features and optional modules determine which
controls are available. Use the
[compatibility and dependency matrix](docs/compatibility.md) and
[verification report](docs/verification/wayland.md) for the tested scope.

## Contributors

### Original creator

- **[wnibraj](https://github.com/wnibraj) — Original creator**: Creator of the original Plasma Virtual Notch project, including the foundational Wayland overlay, virtual notch interaction, media indicators, microphone activity indicators and system monitoring experience.
- Original repository: [wnibraj/plasma-virtual-notch](https://github.com/wnibraj/plasma-virtual-notch)

### Extended implementation and open-source contributions

- **[Ganesh Nil (@GaneshNil)](https://github.com/GaneshNil) — Open-source contributor and extended implementation developer**: Contributed to the evolution of the original Virtual Notch into a modular Dynamic Island and native KDE system control center.

### Major contributions

| Area | Contribution |
|---|---|
| UI/UX redesign | Redesigned the expanded experience into Stats, Media, Controls and Wallpapers panels |
| Modular architecture | Introduced dedicated telemetry, media and control panel components |
| Media experience | Added adaptive artwork accents, refined playback controls and wavy progress visualization |
| Native system controls | Expanded KDE integrations for networking, Bluetooth, audio, brightness, power and notifications |
| Backend engineering | Extended and hardened the Python and D-Bus control bridge |
| Security | Improved local authentication, request validation, runtime permissions and filesystem containment |
| Wallpapers | Enhanced the gallery with favorites, previews, recent wallpapers and transition effects |
| Interaction | Improved hover handling, dwell behavior and island transitions |
| Accessibility | Worked on keyboard interactions, focus behavior, dismissal and reduced motion |
| Performance | Improved resource gating and investigated unnecessary polling and IPC overhead |
| Testing | Added automated backend, security, deployment, thermal-state and UI-contract tests |
| Deployment | Improved installation preflight, service management and rollback mechanisms |
| Documentation | Expanded project documentation and visual demonstration assets |

The recovered history retains the original upstream commits. Contributor commits
record their original fork revisions in `Original-fork-commit` trailers.
See [source provenance](docs/phase1/REPOSITORY_AUDIT.md#source-provenance).

These contributions build on the original project and do not replace the original author's attribution.

## Release candidate

See the [change log](CHANGELOG.md), [release verification](docs/verification/release.md)
and [contribution guide](CONTRIBUTING.md).

## Contributing

Contributions, bug reports, design suggestions and performance improvements are welcome.

To contribute:

1. Fork the repository.
2. Create a dedicated feature or bug-fix branch.
3. Make focused, maintainable changes.
4. Preserve existing functionality and security protections.
5. Run the relevant automated tests.
6. Verify affected features on KDE Plasma.
7. Include screenshots for visual changes.
8. Open a pull request describing your changes.

Example:

```bash
git checkout -b feature/your-improvement
git add .
git commit -m "feat: describe your improvement"
git push -u origin feature/your-improvement
```

When reporting an issue, include:

- Linux distribution.
- KDE Plasma version.
- Qt version.
- Wayland session information.
- Steps to reproduce.
- Expected and actual behavior.
- Relevant logs or screenshots.

Do not include authentication tokens or sensitive personal information.

## Acknowledgements

This project builds upon the original work of [@wnibraj](https://github.com/wnibraj) and the open-source Linux desktop ecosystem.

Special acknowledgement to:

- KDE and KDE Plasma developers.
- Qt and Qt Quick developers.
- KWin and Wayland contributors.
- MPRIS and D-Bus projects.
- Open-Meteo.
- The Linux open-source community.

## License

Distributed under the GNU General Public License, version 2 or later (`GPL-2.0-or-later`).

See [LICENSE](LICENSE) for the complete license terms.

Original copyright and license notices remain applicable to the respective contributions.

<p align="center">
  Built for KDE Plasma. Designed for everyday desktop experiences.
</p>

<p align="center">
  <a href="https://github.com/wnibraj/plasma-virtual-notch">Original Project</a> •
  <a href="https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch">Extended Project</a> •
  <a href="https://github.com/GaneshNil">Contributor Profile</a>
</p>
