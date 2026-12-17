# Distribution packages

Start with `./scripts/build-native.sh` from the repository root. The combined
source archive is the input to the Fedora, openSUSE and Arch recipes. All distro
packages install the same applet and KWin IDs under `/usr/share`, plus a
project-only user service. They ship no Qt or KDE libraries and do not edit
desktop layouts or enable the user service during package installation.
Activate the applet and KWin script in KDE. Enable
`virtualnotch-bridge.service` in your own user session for bridge features.

| Package | Build | Verification |
| --- | --- | --- |
| Fedora RPM | Put the combined archive in the RPM build's `SOURCES` directory and run `rpmbuild -bb packaging/fedora/virtualnotch.spec` | Fedora 45 build, RPM digests, installation, file verification and removal in a disposable RPM root. The root used host RPM metadata and read-only system executables. No desktop was booted for this specific package test. |
| Debian/Ubuntu DEB | Run `packaging/debian/build.sh dist` with Debian tooling | Built and inspected with `dpkg-deb` in official Debian trixie. Extracted payload inspected. The package requires Plasma 6.6 or later. Debian unstable resolved the updated DEB with Plasma 6.7.4. Ubuntu 26.04 previously passed a native desktop smoke test. Its full DEB installation was blocked while configuring desktop dependencies in the isolated UID namespace. Debian 13, Kubuntu and KDE neon desktop installs were not tested. |
| Arch | Run `packaging/arch/prepare.sh dist/virtualnotch-2.1.0.tar.gz /path/to/build`, then run `makepkg` there as a regular user | Built with installed dependencies in the official Arch base-devel image. Source SHA-256 verified. Pacman install, verification of all 72 files, and removal passed. Arch desktop behavior was not tested. |
| openSUSE RPM | Use the Fedora command with `packaging/opensuse/virtualnotch.spec` in an openSUSE builder | Built in the official Tumbleweed 20261215 container. The RPM payload and Zypper solver passed. The full transaction was blocked by the container’s UID/GID mapping while unpacking a system dependency. |

The generated Arch `PKGBUILD` contains the actual source checksum. An AUR
submission would need a stable, public, versioned source URL. Local build
artifacts are unsigned. Use the distributed SHA-256 checksums to check their
integrity.

See the [QA verification report](../docs/verification/qa-remediation.md) for the updated candidate results.
