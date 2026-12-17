# Compatibility and dependencies

Desktop compatibility refers to the exact Plasma, Qt, distribution and
session combination tested. A successful package build verifies packaging
only. See [Wayland results](verification/wayland.md) and
[release verification](verification/release.md) for the earlier cases and
[QA verification](verification/qa-remediation.md) for the revised candidate.

| Environment | Status | Evidence |
| --- | --- | --- |
| Fedora 45, Plasma/KWin 6.8.4, Qt 6.12.1, Wayland | Verified in an isolated desktop | Native package lifecycle and single- and dual-output overlay tests. Physical graphics and input were not tested. |
| Ubuntu 26.04, Plasma/KWin 6.6.7 LTS, Qt 6.10.2, Wayland | Verified native graphics smoke test | Native archives registered, the helper loaded, and compact and Controls surfaces mapped. The full DEB lifecycle and physical input were not tested. |
| Plasma 6.7 and future Plasma 6, Wayland | Not tested | The applet probes imports and session capabilities. |
| Plasma 6.0–6.5 | Unsupported by this candidate | An older LayerShellQt property is guarded, but matching the imports and proving the complete interaction contract still require verification. |
| Plasma 5.27 LTS | Planned feasibility study | Requires a separate Qt 5/KF5 applet and KWin work. |
| X11 Plasma | Unsupported overlay | A fallback settings icon is available if the applet is loaded without a supported Wayland overlay. Plasma 6.8 has no native X11 session. |
| Debian trixie | Package tools and dependency resolver tested | Built and inspected the DEB. The final DEB requires Plasma 6.6 or later. Its KDE desktop was not tested. |
| Debian unstable with Plasma 6.7.4 | Dependency simulation passed | The full package transaction and its KDE desktop were not tested. |
| Arch Linux | Package lifecycle verified | `makepkg` and Pacman tests in the Arch image. Its KDE desktop was not tested. |
| openSUSE Tumbleweed 20261215 | Package build and dependency resolver verified | Desktop and complete installation not tested. |
| Full Kubuntu installation, KDE neon, Kinoite, EndeavourOS and Manjaro | Not tested as complete installations | Package-manager or build family alone does not establish desktop behavior. |

USB storage insert/remove toasts (roadmap Module I) are deferred until after 2.1.0.

## Dependency classes

| Class | Components |
| --- | --- |
| Mandatory core | KDE Plasma 6, Qt 6 Quick/Layouts/Controls/Shapes/Effects, Plasma QML and Kirigami. The overlay needs Qt Wayland and compatible LayerShellQt. The hover helper needs KWin scripting and the Plasma session bus. System packages also require Plasma5Support for the isolated bridge token reader. |
| User installers | Bash, Python 3.10 or later, `kpackagetool6`, `kreadconfig6`, `kwriteconfig6` and `busctl`. `qtpaths6` supplies the installed Qt version and QML path for diagnostics. |
| Optional bridge | Python 3.10 or later, systemd user service and, for system operations, compatible Python D-Bus bindings and service owners. The KDE wallpaper tool is needed for standard wallpaper application. |
| Optional UI providers | plasma-pa for audio/mic, MPRIS and KDE’s MPRIS adapter for media, NotificationManager, Plasma NetworkManager, BlueZQt, PowerDevil, the KDE battery module, KSystemStats and KCMUtils. Missing providers are loaded independently. |
| External data | Open-Meteo when a weather city is configured. Docker status requires existing permission to inspect the corresponding Docker service. |
| Development and testing | Python/pytest, Node.js, Bash, matching Qt tools, ShellCheck, and isolated copies of the supported Plasma sessions. |
| Packaging | Python ZIP/TAR tooling, RPM build tools or `dpkg-deb` or `makepkg`, and each package manager’s dependency solver. |

The LayerShellQt QML package is typically `layer-shell-qt` on Fedora and
Arch and `qml6-module-org-kde-layershell` on Debian. Check release-specific
package names through DNF, APT, Pacman or Zypper and see
[packaging recipes](../packaging/README.md) for declared dependencies.
The installer never runs a system package-manager transaction.
