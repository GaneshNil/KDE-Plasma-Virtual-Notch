#!/usr/bin/env python3
"""Build deterministic KDE packages and a user-install bundle."""

import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import io
import json
import os
from pathlib import Path
import subprocess
import tarfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]


def timestamp():
    configured = os.environ.get("SOURCE_DATE_EPOCH")
    if configured:
        return int(configured)
    result = subprocess.run(
        ["git", "-C", ROOT, "log", "-1", "--format=%ct"],
        capture_output=True, text=True,
    )
    return int(result.stdout) if result.returncode == 0 else 315532800


def contents(directory):
    for path in sorted(directory.rglob("*")):
        if "__pycache__" not in path.parts and path.is_file() and not path.is_symlink():
            yield path


def zip_package(destination, directory, epoch):
    date = datetime.fromtimestamp(max(epoch, 315532800), timezone.utc)
    with zipfile.ZipFile(destination, "w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as archive:
        for path, name in [*((p, p.relative_to(directory).as_posix()) for p in contents(directory)), (ROOT / "LICENSE", "LICENSE")]:
            item = zipfile.ZipInfo(name, date.timetuple()[:6])
            item.create_system = 3
            item.external_attr = ((0o100755 if path.stat().st_mode & 0o111 else 0o100644) << 16)
            archive.writestr(item, path.read_bytes(), compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)


def combined_package(destination, version, epoch):
    paths = [ROOT / name for name in ("README.md", "LICENSE", "install.sh", "uninstall.sh")]
    for folder in ("package", "kwin-script", "backend", "scripts"):
        paths.extend(contents(ROOT / folder))
    with destination.open("wb") as target, gzip.GzipFile(filename="", fileobj=target, mode="wb", mtime=epoch) as compressed:
        with tarfile.open(fileobj=compressed, mode="w|") as archive:
            for path in sorted(paths):
                data = path.read_bytes()
                item = tarfile.TarInfo(f"virtualnotch-{version}/{path.relative_to(ROOT)}")
                item.size = len(data)
                item.mode = 0o755 if path.stat().st_mode & 0o111 else 0o644
                item.mtime = epoch
                archive.addfile(item, io.BytesIO(data))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path, default=ROOT / "dist")
    args = parser.parse_args()
    target = args.output.resolve()
    target.mkdir(parents=True, exist_ok=True)
    epoch = timestamp()
    applet = json.loads((ROOT / "package/metadata.json").read_text())["KPlugin"]
    kwin = json.loads((ROOT / "kwin-script/metadata.json").read_text())["KPlugin"]
    version = applet["Version"]
    if kwin["Version"] != version:
        raise SystemExit("Applet and KWin script versions differ")
    paths = [
        target / f"virtualnotch-{version}.plasmoid",
        target / f"virtualnotch-kwin-{version}.kwinscript",
        target / f"virtualnotch-{version}.tar.gz",
    ]
    zip_package(paths[0], ROOT / "package", epoch)
    zip_package(paths[1], ROOT / "kwin-script", epoch)
    combined_package(paths[2], version, epoch)
    (target / "SHA256SUMS").write_text("".join(
        f"{hashlib.sha256(path.read_bytes()).hexdigest()}  {path.name}\n"
        for path in sorted(paths)
    ))
    for path in paths:
        print(path)


if __name__ == "__main__":
    main()
