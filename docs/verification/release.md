# Virtual Notch 2.1.0 release verification

Candidate artifacts are local and unsigned. The native archive is the primary
distribution method. This report records the environment associated with
each completed check.

| Verification | Result |
| --- | --- |
| Repository source | All 62 tracked paths from the recovered fork were initially present as ordinary Git entries. Subsequent changes removed the duplicate Python bridge and added package, test and documentation files. Upstream commits and the GPL license remain in the branch. |
| Syntax and manifests | Bash, JavaScript, Python, XML, JSON, SVG, package identity and checksum checks passed. QML lint reports warnings including four unresolved foreign audio references in the applet code. The equivalent types instantiated in the Qt 6.12 runtime. |
| Regression tests | 50 passed. The mocked deployment tests use disposable XDG roots and a localhost test server. |
| Fedora 45, Plasma 6.8.4 | A nested software-rendered desktop passed the 2.0.0-to-2.1.0 user upgrade, disable, rollback, default uninstall, reinstall with preserved preferences, and purge. Earlier runs exercised single- and dual-output overlay geometry and missing providers. The nested test has no live systemd user manager. See [Wayland verification](wayland.md). |
| Ubuntu 26.04, Plasma 6.6 LTS | Test environment preparation in progress when the documentation for the candidate was drafted. See the final run notes in this report. |
| Native artifacts | Matched SHA-256 checksums across two archive builds with the same source and epoch. KPackage installed both archives during the Fedora desktop test. |
| Fedora RPM | Built with Fedora tooling. Package digests, file installation, RPM verification and removal passed in a disposable RPM root. Systemd service reload in a booted RPM environment was not tested. |
| Debian DEB | Built, inspected and extracted with Debian trixie package tools. This version requires Plasma 6.6 or later and will be rejected by Debian 13's older desktop dependency set. |
| Arch package | Built with normal source checksum and dependency checks using the Arch tooling. Pacman installed, inspected and removed the package in a disposable image. |
| openSUSE | RPM recipe prepared and parsed with RPM tools. Build and install in an openSUSE environment were not tested. |
| GitHub Actions | YAML, action pins and embedded shell syntax validated locally. The workflows have not run on GitHub. |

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
