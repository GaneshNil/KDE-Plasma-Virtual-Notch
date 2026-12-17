#!/usr/bin/env python3
"""User-local KPackage deployment and recovery for Virtual Notch."""

import argparse
from contextlib import contextmanager
import fcntl
import json
import os
import re
from pathlib import Path
import shutil
import signal
import stat
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request

ROOT = Path(__file__).resolve().parents[1]
APPLET_ID = "io.github.wnibraj.virtualnotch"
KWIN_ID = "virtualnotch"
UNIT = "virtualnotch-bridge.service"
BRIDGE_PORT = 19842
ABSENT = "__virtualnotch_unset__"

PACKAGES = {
    "applet": ("Plasma/Applet", APPLET_ID, "package"),
    "kwin": ("KWin/Script", KWIN_ID, "kwin-script"),
}

FIND_APPLETS = """
var hosts = panels().concat(desktops()), entries = [];
for (var i = 0; i < hosts.length; i++) {
    var widgets = hosts[i].widgets('io.github.wnibraj.virtualnotch');
    for (var j = 0; j < widgets.length; j++) entries.push([hosts[i], widgets[j]]);
}
"""
READ_PREFERENCES = """
var saved = [];
for (var i = 0; i < entries.length; i++) {
    var widget = entries[i][1], values = {};
    widget.currentConfigGroup = ['General'];
    for (var j = 0; j < widget.configKeys.length; j++) {
        var key = widget.configKeys[j];
        if (['hover', 'activeTab', 'toggleCommand', 'bridgeToken'].indexOf(key) === -1)
            values[key] = widget.readConfig(key);
    }
    values.overlayEnabled = String(widget.readConfig("overlayEnabled", true)).toLowerCase() !== "false";
    values.weatherCity = String(widget.readConfig("weatherCity", ""));
    saved.push({containment: entries[i][0].id, instance: widget.id, values: values});
}
print(JSON.stringify(saved));
"""


class DeploymentError(Exception):
    pass


def run(*args, required=True):
    try:
        result = subprocess.run(args, text=True, capture_output=True, timeout=20)
    except (OSError, subprocess.TimeoutExpired) as error:
        if required:
            raise DeploymentError(f"Could not run {args[0]}: {error}") from error
        return None
    if result.returncode and required:
        detail = result.stderr.strip() or result.stdout.strip()
        raise DeploymentError(f"{args[0]} exited with status {result.returncode}" + (f": {detail}" if detail else ""))
    return result


def ok(*args):
    result = run(*args, required=False)
    return result is not None and result.returncode == 0


def xdg_path(name, default):
    path = Path(os.environ.get(name) or Path.home() / default)
    if not path.is_absolute():
        raise DeploymentError(f"{name} must be an absolute path")
    if path.exists() and path.stat().st_uid != os.getuid():
        raise DeploymentError(f"{name} must be owned by the current user")
    return path.resolve()


def owned(path):
    if path.is_symlink() or (path.exists() and path.stat().st_uid != os.getuid()):
        raise DeploymentError(f"Refusing to modify an unowned or linked path: {path}")
    return path


def remove(path):
    owned(path)
    if path.is_dir():
        shutil.rmtree(path)
    else:
        path.unlink(missing_ok=True)


def copy(source, dest):
    if source.is_dir():
        shutil.copytree(source, dest, symlinks=True)
    else:
        shutil.copy2(source, dest, follow_symlinks=False)


def atomic_json(path, value):
    with tempfile.NamedTemporaryFile(mode="w", dir=path.parent, delete=False, encoding="utf-8") as out:
        json.dump(value, out)
        temporary = Path(out.name)
    temporary.replace(path)


def systemd(*args):
    return "systemctl", "--user", *args


def bus(*args):
    return "busctl", "--user", "--auto-start=no", *args


def kwin(path, interface, method, *args, required=True):
    return run(*bus("call", "org.kde.KWin", path, interface, method, *args), required=required)


def scripting(method, *args, required=True):
    return kwin("/Scripting", "org.kde.kwin.Scripting", method, *args, required=required)


def plasma_eval(script):
    result = run(*bus("--json=short", "call", "org.kde.plasmashell", "/PlasmaShell", "org.kde.PlasmaShell", "evaluateScript", "s", script))
    try:
        return json.loads(json.loads(result.stdout)["data"][0])
    except (KeyError, IndexError, TypeError, ValueError) as error:
        raise DeploymentError("Plasma did not return the requested project state") from error


