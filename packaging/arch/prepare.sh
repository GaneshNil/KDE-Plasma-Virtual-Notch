#!/usr/bin/env bash
set -euo pipefail
here="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
archive="${1:?Pass the verified combined source archive}"
destination="${2:?Pass an Arch build directory}"
name="$(basename -- "$archive")"
[[ "$name" =~ ^virtualnotch-([0-9]+\.[0-9]+\.[0-9]+)\.tar\.gz$ ]] || { echo "Unexpected archive name" >&2; exit 1; }
version="${BASH_REMATCH[1]}"
digest="$(sha256sum -- "$archive" | cut -d ' ' -f 1)"
mkdir -p -- "$destination"
cp -- "$archive" "$destination/$name"
sed -e "s/@VERSION@/$version/g" -e "s/@SHA256@/$digest/g" "$here/PKGBUILD.in" > "$destination/PKGBUILD"
