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
Requires:       plasma6-kwin
Requires:       plasma6-layer-shell-qt
Requires:       qt6-declarative-imports
Requires:       kf6-kirigami-imports
Recommends:     python3-dbus-python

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
