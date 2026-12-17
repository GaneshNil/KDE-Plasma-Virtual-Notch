#!/usr/bin/env bash

vn_system_id() {
    local file="$1" key value
    VN_OS_ID=unknown
    VN_OS_LIKE=
    VN_OS_VERSION=unknown
    [[ -r "$file" ]] || return 0
    while IFS='=' read -r key value; do
        value=${value#\"}
        value=${value%\"}
        value=${value#\'}
        value=${value%\'}
        case "$key" in
            ID) VN_OS_ID=$value ;;
            ID_LIKE) VN_OS_LIKE=$value ;;
            VERSION_ID) VN_OS_VERSION=$value ;;
        esac
    done < "$file"
}

vn_package_family() {
    case " $VN_OS_ID $VN_OS_LIKE " in
        *' opensuse'*|*' suse '*) printf 'zypper\n' ;;
        *' arch '*|*' endeavouros '*|*' manjaro '*) printf 'pacman\n' ;;
        *' debian '*|*' ubuntu '*|*' neon '*) printf 'apt\n' ;;
        *' fedora '*|*' rhel '*) printf 'dnf\n' ;;
        *) printf 'unknown\n' ;;
    esac
}

vn_installed_version() {
    case "$(vn_package_family)" in
        dnf)
            command -v rpm >/dev/null && rpm -q --qf '%{VERSION}\n' "$1" 2>/dev/null
            ;;
        zypper)
            command -v rpm >/dev/null || return 1
            local candidate version
            for candidate in "${@:4}"; do
                if version=$(rpm -q --qf '%{VERSION}\n' "$candidate" 2>/dev/null); then
                    printf '%s\n' "$version"
                    return 0
                fi
            done
            return 1
            ;;
        apt)
            command -v dpkg-query >/dev/null && dpkg-query -W -f='${Version}\n' "$2" 2>/dev/null
            ;;
        pacman)
            command -v pacman >/dev/null && pacman -Q "$3" 2>/dev/null | cut -d ' ' -f 2
            ;;
        *) return 1 ;;
    esac
}

vn_qml_module() {
    local module=${1//./\/} root
    for root in "${VN_QML_ROOTS[@]}"; do
        [[ -n "$root" && -r "$root/$module/qmldir" ]] && return 0
    done
    return 1
}

vn_collect_environment() {
    local qml_root
    vn_system_id /etc/os-release
    VN_SESSION=${XDG_SESSION_TYPE:-unknown}
    VN_PLASMA_VERSION=$(vn_installed_version plasma-workspace plasma-workspace plasma-workspace plasma6-workspace) || VN_PLASMA_VERSION=unknown
    VN_KWIN_VERSION=$(vn_installed_version kwin kwin-common kwin kwin6 plasma6-kwin) || VN_KWIN_VERSION=unknown
    VN_QT_VERSION=unknown
    qml_root=
    if command -v qtpaths6 >/dev/null; then
        VN_QT_VERSION=$(qtpaths6 --qt-version 2>/dev/null) || VN_QT_VERSION=unknown
        qml_root=$(qtpaths6 --query QT_INSTALL_QML 2>/dev/null) || qml_root=
    fi
    IFS=: read -r -a VN_QML_ROOTS <<< "${QML_IMPORT_PATH:-}:${QML2_IMPORT_PATH:-}:$qml_root"
}

vn_environment_report() {
    local tool module service session_names='' system_names='' kwin_status='unavailable'
    printf 'Distribution: %s %s (%s)\n' "$VN_OS_ID" "$VN_OS_VERSION" "$(vn_package_family)"
    printf 'Session: %s | Plasma: %s | KWin: %s | Qt: %s\n' "$VN_SESSION" "$VN_PLASMA_VERSION" "$VN_KWIN_VERSION" "$VN_QT_VERSION"
    for tool in kpackagetool6 kreadconfig6 kwriteconfig6 busctl python3 systemctl; do
        if command -v "$tool" >/dev/null; then
            printf 'Tool %s: available\n' "$tool"
        else
            printf 'Tool %s: unavailable\n' "$tool"
        fi
    done
    for module in QtQuick QtQuick.Controls QtQuick.Shapes QtQuick.Effects org.kde.plasma.plasmoid org.kde.kirigami org.kde.kcmutils \
        org.kde.layershell org.kde.ksysguard.sensors org.kde.plasma.plasma5support org.kde.plasma.private.volume \
        org.kde.plasma.private.mpris org.kde.notificationmanager org.kde.plasma.networkmanagement org.kde.bluezqt \
        org.kde.plasma.private.battery org.kde.plasma.private.batterymonitor org.kde.plasma.private.brightnesscontrolplugin; do
        if vn_qml_module "$module"; then
            printf 'QML %s: module metadata found\n' "$module"
        else
            printf 'QML %s: module metadata unavailable\n' "$module"
        fi
    done
    if command -v busctl >/dev/null; then
        session_names=$(busctl --user --no-pager --no-legend --acquired list 2>/dev/null | cut -d ' ' -f 1) || session_names=
        system_names=$(busctl --system --no-pager --no-legend --acquired list 2>/dev/null | cut -d ' ' -f 1) || system_names=
        if grep -Fxq org.kde.KWin <<< "$session_names" &&
            busctl --user --auto-start=no introspect org.kde.KWin /Scripting org.kde.kwin.Scripting >/dev/null 2>&1; then
            kwin_status=available
        fi
    fi
    printf 'KWin scripting: %s\n' "$kwin_status"
    for service in org.kde.plasmashell org.kde.klipper org.kde.ksystemstats1 org.freedesktop.Notifications \
        org.freedesktop.UPower org.freedesktop.NetworkManager org.bluez net.hadess.PowerProfiles; do
        if grep -Fxq "$service" <<< "$session_names"$'\n'"$system_names"; then
            printf 'D-Bus %s: running\n' "$service"
        else
            printf 'D-Bus %s: no current owner\n' "$service"
        fi
    done
}
