#!/usr/bin/env bash
# Stage the system package payload in a builder-owned destination.
set -euo pipefail
umask 022
root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
stage="${1:?Pass a package staging directory}"
helper_dir="${2:-/usr/libexec/virtualnotch}"
user_unit_dir="${3:-/usr/lib/systemd/user}"
[[ -d "$stage" && "$stage" = /* && "$(realpath -- "$stage")" != / ]] ||
    { printf 'Pass an existing staging directory other than /.\n' >&2; exit 1; }
case "$helper_dir:$user_unit_dir" in
    /usr/*:/usr/*) ;;
    *) printf 'Expected system package paths under /usr.\n' >&2; exit 1 ;;
esac
applet="$stage/usr/share/plasma/plasmoids/io.github.wnibraj.virtualnotch"
kwin="$stage/usr/share/kwin/scripts/virtualnotch"
install -dm755 "$applet" "$kwin" "$stage$user_unit_dir"
# Install sources with standard permissions independent of the checkout umask.
find "$root/package" -type f -not -path '*/__pycache__/*' -print0 |
    while IFS= read -r -d '' file; do
        install -Dm644 "$file" "$applet/${file#"$root/package/"}"
    done
find "$root/kwin-script" -type f -print0 |
    while IFS= read -r -d '' file; do
        install -Dm644 "$file" "$kwin/${file#"$root/kwin-script/"}"
    done
install -Dm755 "$root/backend/control_bridge.py" "$stage$helper_dir/control_bridge.py"
sed "s|^ExecStart=.*|ExecStart=$helper_dir/control_bridge.py --daemon|" \
    "$root/backend/virtualnotch-bridge.service" > "$stage$user_unit_dir/virtualnotch-bridge.service"
chmod 644 "$stage$user_unit_dir/virtualnotch-bridge.service"
