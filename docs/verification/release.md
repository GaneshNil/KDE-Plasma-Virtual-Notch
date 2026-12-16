# Virtual Notch 2.1.0 release verification

Candidate artifacts are local and unsigned. The native archive is the primary
distribution method. This report records the environment associated with
each completed check.

| Verification | Result |
| --- | --- |
| Repository source | All 62 tracked paths from the recovered fork were initially present as ordinary Git entries. Subsequent changes removed the duplicate Python bridge and added package, test and documentation files. Upstream commits and the GPL license remain in the branch. |
| Syntax and manifests | Bash, JavaScript, Python, XML, JSON, SVG, package identity and checksum checks passed. QML lint reports warnings including four unresolved foreign audio references in the applet code. An offscreen Qt 6.12 check instantiated the three referenced audio model types. Sound I/O was not tested there. |
| Regression tests | 50 passed. The mocked deployment tests use disposable XDG roots and a localhost test server. |
| Fedora 45, Plasma 6.8.4 | A nested software-rendered desktop passed the 2.0.0-to-2.1.0 user upgrade, disable, rollback, default uninstall, reinstall with preserved preferences, and purge. Earlier runs exercised single- and dual-output overlay geometry and missing providers. The nested test has no live systemd user manager. See [Wayland verification](wayland.md). |
| Ubuntu 26.04, Plasma/KWin 6.6.7 LTS, Qt 6.10.2, LayerShellQt 6.6.4 | Native graphics smoke test passed. The native applet and KWin archives installed, the helper loaded, and KWin accepted the 158 × 34 compact surface and a 522 × 389 Controls surface. Missing power, brightness and Bluetooth providers stayed isolated. |
| Native artifacts | Matched SHA-256 checksums across two archive builds with the same source and epoch. KPackage installed both archives during the Fedora desktop test. |
| Fedora RPM | Built with Fedora tooling. Package digests, file installation, RPM verification and removal passed in a disposable RPM root. Systemd service reload in a booted RPM environment was not tested. |
| Debian DEB | Built, inspected and extracted with Debian trixie package tools. The payload matched candidate source. This version requires Plasma 6.6 or later. Full installation was blocked by the Ubuntu fixture’s namespace UID mapping while configuring desktop dependencies. |
| Arch package | Built with normal source checksum and dependency checks using the Arch tooling. Pacman installed, inspected and removed the package in a disposable image. |
| openSUSE | RPM recipe prepared and parsed with RPM tools. Build and install in an openSUSE environment were not tested. |
| GitHub Actions | YAML, action pins and embedded shell syntax validated locally. The workflows have not run on GitHub. |

## Interpretation of the Plasma 6.6 result

The fixture ran Ubuntu’s Plasma and KWin packages under a disposable D-Bus
and a software-rendered Mutter parent. The package manager could unpack the
desktop dependencies, but some system configuration scripts required user
and group mappings that the namespace did not provide. A separate native
KPackage smoke test used the extracted Ubuntu desktop shell assets and
ran without a systemd user manager. These results establish that the
notch and Controls can load on the recorded 6.6 build. They do not
establish a full Ubuntu distro-package install, device controls, or stability
on a normal login session.

## Remaining release gates

- Graphical screenshot capture with hardware rendering, physical keyboard and
  pointer interactions, mixed DPI, display hotplug, fullscreen and lock
  behavior, and suspend or resume on normal desktops.
- Hardware integrations on representative Intel, AMD and NVIDIA systems.
  Ambiguous thermal or sensor values remain unavailable. AMD thermal
  thresholds are not verified.
- Release-wide check of required KDE Store fields and artwork provenance.
- Maintainer decision about prior public history containing private desktop
  settings. The current candidate tree excludes the files.

See [compatibility](../compatibility.md), [installation and rollback](../installation.md),
[security](security.md), and the [baseline and performance comparison](wayland.md).