def snapshot_preferences():
    data = plasma_eval(FIND_APPLETS + READ_PREFERENCES)
    if not isinstance(data, list):
        raise DeploymentError("Invalid applet preferences returned by Plasma")
    return data


def restore_preferences(saved, *, create=False):
    if not saved:
        return
    script = f"var saved = {json.dumps(saved)}, create = {str(create).lower()};"
    script += """
for (var i = 0; i < saved.length; i++) {
    var entry = saved[i], host = null, widget = null;
    for (var j = 0; j < entries.length; j++) {
        if (entries[j][1].id === entry.instance) { widget = entries[j][1]; break; }
    }
    if (!widget && create && !locked) {
        for (var j = 0; j < hosts.length; j++) {
            if (hosts[j].id === entry.containment) { host = hosts[j]; break; }
        }
        if (host) {
            var existing = host.widgets('io.github.wnibraj.virtualnotch');
            widget = existing.length > 0 ? existing[0] : host.addWidget('io.github.wnibraj.virtualnotch');
        }
    }
    if (!widget) continue;
    widget.currentConfigGroup = ['General'];
    Object.keys(entry.values).forEach(function(key) { widget.writeConfig(key, entry.values[key]); });
    widget.reloadConfig();
}
print(JSON.stringify(true));
"""
    plasma_eval(FIND_APPLETS + script)


def set_applet_value(key, value):
    if key not in {"weatherCity", "overlayEnabled"}:
        raise DeploymentError("Unsupported applet setting")
    script = f"var key = {json.dumps(key)}, value = {json.dumps(value)};"
    script += """
for (var i = 0; i < entries.length; i++) {
    var widget = entries[i][1];
    widget.currentConfigGroup = ['General'];
    widget.writeConfig(key, value);
    widget.reloadConfig();
}
print(JSON.stringify(entries.length));
"""
    return plasma_eval(FIND_APPLETS + script)


