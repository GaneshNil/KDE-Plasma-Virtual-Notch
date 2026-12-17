#!/usr/bin/env python3
"""Validate source files, KDE metadata and optional native artifacts."""

import argparse
import ast
import hashlib
import io
import json
from pathlib import Path, PurePosixPath
import shutil
import subprocess
import tarfile
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parents[1]
APPLET = "io.github.wnibraj.virtualnotch"
KWIN = "virtualnotch"
AUDIO_TOOLING = {
    "AudioImports.qml": {"Volume.SinkModel", "Volume.SourceModel", "Volume.SourceOutputModel"},
    "AudioModule.qml": {"Vol.SinkModel", "Vol.SourceModel"},
    "MicrophoneModule.qml": {"Vol.SourceModel", "Vol.SourceOutputModel"},
}


def require(condition, message):
    if not condition:
        raise SystemExit(message)


def run(*args):
    subprocess.run(args, cwd=ROOT, check=True)


def source_files():
    result = subprocess.check_output(["git", "ls-files", "-z"], cwd=ROOT).decode()
    return [ROOT / path for path in result.split("\0") if path]


def validate_source(paths):
    for path in paths:
        relative = path.relative_to(ROOT)
        require(relative.parts[0] not in {"backups", ".env", ".git"}, f"Private path tracked: {relative}")
        if path.suffix == ".sh" or path.name == "PKGBUILD.in":
            run("bash", "-n", str(path))
        elif path.suffix == ".js":
            run("node", "--check", str(path))
        elif path.suffix == ".py":
            ast.parse(path.read_bytes(), filename=str(relative))
        elif path.suffix == ".json":
            json.loads(path.read_bytes())
        elif path.suffix in {".xml", ".svg"}:
            ET.parse(path)

    applet = json.loads((ROOT / "package/metadata.json").read_text())
    kwin = json.loads((ROOT / "kwin-script/metadata.json").read_text())
    require((applet["KPackageStructure"], applet["KPlugin"]["Id"]) == ("Plasma/Applet", APPLET), "Applet identity mismatch")
    require((kwin["KPackageStructure"], kwin["KPlugin"]["Id"]) == ("KWin/Script", KWIN), "KWin identity mismatch")
    require(kwin["X-Plasma-API"] == "javascript", "KWin script API is missing")
    version = applet["KPlugin"]["Version"]
    require(kwin["KPlugin"]["Version"] == version, "KPackage versions differ")
    require(not (ROOT / "package/backend/control_bridge.py").exists(), "Duplicate bridge source")
    require((ROOT / "package/contents/ui/main.qml").is_file(), "Applet entry point is missing")
    require((ROOT / "kwin-script/contents/code/main.js").is_file(), "KWin entry point is missing")
    return version


def lint_qml(paths, executable):
    qml = [str(path) for path in paths if path.suffix == ".qml"]
    result = subprocess.run([executable, "--ignore-settings", "--json", "-", *qml], text=True, capture_output=True)
    if result.stderr:
        print(result.stderr, end="")
    report = json.loads(result.stdout)
    failures = 0
    for file in report["files"]:
        name = Path(file["filename"]).name
        for diagnostic in file["warnings"]:
            kind = diagnostic.get("id", "")
            message = diagnostic["message"]
            allowed = kind == "import" and any(
                message.startswith(symbol + " was not found") for symbol in AUDIO_TOOLING.get(name, ())
            )
            if allowed:
                print(f"{name}: QML tooling cannot resolve a registered plasma-pa audio model: {message}")
                continue
            print(f"{name}:{diagnostic.get('line', 0)} {diagnostic['type']} {kind}: {message}")
            if diagnostic["type"] == "error" or kind in {"import", "syntax"}:
                failures += 1
    require(result.returncode == 0 and failures == 0, "QML syntax or import checks failed")


def allowed_archive_path(name):
    path = PurePosixPath(name)
    return bool(path.parts) and not path.is_absolute() and not {"..", ".git", "backups"}.intersection(path.parts)


def verify_archives(directory, version):
    expected = {
        f"virtualnotch-{version}.plasmoid",
        f"virtualnotch-kwin-{version}.kwinscript",
        f"virtualnotch-{version}.tar.gz",
    }
    found = set()
    for row in (directory / "SHA256SUMS").read_text().splitlines():
        checksum, name = row.split("  ", 1)
        require(name in expected, f"Unexpected or duplicate native asset: {name}")
        expected.remove(name)
        found.add(name)
        require(hashlib.sha256((directory / name).read_bytes()).hexdigest() == checksum, f"Checksum mismatch: {name}")
    require(not expected, f"Native artifacts missing: {expected}")
    for filename in found:
        if filename.endswith(".tar.gz"):
            prefix = f"virtualnotch-{version}"
            with tarfile.open(directory / filename) as archive:
                members = archive.getmembers()
                names = {item.name for item in members}
                require(len(names) == len(members), "Duplicate bundle entries")
                require(all(item.isfile() and allowed_archive_path(item.name) and item.name.startswith(prefix + "/")
                            for item in members), "Unexpected bundle entry")
                for file in ("LICENSE", "install.sh", "uninstall.sh", "backend/control_bridge.py",
                             "package/metadata.json", "kwin-script/metadata.json", "scripts/deploy.py"):
                    require(f"{prefix}/{file}" in names, f"Bundle is missing {file}")
        else:
            with zipfile.ZipFile(directory / filename) as archive:
                names = archive.namelist()
                require(len(set(names)) == len(names) and all(map(allowed_archive_path, names)), "Unexpected KPackage entries")
                require(archive.testzip() is None and "LICENSE" in names, f"Invalid KPackage: {filename}")
                manifest = json.loads(archive.read("metadata.json"))
                entry, expected_id = ("contents/ui/main.qml", APPLET) if filename.endswith(".plasmoid") else ("contents/code/main.js", KWIN)
                require(entry in names and manifest["KPlugin"]["Id"] == expected_id, f"Invalid KPackage entry: {filename}")


def verify_deb_directories(members):
    directories = [member for member in members if member.isdir()]
    roots = [member for member in directories if PurePosixPath(member.name) == PurePosixPath(".")]
    require(len(roots) == 1 and roots[0].mode == 0o755, "DEB data root must have mode 0755")
    for member in directories:
        require(member.mode & 0o001, f"DEB directory is not world-traversable: {member.name}")


def verify_deb(filename):
    payload = subprocess.check_output(["dpkg-deb", "--fsys-tarfile", filename])
    with tarfile.open(fileobj=io.BytesIO(payload), mode="r:") as archive:
        verify_deb_directories(archive)
    print(f"DEB directory permissions verified: {filename}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--qmllint", nargs="?", const="qmllint")
    parser.add_argument("--archives", type=Path)
    parser.add_argument("--deb", type=Path, help="verify directory modes in a built DEB")
    args = parser.parse_args()
    paths = source_files()
    version = validate_source(paths)
    if args.qmllint:
        executable = shutil.which(args.qmllint)
        require(executable, f"Missing QML linter: {args.qmllint}")
        lint_qml(paths, executable)
    if args.archives:
        verify_archives(args.archives, version)
    if args.deb:
        verify_deb(args.deb)
    print("Validation passed.")


if __name__ == "__main__":
    main()
