Name:           virtualnotch
Version:        2.1.0
Release:        1
Summary:        Dynamic Island overlay for KDE Plasma Wayland
License:        GPL-2.0-or-later
URL:            https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch
Source0:        virtualnotch-%{version}.tar.gz
BuildArch:      noarch
BuildRequires:  systemd-rpm-macros
Requires:       python3 >= 3.10
Requires:       plasma6-workspace >= 6.6
Requires:       kwin6
Requires:       layer-shell-qt6-imports
Requires:       qt6-declarative-imports
Requires:       kf6-kirigami-imports
Requires:       plasma5support6
Recommends:     powerdevil6
Recommends:     kf6-kcmutils-imports
Recommends:     kf6-bluez-qt-imports
Recommends:     plasma6-pa
Recommends:     plasma6-nm
Recommends:     libksysguard6-imports
Recommends:     ksystemstats6
Recommends:     python313-dbus-python

%description
A click-through Dynamic Island overlay and optional control bridge
for KDE Plasma Wayland.

%prep
%autosetup -n virtualnotch-%{version}

%build

%install
./scripts/install-system-files.sh "%{buildroot}" "%{_libexecdir}/virtualnotch" "%{_userunitdir}"

%files
%license LICENSE
%doc README.md
%{_datadir}/plasma/plasmoids/io.github.wnibraj.virtualnotch/
%{_datadir}/kwin/scripts/virtualnotch/
%{_libexecdir}/virtualnotch/
%{_userunitdir}/virtualnotch-bridge.service

%changelog
* Thu Dec 17 2026 Virtual Notch maintainers <247233988+GaneshNil@users.noreply.github.com> - 2.1.0-1
- Package the Plasma 6 widget, KWin hover helper and optional user bridge.
- Declare the Tumbleweed QML runtime and optional feature providers.
