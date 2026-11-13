# 3. Dependency & API Compatibility Audit

**Target Environment:** Fedora 45 / KDE Plasma 6.8.2 / Wayland / Qt 6.11.2

---

## 1. QML Modules Audit & Verification

All required QML modules were verified directly against the host system at `/usr/lib64/qt6/qml`:

| QML Module | Provider Package | Status on Host | Usage in Dynamic Island |
| :--- | :--- | :--- | :--- |
| `QtQuick` | `qt6-qtdeclarative` | **Verified Present** | Core visual elements, animations, timers |
| `QtQuick.Layouts` | `qt6-qtdeclarative` | **Verified Present** | Column/Row layouts in expanded card |
| `QtQuick.Shapes` | `qt6-qtdeclarative` | **Verified Present** | Notch outline with concave fillet shoulders |
| `QtQuick.Effects` | `qt6-qtdeclarative` | **Verified Present** | MultiEffect (glow, drop shadow, rim alpha) |
| `org.kde.layershell` | `layer-shell-qt` | **Verified Present** | Click-through Wayland layer-shell overlay |
| `org.kde.plasma.plasmoid` | `plasma-framework` | **Verified Present** | Plasmoid configuration and lifecycle |
| `org.kde.kirigami` | `kf6-kirigami` | **Verified Present** | System font tokens, icons, standard units |
| `org.kde.ksysguard.sensors` | `libksysguard` | **Verified Present** | Hardware monitoring (CPU, GPU, RAM, Fan, SSD) |
| `org.kde.plasma.private.volume` | `plasma-pa` | **Verified Present** | PipeWire microphone & audio stream monitoring |
| `org.kde.plasma.private.mpris` | `plasma-workspace` | **Verified Present** | MPRIS player tracking, album art, controls |
| `org.kde.notificationmanager` | `plasma-workspace` | **Verified Present** | Active notification model & dismissal |
| `org.kde.networkmanager` | `plasma-nm` | **Verified Present** | Wi-Fi connection, SSID, signal strength |
| `org.kde.bluezqt` | `bluez-qt` | **Verified Present** | Bluetooth adapter status, connected devices |
| `org.kde.plasma.private.battery` | `plasma-workspace` | **Verified Present** | Power management, AC status, percentage |
| `org.kde.plasma.private.clipboard` | `plasma-workspace` | **Verified Present** | Klipper clipboard integration |

---

## 2. D-Bus Services & Daemon Compatibility

| Service Name | Object Path & Interface | Purpose | Status & Fallback |
| :--- | :--- | :--- | :--- |
| `org.kde.plasmashell` | `/PlasmaShell` (`evaluateScript`) | KWin script sends hover zone updates | **Standard KDE API**; fallback to local input toggle |
| `org.kde.KWin` | `/Scripting` (`loadScript`, etc.) | Companion script lifecycle management | Verified working via `kpackagetool6` |
| `org.kde.ksystemstats1` | `/org/kde/ksystemstats1` | Sensor discovery (`allSensors`) | Verified available; automatically detects hardware |
| `org.freedesktop.Notifications` | D-Bus signal listener | Notification interception | Leverages `org.kde.notificationmanager` QML |
| `org.freedesktop.UPower` | Device paths | Battery / AC detection | Redundant with `org.kde.plasma.private.battery` |
| `org.kde.Solid` | Hardware device changes | USB device insertion/removal | Supported via QML Solid/KActivities or udev D-Bus |

---

## 3. Deprecated APIs to Avoid
- **Plasma 5 PlasmaCore.DataSource:** Deprecated in Plasma 6 in favor of direct QML plugins (`org.kde.ksysguard.sensors`, `org.kde.plasma.private.*`).
- **Plasma 5 GraphicalEffects:** Replaced by `QtQuick.Effects` `MultiEffect` (Qt 6 native).
- **Direct `/proc` or `/sys` file polling in QML:** Avoided to ensure low CPU and zero file descriptor leaks.

