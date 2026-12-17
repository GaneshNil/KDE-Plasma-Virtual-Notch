Name:           virtualnotch
Version:        2.1.0
Release:        1%{?dist}
Summary:        Dynamic Island overlay for KDE Plasma Wayland
License:        GPL-2.0-or-later
URL:            https://github.com/GaneshNil/KDE-Plasma-Virtual-Notch
Source0:        virtualnotch-%{version}.tar.gz
BuildArch:      noarch
BuildRequires:  systemd-rpm-macros
Requires:       python3 >= 3.10
Requires:       plasma-workspace >= 6.6
Requires:       kwin
Requires:       libplasma
Requires:       layer-shell-qt
Requires:       qt6-qtdeclarative
Requires:       kf6-kirigami
Requires:       plasma5support
Recommends:     powerdevil
Recommends:     kf6-kcmutils
Recommends:     kf6-bluez-qt
Recommends:     plasma-pa
Recommends:     plasma-nm
Recommends:     libksysguard
Recommends:     ksystemstats
Recommends:     python3-dbus

%description
A click-through Dynamic Island overlay with optional media, notifications,
telemetry and desktop controls for KDE Plasma Wayland. The user controls
applet activation, the KWin helper and the optional local bridge.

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
* Wed Dec 16 2026 Virtual Notch maintainers <247233988+GaneshNil@users.noreply.github.com> - 2.1.0-1
- Package the native Plasma widget, KWin helper and optional user service.
