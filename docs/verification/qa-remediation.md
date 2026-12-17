# Virtual Notch 2.1.0 QA remediation

This audit covers the local candidate after independent review of `b3adb86`.
The release targets Plasma 6.6+ on Wayland. The earlier graphics results for
Plasma 6.6.7 and 6.8.4 remain in [Wayland verification](wayland.md).

| Finding | Change and check |
| --- | --- |
| DEB archive permissions | The builder assigns mode 0755 to the staging root before creating the archive. The archive validator requires a single 0755 root and world traversal on every directory. A restrictive-umask build produced `drwxr-xr-x root/root ./`. |
| GPU auto-discovery | GPU, battery, fan and SSD overrides default to empty. Schema and sensor-selection tests cover automatic discovery and ambiguous devices. Existing explicit overrides are retained. |
| Runtime packages | The four distribution recipes declare Plasma5Support as a hard dependency of the packaged bridge integration. PowerDevil, BlueZQt and KCMUtils are optional providers. Module availability is reported by the environment check. |
| Output discovery | The KWin script rescans when the active output has no matching window. The test covers an early window-added event with incomplete output geometry and later second-output discovery. |
| USB roadmap | Module I is deferred until after 2.1.0. The unused configuration entry was removed. |
| Output matching | The applet tolerates a one-pixel difference in origin and size and uses a matching host connector to disambiguate identical geometries. Automated checks cover negative origins, fractional rounding and mirrored geometries. |
| Deployment lifecycle | Offline disable leaves the package and saved applet preferences intact. Restoration reuses an existing applet before creating one. Successful purge removes the project lock, and a queued operation retries if it acquired the old inode. See the [rollback and disable instructions](../installation.md#disable-recover-or-uninstall). |
| Hover IPC | The regression test checks one departure reset and zero calls for idle output handoffs. A separate comparison counted 1,000 calls on `b3adb86` and zero on the updated script for 1,000 idle crossings. This measures messaging only. |
| openSUSE | The spec uses the package names reported by Tumbleweed and includes a changelog, KCMUtils, and the optional providers. Capability detection recognizes `plasma6-workspace`, `kwin6` and the `plasma6-kwin` alternative. |
| UI and bridge | The applet and package description show the Wayland minimum. The compact equalizer uses the layout height. The wallpaper hook resolves Bash through the desktop PATH. The service, QML client and deployment health check use fixed loopback port 19842. |

The bridge retains KDE's executable DataSource behind its feature loader.
Qt's local-file XMLHttpRequest access requires a process-wide opt-in, so the
packaged applet keeps the existing owner-only token reader. [KDE DataSource porting guidance](https://develop.kde.org/docs/plasma/widget/porting_kf6/#new-plasma5support-library) and [Qt local-file access documentation](https://doc.qt.io/qt-6/qml-qtqml-xmlhttprequest.html#accessing-local-files) describe the interfaces.

## Checks

- Pytest passed 62 tests and four subtests, including bridge security, deployment recovery, KWin routing, and archive permissions.
- ShellCheck 0.10.0 passed all tracked shell scripts. Source validation passed the Python, JavaScript, Bash, JSON and XML syntax checks.
- The Fedora Qt 6.12.1 QML lint run reported zero `unqualified` and `block-scope-var-declaration` warnings. The remaining unused import notices and static Plasma audio model diagnostics are recorded in the lint log. The offscreen audio-import fixture verified the corresponding registered types.
- Fedora 45 with Plasma and KWin 6.8.4 mapped both notch surfaces in a nested two-output Wayland session. The protocol captured two distinct output handles and the Controls card entering on-demand keyboard interaction. Update, disable, rollback and purge passed with two applet instances. Both overlay preferences were restored, and purge removed the project lock. The fixture had no systemd user manager.
- Four software-rendered Qt Quick comparisons with `b3adb86` showed identical clock, microphone and expanded Stats frames. The media frame differed by 14 pixels in the animated equalizer area. These snapshots do not measure animation frame rate.

## Packaging scope

| Artifact | Verification |
| --- | --- |
| Native | The plasmoid, KWin script and source installer archive passed ID, manifest, entry and SHA-256 validation. |
| DEB | Built and inspected with `dpkg-deb` 1.22.22 in Debian 13. The Debian unstable resolver accepted the package with Plasma 6.7.4. A full DEB desktop install was not tested for this revision. |
| Arch | `makepkg` built with dependencies installed in the official Arch container. Pacman verified 73 files with zero altered, then removed the package. |
| Fedora | Built on Fedora 45. The local digest check, install, file verification and removal passed with a copied package database and disposable filesystem mounts. |
| openSUSE | Built using RPM 4.20.1 in an official Tumbleweed 20261215 container. RPM digests and the Zypper dependency transaction simulation passed. Full installation was blocked by the disposable namespace's UID/GID mapping while installing the distro's `fuse3` prerequisite. |

The four distro payloads matched all 44 applet and KWin files, the bridge and the expected service path and modes. Fedora build policy normalized the Python shebang.

The local artifacts are unsigned. See the packaged SHA-256 manifests and
[security report](security.md) for the validation scope. Hardware input,
physical mixed-scale and mirrored displays, GPU acceleration and Plasma 6.6
graphics on this updated revision were not tested. If Plasma is offline,
emergency disable switches off the KWin helper and preserves the applet.
Disabling its overlay requires a running shell.