class Deployment:
    def __init__(self):
        self.data = xdg_path("XDG_DATA_HOME", ".local/share")
        self.config = xdg_path("XDG_CONFIG_HOME", ".config")
        self.state = xdg_path("XDG_STATE_HOME", ".local/state")
        self.private = owned(self.state / "virtualnotch")
        self.paths = {
            "applet": self.data / "plasma/plasmoids" / APPLET_ID,
            "kwin": self.data / "kwin/scripts" / KWIN_ID,
            "bridge": self.data / "virtualnotch/control_bridge.py",
            "unit": self.config / "systemd/user" / UNIT,
        }
        for path in self.paths.values():
            for parent in path.parents:
                if parent in (self.data, self.config):
                    break
                owned(parent)
            owned(path)
        self.plasma = ok(*bus("status", "org.kde.plasmashell"))
        self.has_kwin = ok(*bus("status", "org.kde.KWin"))
        self.manager = ok(*systemd("show-environment"))
        self.preferences = self.private / "preferences.json"

    @contextmanager
    def locked(self, *, purge=False):
        self.state.mkdir(mode=0o700, parents=True, exist_ok=True)
        lock_path = self.state / ".virtualnotch-deploy.lock"
        while True:
            fd = os.open(owned(lock_path), os.O_RDWR | os.O_CREAT | os.O_NOFOLLOW | os.O_NONBLOCK, 0o600)
            with os.fdopen(fd, "r+") as lock:
                opened = os.fstat(fd)
                if not stat.S_ISREG(opened.st_mode) or opened.st_uid != os.getuid():
                    raise DeploymentError(f"Invalid project deployment lock: {lock_path}")
                fcntl.flock(lock, fcntl.LOCK_EX)
                try:
                    current = lock_path.lstat()
                except FileNotFoundError:
                    continue
                # A waiter on the inode removed by purge must acquire the new lock.
                if not os.path.samestat(opened, current):
                    continue
                self.private.mkdir(mode=0o700, exist_ok=True)
                pending = self.read_reference("pending")
                if pending:
                    print("Recovering an interrupted Virtual Notch operation.")
                    self.restore(pending)
                    (self.private / "pending").unlink()
                yield
                if purge:
                    lock_path.unlink()
                return

    def read_reference(self, name):
        reference = owned(self.private / name)
        if not reference.is_file():
            return None
        value = json.loads(reference.read_text())
        if not isinstance(value, str) or Path(value).name != value or not value.startswith("backup-"):
            raise DeploymentError("Invalid project recovery reference")
        path = owned(self.private / value)
        if not path.is_dir():
            raise DeploymentError("Recorded project recovery directory is missing")
        return path

    def kwin_value(self):
        result = run("kreadconfig6", "--file", "kwinrc", "--group", "Plugins", "--key",
                     f"{KWIN_ID}Enabled", "--default", ABSENT)
        return result.stdout.strip() or ABSENT

    def set_kwin(self, value):
        base = ("kwriteconfig6", "--file", "kwinrc", "--group", "Plugins", "--key", f"{KWIN_ID}Enabled")
        run(*base, "--delete" if value == ABSENT else value)
        if self.has_kwin:
            scripting("unloadScript", "s", KWIN_ID, required=False)
            kwin("/KWin", "org.kde.KWin", "reconfigure")

    def configure_kwin(self, value):
        self.set_kwin(value)
        if not self.has_kwin or value.lower() != "true":
            return
        result = scripting("isScriptLoaded", "s", KWIN_ID)
        if result.stdout.strip() != "b true":
            scripting("loadScript", "ss", str(self.paths["kwin"] / "contents/code/main.js"), KWIN_ID)
            scripting("start")
            if scripting("isScriptLoaded", "s", KWIN_ID).stdout.strip() != "b true":
                raise DeploymentError("KWin did not load the Virtual Notch helper")

    def snapshot(self, preferences=False):
        backup = Path(tempfile.mkdtemp(prefix="backup-", dir=self.private))
        for name, path in self.paths.items():
            if owned(path).exists():
                copy(path, backup / name)
        info = {
            "kwin": self.kwin_value(),
            "enabled": self.manager and ok(*systemd("is-enabled", "--quiet", UNIT)),
            "active": self.manager and ok(*systemd("is-active", "--quiet", UNIT)),
            "applets": snapshot_preferences() if preferences and self.plasma else [],
        }
        atomic_json(backup / "state.json", info)
        return backup

    def restore(self, backup):
        info = json.loads(owned(backup / "state.json").read_text())
        if self.manager:
            run(*systemd("disable", "--now", UNIT), required=False)
        if self.has_kwin:
            scripting("unloadScript", "s", KWIN_ID, required=False)
        for name, path in self.paths.items():
            remove(path)
            saved = owned(backup / name)
            if saved.exists():
                path.parent.mkdir(parents=True, exist_ok=True)
                copy(saved, path)
        if self.paths["kwin"].exists():
            self.configure_kwin(info["kwin"])
        else:
            self.set_kwin(info["kwin"])
        if self.manager:
            run(*systemd("daemon-reload"))
            if info["enabled"]:
                run(*systemd("enable", UNIT))
            if info["active"]:
                run(*systemd("start", UNIT))
        if self.plasma:
            restore_preferences(info["applets"], create=True)

    @contextmanager
    def transaction(self, *, preferences=False):
        previous = self.read_reference("latest")
        backup = self.snapshot(preferences)
        atomic_json(self.private / "pending", backup.name)
        try:
            yield backup
        except (Exception, KeyboardInterrupt):
            self.restore(backup)
            (self.private / "pending").unlink()
            remove(backup)
            print("ROLLBACK_COMPLETE: previous project deployment restored.", file=sys.stderr)
            raise
        atomic_json(self.private / "latest", backup.name)
        (self.private / "pending").unlink()
        if previous:
            remove(previous)

    def check_package(self, name, source=None):
        folder = source or self.paths[name]
        if not folder.exists():
            if source:
                raise DeploymentError(f"Missing package source: {folder}")
            return
        expected = PACKAGES[name][1]
        manifest = json.loads(owned(folder / "metadata.json").read_text())
        if manifest["KPlugin"]["Id"] != expected:
            raise DeploymentError(f"Unexpected package ownership at {folder}")

    def install_package(self, name):
        kind, plugin, folder = PACKAGES[name]
        option = "-u" if self.paths[name].exists() else "-i"
        run("kpackagetool6", "-t", kind, option, str(ROOT / folder))
        run("kpackagetool6", "-t", kind, "-s", plugin)
        if not self.paths[name].is_dir():
            raise DeploymentError(f"KPackage registered {plugin} outside the expected user directory")
        self.check_package(name)

    def install_bridge(self, *, enabled, active):
        bridge = self.paths["bridge"]
        unit = self.paths["unit"]
        bridge.parent.mkdir(parents=True, exist_ok=True)
        unit.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(ROOT / "backend/control_bridge.py", bridge)
        run(sys.executable, str(bridge), "--health")
        command = str(bridge).replace("\\", "\\\\").replace('"', '\\"').replace("%", "%%").replace("$", "$$")
        template = (ROOT / "backend" / UNIT).read_text()
        lines = [f'ExecStart="{command}" --daemon' if line.startswith("ExecStart=") else line for line in template.splitlines()]
        with tempfile.NamedTemporaryFile(mode="w", dir=unit.parent, delete=False, encoding="utf-8") as out:
            out.write("\n".join(lines) + "\n")
            temp_unit = Path(out.name)
        temp_unit.replace(unit)
        if self.manager:
            run(*systemd("daemon-reload"))
            if enabled:
                run(*systemd("enable", UNIT))
            if active:
                run(*systemd("restart", UNIT))
        else:
            print("The bridge is installed. A user service manager is required to start it.")

    def verify_bridge(self, *, port=BRIDGE_PORT):
        if not ok(*systemd("is-active", "--quiet", UNIT)):
            raise DeploymentError("Virtual Notch bridge unit is inactive")
        version = json.loads((ROOT / "package/metadata.json").read_text())["KPlugin"]["Version"]
        opener = urllib.request.build_opener(urllib.request.ProxyHandler({}))
        for _ in range(15):
            try:
                with opener.open(f"http://127.0.0.1:{port}/api/health", timeout=1) as response:
                    result = json.load(response)
                if result.get("status") == "healthy" and result.get("version") == version:
                    return
            except (OSError, ValueError, urllib.error.URLError):
                pass
            time.sleep(0.25)
        raise DeploymentError(f"Bridge health did not confirm version {version}")

    def install(self, args):
        for name in PACKAGES:
            self.check_package(name)
            self.check_package(name, ROOT / PACKAGES[name][2])
        if args.update and not self.paths["applet"].exists():
            raise DeploymentError("No user-level installation was found to update")
        for tool in ("kpackagetool6", "kreadconfig6", "kwriteconfig6"):
            if not shutil.which(tool):
                raise DeploymentError(f"{tool} is required")
        if os.environ.get("XDG_SESSION_TYPE") not in ("wayland", None, ""):
            raise DeploymentError("The native overlay requires a Plasma Wayland session")
        installed = run(str(ROOT / "scripts/check-environment.sh"), "--plasma-version").stdout.strip()
        version = re.search(r"(?<![0-9])([0-9]+)\.([0-9]+)", installed)
        if version and not (int(version[1]) == 6 and int(version[2]) >= 6):
            raise DeploymentError(f"Plasma {installed} is outside the candidate’s minimum Plasma 6.6 requirement")
        if args.dry_run:
            print("Dry run: applet, KWin helper and bridge sources validated for user deployment.")
            print(f"Proposed user data directory: {self.data}")
            print(f"Plasma session: {'available' if self.plasma else 'unavailable'}")
            print(f"User service manager: {'available' if self.manager else 'unavailable'}")
            return
        with self.locked(), self.transaction(preferences=args.city is not None or args.restore_preferences) as backup:
            info = json.loads((backup / "state.json").read_text())
            fresh_bridge = not (backup / "unit").exists()
            self.fail_test(args, "applet")
            self.install_package("applet")
            self.fail_test(args, "kwin")
            self.install_package("kwin")
            self.configure_kwin("true" if info["kwin"] == ABSENT else info["kwin"])
            self.fail_test(args, "service")
            self.install_bridge(enabled=fresh_bridge or info["enabled"], active=fresh_bridge or info["active"])
            if self.plasma and args.restore_preferences and owned(self.preferences).is_file():
                restore_preferences(json.loads(self.preferences.read_text()), create=True)
            if args.city is not None and (not self.plasma or not set_applet_value("weatherCity", args.city)):
                print("Add Virtual Notch in KDE, then choose the weather city in the applet settings.")
            self.fail_test(args, "verify")
            if self.manager and (fresh_bridge or info["active"]):
                # The override connects the deployment test to its mock health server.
                test_port = os.environ.get("VIRTUALNOTCH_TEST_BRIDGE_PORT", BRIDGE_PORT)
                self.verify_bridge(port=int(test_port))
        print("Virtual Notch packages verified. Add or configure Virtual Notch from KDE’s widget picker.")

    @staticmethod
    def fail_test(args, stage):
        if args.inject_failure == stage:
            raise DeploymentError(f"Injected failure at stage: {stage}")

    def uninstall(self, args):
        for name in PACKAGES:
            self.check_package(name)
        with self.locked(purge=args.purge):
            self.uninstall_transaction(disable=args.disable)
            if args.purge:
                for path in (self.private, self.config / "virtualnotch", self.data / "virtualnotch"):
                    remove(path)
                if os.environ.get("XDG_RUNTIME_DIR"):
                    remove(xdg_path("XDG_RUNTIME_DIR", "") / "virtualnotch")
        if args.disable and not self.plasma:
            print("Plasma was unavailable. Use the applet settings to disable the overlay in your next Plasma session.")
        if args.disable and not self.manager:
            print("The user service manager was unavailable. Stop the bridge service when it is available.")
        if args.disable:
            print("Virtual Notch disable operation finished.")
        else:
            print("Virtual Notch packages removed.")

    def uninstall_transaction(self, *, disable):
        with self.transaction(preferences=True) as backup:
            if self.plasma:
                if disable:
                    set_applet_value("overlayEnabled", False)
                else:
                    # Remove only applets with this plugin ID, after their preferences have been saved.
                    remaining = plasma_eval(FIND_APPLETS + """
if (!locked) for (var i = 0; i < entries.length; i++) entries[i][1].remove();
print(JSON.stringify(locked ? entries.length : 0));
""")
                    if remaining:
                        raise DeploymentError("KDE widgets are locked. Unlock them before removing the applet instances.")
            if self.manager and self.paths["unit"].is_file():
                run(*systemd("disable", "--now", UNIT))
            self.set_kwin("false" if disable else ABSENT)
            if not disable:
                for name, (kind, plugin, _) in PACKAGES.items():
                    if self.paths[name].is_dir():
                        run("kpackagetool6", "-t", kind, "-r", plugin)
                        if self.paths[name].exists():
                            raise DeploymentError(f"KPackage did not remove {plugin}")
                remove(self.paths["unit"])
                remove(self.paths["bridge"])
                if self.manager:
                    run(*systemd("daemon-reload"))
                saved = json.loads((backup / "state.json").read_text())["applets"]
                if saved:
                    atomic_json(self.preferences, saved)
                if self.manager and os.environ.get("XDG_RUNTIME_DIR"):
                    runtime = xdg_path("XDG_RUNTIME_DIR", "") / "virtualnotch"
                    remove(runtime)

    def rollback(self):
        with self.locked():
            previous = self.read_reference("latest")
            if not previous:
                raise DeploymentError("No project rollback snapshot is available")
            with self.transaction(preferences=True):
                self.restore(previous)
        print("Previous Virtual Notch deployment restored.")


