# 1. System Environment Report

**Project:** Modular KDE Plasma Dynamic Island  
**Date:** 2026-11-13  
**Target Environment:** Fedora Linux 45 (KDE Plasma Desktop Edition)

---

## 1. Operating System & Kernel (Verified)
- **Distribution:** Fedora Linux 45 (KDE Plasma Desktop Edition)
- **Kernel:** 7.2.11-300.fc45.x86_64
- **Architecture:** x86_64
- **Init / Service Manager:** systemd 258+

## 2. Desktop Environment & Display Architecture (Verified)
- **Desktop Environment:** KDE Plasma 6.8.2
- **KWin Compositor:** 6.8.2-3.fc45.x86_64
- **Frameworks:** KF6 (kcoreaddons 6.31.0-1.fc45)
- **Session Type:** Wayland (`XDG_SESSION_TYPE=wayland`, `WAYLAND_DISPLAY=wayland-1`)
- **Display Server Protocol:** Wayland with `org.kde.layershell` (Layer Shell Qt 6.8.2)

## 3. Hardware Specifications (Audited)
- **Machine / Model:** Dell 15 D15260 (Dual Boot with Windows 11)
- **Processor:** Intel Core Ultra 5 225H (Arrow Lake architecture, 14 cores)
- **Graphics:** Intel Integrated Arrow Lake-P Graphics (i915 driver / Mesa ARL)
- **Primary Display:** eDP-1 (1920 × 1080 @ 60 Hz, BOE Panel)
- **RAM:** 16 GiB (approx. 15 GiB usable, 8 GiB zram swap enabled)
- **Audio Server:** PipeWire 1.6.11-1.fc45 with WirePlumber 0.5.19-1.fc45
- **Battery:** Dell Battery (40.2 Wh design capacity)
- **Storage:** 512 GB NVMe SSD (`/dev/nvme0n1`, Btrfs root filesystem)

## 4. Installed KDE & Qt Subsystems (Verified via RPM)
- `qt6-qtdeclarative-6.11.2-2.fc45.x86_64`
- `plasma-workspace-6.8.2-1.fc45.x86_64`
- `plasma-nm-6.8.2-2.fc45.x86_64`
- `plasma-pa-6.8.2-1.fc45.x86_64`
- `libksysguard-6.8.2-1.fc45.x86_64`
- `kpackagetool6`, `kwriteconfig6`, `busctl` all present in `/usr/bin/`

## 5. Verified Available QML Modules on Host
Located in `/usr/lib64/qt6/qml/`:
- `org.kde.layershell` (LayerShell window management)
- `org.kde.ksysguard.sensors` (Sensor daemon integration)
- `org.kde.plasma.private.volume` (PipeWire / PulseAudio integration)
- `org.kde.plasma.private.mpris` (Media playback controls)
- `org.kde.plasma.networkmanagement` & `org.kde.networkmanager` (NetworkManager connectivity)
- `org.kde.bluezqt` & `org.kde.bluedevil` (Bluetooth device state & actions)
- `org.kde.notificationmanager` (KDE notification daemon model)
- `org.kde.plasma.private.battery` & `batterymonitor` (Power management)
- `org.kde.plasma.private.clipboard` (Klipper integration)
- `QtQuick.Shapes`, `QtQuick.Effects`, `QtQuick.Layouts`, `org.kde.kirigami`

## 6. Safety & Dual-Boot Constraints
- The machine is a dual-boot setup with Windows 11.
- Strict directive: No commands modifying `/boot`, EFI partitions, partition tables, or root system files.
- Widget installation and testing must remain strictly user-local (`~/.local/share/plasma/plasmoids/` and `~/.local/share/kwin/scripts/`).

