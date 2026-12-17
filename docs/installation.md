# Install and recover Virtual Notch

## User-level installation

1. Extract the combined archive. Run the following from its directory inside
   your Plasma Wayland session.

   ```bash
   ./install.sh --check
   ./install.sh --dry-run
   ./install.sh
   ```

2. Open KDE’s widget picker. Add **Virtual Notch Dynamic Island** to the panel
   or desktop on the intended screen. The compact notch normally displays
   near the screen’s top center.
3. In System Settings → Window Management → KWin Scripts, confirm that
   **Virtual Notch hover** is enabled. Hover near the upper edge of the notch
   and dwell to expand it.
4. Enable features in the applet’s settings. The installer starts the
   bridge on a fresh install when a systemd user manager is available.
   If the service was disabled on an earlier deployment, enable it when needed:

   ```bash
   systemctl --user enable --now virtualnotch-bridge.service
   ```

KPackage tools and core Plasma QML modules are required. Check the
[dependency matrix](compatibility.md) for distro guidance. `--check`
reports package metadata, installed commands and current D-Bus ownership.
A provider can start on demand even when it has no current owner. A QML
module can be present on disk and still fail to load. The applet reports
unavailable optional providers through its controls or the Plasma log.

The native `.plasmoid` and `.kwinscript` can also be installed separately
with KDE’s package tools. The combined installer supplies the optional Python
bridge and transactional handling. On Fedora Kinoite use the user-level
archive with the Plasma dependencies already present in your deployment.

## Update

Keep your existing widget instances in KDE. Extract the new bundle into its
own directory and run `./install.sh --update` from there. The applet and KWin
IDs stay the same. A Plasma or KWin session can hold QML from the old build
until it reloads the applet or until the next login. Log out and back in
if the existing instance still shows the old runtime. A reboot is unnecessary.

Weather is configured per applet in **General**. If you already have an
applet instance, `./install.sh --city "Your City"` sets its city. An empty
value clears it. For custom hardware, the General page accepts existing
KSystemStats overrides for the GPU group, battery group, fan and storage
temperature.

## Disable, recover or uninstall

| Intent | Command and behavior |
| --- | --- |
| Emergency disable | `./uninstall.sh --disable` disables the overlay, helper and bridge. If Plasma is unavailable, the command keeps the applet package and preferences and disables the KWin helper. Turn off the overlay in the applet settings at your next login. If the user service manager is unavailable, stop the bridge once it is reachable. |
| Roll back | `./install.sh --rollback` restores the previous project snapshot. It restores managed files, the KWin plugin key, unit state when systemd is available, and saved applet preferences for accessible containments. |
| Uninstall | `./uninstall.sh` removes user-installed components. When Plasma is available it saves project applet preferences before removing project instances. Unlock widgets in KDE if Plasma refuses removal. If Plasma is unavailable, the configuration of existing instances remains in Plasma. |
| Reinstall with saved preferences | `./install.sh --restore-preferences` reapplies the saved preferences to their accessible containments when Plasma is running. |
| Remove all retained project settings | `./uninstall.sh --purge` removes project state, the deployment lock and the rollback snapshot. |

A recovery snapshot covers the project only and is stored in
`${XDG_STATE_HOME:-$HOME/.local/state}/virtualnotch`. A crash or interruption
that leaves a pending operation triggers recovery on the next mutating
command. The previous successful transaction remains available until a
later transaction replaces it. Restore an applet after disabling it using
the rollback command or its **Show the Virtual Notch overlay** setting
and the relevant KWin and service controls.

For a distro package, use that package manager to remove the system files.
Remove the applet instance through Plasma and disable any user-enabled
helper and service through their own UI or user service commands. See
[distribution packaging](../packaging/README.md).