def main():
    mode = sys.argv[1]
    parser = argparse.ArgumentParser(prog=f"./{mode}.sh")
    if mode == "install":
        actions = parser.add_mutually_exclusive_group()
        actions.add_argument("--dry-run", action="store_true")
        actions.add_argument("--update", action="store_true")
        actions.add_argument("--rollback", action="store_true")
        parser.add_argument("--check", action="store_true", help="report desktop capabilities without deploying")
        parser.add_argument("--city", help="set the city in existing applet instances")
        parser.add_argument("--restore-preferences", action="store_true")
        parser.add_argument("--inject-failure", choices=("applet", "kwin", "service", "verify"), help=argparse.SUPPRESS)
    else:
        actions = parser.add_mutually_exclusive_group()
        actions.add_argument("--purge", action="store_true", help="remove retained preferences and recovery data")
        actions.add_argument("--disable", action="store_true", help="deactivate the applet without changing its package")
    args = parser.parse_args(sys.argv[2:])
    if os.geteuid() == 0:
        raise DeploymentError("Run this installer as the desktop user")
    os.umask(0o077)
    deployment = Deployment()
    if mode == "install" and args.check:
        result = run(str(ROOT / "scripts/check-environment.sh"))
        print(result.stdout, end="")
    elif mode == "uninstall":
        deployment.uninstall(args)
    elif args.rollback:
        deployment.rollback()
    else:
        deployment.install(args)


if __name__ == "__main__":
    def interrupted(_signal, _frame):
        raise KeyboardInterrupt

    signal.signal(signal.SIGTERM, interrupted)
    try:
        main()
    except (DeploymentError, OSError, ValueError, KeyError, KeyboardInterrupt) as error:
        print(f"Virtual Notch: {error or 'operation interrupted'}", file=sys.stderr)
        raise SystemExit(1)
