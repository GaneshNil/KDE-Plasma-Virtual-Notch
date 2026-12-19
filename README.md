# Virtual Notch for KDE Plasma

Virtual Notch adds a Dynamic Island to the top of your screen on **KDE Plasma 6 on Wayland (6.6 or newer)**. It shows a compact clock and activity indicators, then expands into a dashboard for system stats, media, desktop controls, and wallpapers.

[Install from Terminal](#quick-install-from-terminal) · [See the features](#feature-gallery) · [Use the notch](#use-the-notch) · [Update or uninstall](#update-disable-or-uninstall)

![Virtual Notch expanded to show the system stats dashboard](docs/screenshots/notch-card.png)

*System stats preview with sample readings.* [Watch the notch expand and switch views](docs/demo.gif).

## How it works

- **Plasma widget.** The widget draws a Wayland overlay on the screen where you added it. While compact, the overlay lets mouse clicks reach the window underneath.
- **KWin script.** The hover helper tracks the pointer on each screen. Hold the pointer at the top edge above the notch to expand it. When slide-away is enabled, moving near the compact notch lets it tuck out of the way.
- **Optional control bridge.** A local, per-user Python service handles wallpaper browsing and application, opt-in clipboard actions, and supported system controls. The clock and hover behavior work without the bridge. Audio, Bluetooth, Wi-Fi, media, and hardware readings depend on their KDE providers and your hardware.

## Install from GitHub

Use a **Plasma 6.6+ Wayland** session. In Konsole, run `echo "$XDG_SESSION_TYPE"` and check that it prints `wayland`. You will need Bash, Python 3.10 or later, KDE's `kpackagetool6`, `kreadconfig6` and `kwriteconfig6`, and the LayerShellQt QML module. [Compatibility and dependencies](docs/compatibility.md)

### Quick install from Terminal

Paste this whole block into Konsole as your regular desktop user. It downloads **Virtual Notch 2.1.0 RC 2**, verifies the SHA-256 checksum, and installs it for your account. [GitHub prerelease](https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch/releases/tag/v2.1.0-rc.2)

```bash
bash -c '
set -euo pipefail
dir=$(mktemp -d)
cleanup() { rm -rf -- "$dir"; }
trap cleanup EXIT
cd "$dir"
file=virtualnotch-2.1.0.tar.gz
curl -fLSs --proto "=https" -o "$file" \
  "https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch/releases/download/v2.1.0-rc.2/$file"
printf "%s  %s\n" "4d45272eff6b3a078f0f76153088a9db4716fb8cef73cc36efc809744bd51014" "$file" | sha256sum --check -
tar -xzf "$file"
cd virtualnotch-2.1.0
./install.sh
'
```

When the installer prints **Virtual Notch packages verified**, [add the widget and enable hover](#add-the-widget-and-enable-hover).

### Manual download or source checkout

**From the prerelease**, download `virtualnotch-2.1.0.tar.gz`, open Konsole in the download folder, and extract it. [Release downloads](https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch/releases/tag/v2.1.0-rc.2)

```bash
tar -xzf virtualnotch-2.1.0.tar.gz
cd virtualnotch-2.1.0
```

**From source**, choose **Code → Download ZIP** on GitHub, or clone the repository in Konsole.

```bash
git clone https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch.git
cd KDE-Plasma-Virtual-Notch
```

Once you are in the folder containing `install.sh`, run:

```bash
./install.sh --check
./install.sh --dry-run
./install.sh
```

The first command reports dependencies, the second checks the planned deployment, and the third installs the widget, KWin helper, and optional bridge. On a fresh install, the bridge starts if a systemd user manager is available.

### Add the widget and enable hover

1. Right-click an empty part of the desktop and choose **Enter Edit Mode → Add or Manage Widgets**. Search for **Virtual Notch Dynamic Island** and add it to the desktop or a panel on the screen where you want the notch.
2. In **System Settings**, search for **KWin Scripts**. Confirm **Virtual Notch hover** is checked and apply any changes.
3. Exit edit mode. Look near the top center of your screen for the compact notch. Hold the pointer at the top edge directly above it for about 0.6 seconds to open the dashboard.

For separate `.plasmoid` and `.kwinscript` installation or distro packages, see the [installation guide](docs/installation.md) and [packaging guide](packaging/README.md).

## Feature gallery

| Clock and weather | Media activity | Microphone activity |
| --- | --- | --- |
| ![Compact clock and weather above a browser tab strip](docs/screenshots/notch-idle.png) | ![Compact notch showing the current track and equalizer](docs/screenshots/notch-music.png) | ![Compact notch showing the microphone icon and active app](docs/screenshots/notch-mic.png) |

| Media player | Quick controls |
| --- | --- |
| ![Media tab with track information, playback progress, and playback controls](docs/screenshots/notch-media.png) | ![Controls tab with Wi-Fi, Bluetooth, audio, power, and notification controls](docs/screenshots/notch-controls.png) |

### Wallpaper gallery

![Wallpapers tab with image previews, favorites, transition picker, and Apply button](docs/screenshots/notch-wallpapers.png)

These previews use sample data. Available controls and sensor readings depend on your KDE services and hardware.

## Use the notch

| Tab | What you can do |
| --- | --- |
| **Stats** | See available CPU, GPU, memory, storage, battery, and fan readings. |
| **Media** | View track information and control compatible MPRIS players. |
| **Controls** | Adjust supported audio, Wi-Fi, Bluetooth, brightness, power, and notification settings. |
| **Wallpapers** | Browse your wallpaper folder, save favorites, and apply images with transitions when the bridge is running. |

Open **Configure Virtual Notch Dynamic Island** from the widget's context menu. Use **General** to set the dwell time and weather city, **Appearance** to change colors and motion, and **Modules** to toggle features. Weather contacts Open-Meteo after you set a city. Clipboard access is opt-in. [Security and privacy](docs/verification/security.md)

## Update, disable, or uninstall

Run the appropriate command from the extracted bundle or checkout. If you used the quick install, the command cleaned up its temporary files, so [download and extract the bundle](#manual-download-or-source-checkout) before running these commands. For updates, use the **new** bundle or checkout and keep your current widget instance.

| Goal | Command |
| --- | --- |
| Update a user installation | `./install.sh --update` |
| Restore the previous project snapshot | `./install.sh --rollback` |
| Disable in a running Plasma session | `./uninstall.sh --disable` |
| Uninstall and retain available preferences | `./uninstall.sh` |
| Uninstall and remove retained settings and rollback data | `./uninstall.sh --purge` |

If the previous build is still visible after an update, log out and back in. For offline disable and distro-package removal, follow the [recovery instructions](docs/installation.md#disable-recover-or-uninstall).

## Troubleshooting

- **The widget is missing from the picker.** Run `./install.sh --check` again and review the installer output. After a successful install, reopen the widget picker or log out and back in.
- **The notch is missing or will not open.** Check that the session is Wayland, the widget is on the intended screen, **Show the Virtual Notch overlay** is selected in its settings, and **Virtual Notch hover** is enabled in KWin Scripts.
- **Wallpaper or other bridge features are unavailable.** Check the service with `systemctl --user status virtualnotch-bridge.service`. To enable the installed bridge, run `systemctl --user enable --now virtualnotch-bridge.service`. If a setting is still unavailable, check the corresponding optional provider in the installer report.
- **A hardware reading is missing.** Check the optional KSystemStats provider and your hardware's sensor support. Use a manual sensor override in **General** if automatic discovery cannot choose between multiple devices.

For a bug report, include your distribution, Plasma version, the output of `./install.sh --check`, and steps to reproduce. Remove tokens and private information from logs before sharing them. [GitHub Issues](https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch/issues)

## Project and license

See the [changelog](CHANGELOG.md), [verification results](docs/verification/qa-remediation.md), and [contribution guide](CONTRIBUTING.md). The source lives in `package/` (Plasma widget), `kwin-script/` (hover helper), and `backend/` (control bridge).

This fork is maintained by [Ganesh Nil](https://github.com/GaneshNil). The original project and upstream credits are documented in [source provenance](docs/phase1/REPOSITORY_AUDIT.md#source-provenance).

Distributed under the [GNU General Public License, version 2 or later](LICENSE). Original copyright and license notices apply to their respective contributions.
