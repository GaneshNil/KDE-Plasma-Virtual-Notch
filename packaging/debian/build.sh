#!/usr/bin/env bash
set -euo pipefail
umask 022
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd -- "$here/../.." && pwd)"
output="${1:-$root/dist}"
mkdir -p -- "$output"
stage="$(mktemp -d)"
trap 'rm -rf -- "$stage"' EXIT
chmod 0755 "$stage"
version="$(sed -nE 's/^[[:space:]]*"Version":[[:space:]]*"([0-9]+\.[0-9]+\.[0-9]+)".*$/\1/p' "$root/package/metadata.json")"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] || { echo "Invalid package version" >&2; exit 1; }
"$root/scripts/install-system-files.sh" "$stage" /usr/lib/virtualnotch /usr/lib/systemd/user
install -dm755 "$stage/DEBIAN"
sed "s/@VERSION@/$version/g" "$here/control.in" > "$stage/DEBIAN/control"
printf 'Installed-Size: %s\n' "$(du -sk "$stage/usr" | cut -f 1)" >> "$stage/DEBIAN/control"
install -Dm644 "$here/copyright" "$stage/usr/share/doc/virtualnotch/copyright"
gzip -n -c "$root/README.md" > "$stage/usr/share/doc/virtualnotch/README.md.gz"
dpkg-deb --root-owner-group --build "$stage" "$output/virtualnotch_${version}-1_all.deb"
