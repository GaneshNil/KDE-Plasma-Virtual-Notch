# 8. Security, Dual-Boot Safety & Rollback Plan

## 1. Dual-Boot Safety Guardrails
- **Host Context:** Dual-boot system with Windows 11 and Fedora 45 on NVMe SSD (`/dev/nvme0n1`).
- **Strict Guardrails:**
  - Zero modifications to `/boot`, `/boot/efi`, `/etc/fstab`, or EFI variables.
  - Zero root (`sudo`) operations required for widget installation or runtime.
  - All files installed strictly under user directories:
    - Plasmoid: `~/.local/share/plasma/plasmoids/io.github.wnibraj.virtualnotch/`
    - KWin script: `~/.local/share/kwin/scripts/virtualnotch/`
    - Config: `~/.config/plasma-org.kde.plasma.desktop-appletsrc` and `~/.config/kwinrc`

---

## 2. Configuration Backup Procedure
Before any deployment or upgrade:
1. Automatically create timestamped backups of user configuration files:
   - `cp ~/.config/plasma-org.kde.plasma.desktop-appletsrc ~/.config/plasma-org.kde.plasma.desktop-appletsrc.bak-$(date +%s)`
   - `cp ~/.config/kwinrc ~/.config/kwinrc.bak-$(date +%s)`
2. Preserve original source repo in pristine state (`git checkout main`).

---

## 3. Instant Rollback & Uninstallation
The updated uninstallation and rollback script will guarantee a clean return to baseline:
1. Safely evaluate PlasmaShell script to remove all instances of the applet from desktop/panels.
2. Unload and delete KWin companion script from `kwinrc`.
3. Remove plasmoid package via `kpackagetool6 -t Plasma/Applet -r io.github.wnibraj.virtualnotch`.
4. Remove KWin script package via `kpackagetool6 -t KWin/Script -r virtualnotch`.
5. Restore backup config files if requested.
6. Trigger non-disruptive KWin reconfigure and Plasma refresh.

