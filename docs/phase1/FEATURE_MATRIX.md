# 4. Feature Implementation Matrix

This table records the original design goals. The recovered source has native
settings, four dashboard pages and the corresponding modules in
`package/contents/ui/modules/`. USB is a reserved configuration key without a
device provider. Clipboard is opt-in and uses the Python bridge and Klipper.

| Module / Feature | Original Repo Status | Target Architecture | Implementation Strategy | Dependencies |
| :--- | :--- | :--- | :--- | :--- |
| **Clock & Calendar** | Present (text clock) | **Enhanced Modular** | Shows time in compact mode; date and time in expanded card. | `QtQuick` |
| **Weather** | Present (Open-Meteo) | **Optimized Modular** | Configurable city, geocoding cache, 15m throttle, retry backoff. | `XMLHttpRequest` |
| **Microphone Activity** | Present (pulse/pipewire) | **Hardened Modular** | PipeWire SourceOutput monitoring with customizable ignore list. | `org.kde.plasma.private.volume` |
| **Media (MPRIS)** | Partial (info & eq only) | **Full Interactive Controls** | Track, artist, art, animated EQ + Play/Pause/Next/Prev buttons. | `org.kde.plasma.private.mpris` |
| **System Monitoring** | Present (StatsCard) | **Modular Sensor Engine** | Configurable visible rows, lazy activation on expansion. | `org.kde.ksysguard.sensors` |
| **Notifications** | Absent | **New Module** | Shows active alerts, preview popup on arrival, dismissal. | `org.kde.notificationmanager` |
| **Network (Wi-Fi)** | Absent | **New Module** | SSID, signal quality, quick NM panel action. | `org.kde.networkmanager` / `plasma-nm` |
| **Bluetooth** | Absent | **New Module** | Adapter state, connected device name & battery. | `org.kde.bluezqt` |
| **Audio Controls** | Absent (volume display) | **New Module** | Master volume slider, mute toggle, default sink name. | `org.kde.plasma.private.volume` |
| **Battery & Power** | Present (sensor only) | **Dedicated Power Module** | Charging status, time remaining, power profile. | `org.kde.plasma.private.battery` |
| **USB Device Alert** | Absent | **Planned** | Device provider not implemented. | `Solid` / D-Bus signal |
| **Clipboard History** | Absent | **Safe Module (Opt-in)** | Most recent text item with privacy mask/toggle. | Klipper D-Bus via the control bridge |
| **Graphical Settings** | Absent (cli/xml only) | **Full KCM Configuration UI** | KDE Config tab pages for Appearance, Modules, Behaviors. | `package/contents/ui/config*.qml` |

