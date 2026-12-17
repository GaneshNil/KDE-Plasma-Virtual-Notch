from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "backend"))
from control_bridge import _desktop_subprocess_env, default_wallpaper_dir


def test_os_release_detection_treats_file_as_data(tmp_path):
    release = tmp_path / "os-release"
    release.write_text('ID=neon\nID_LIKE="ubuntu debian"\nVERSION_ID="26.04"\n' +
                       f'UNUSED=$(touch "{tmp_path}/ran")\n')
    result = subprocess.check_output(
        ["bash", "-c", 'set -euo pipefail; source "$1"; vn_system_id "$2"; '
         'printf "%s %s " "$VN_OS_ID" "$VN_OS_VERSION"; vn_package_family',
         "test", str(ROOT / "scripts/lib/environment.sh"), str(release)],
        text=True,
    )
    assert result.strip() == "neon 26.04 apt"
    assert not (tmp_path / "ran").exists()


def test_wallpaper_directory_uses_xdg_pictures_and_explicit_override(monkeypatch, tmp_path):
    monkeypatch.setenv("HOME", str(tmp_path))
    monkeypatch.setenv("XDG_CONFIG_HOME", str(tmp_path))
    monkeypatch.delenv("VIRTUALNOTCH_WALLPAPER_DIR", raising=False)
    (tmp_path / "user-dirs.dirs").write_text('XDG_PICTURES_DIR="$HOME/Personal Photos"\n')
    assert default_wallpaper_dir() == str(tmp_path / "Personal Photos" / "Wallpapers")

    monkeypatch.setenv("VIRTUALNOTCH_WALLPAPER_DIR", "~/Artwork")
    assert default_wallpaper_dir() == str(tmp_path / "Artwork")


def test_session_environment_uses_only_the_current_display(monkeypatch):
    monkeypatch.setenv("XDG_SESSION_TYPE", "wayland")
    monkeypatch.setenv("WAYLAND_DISPLAY", "wayland-current")
    monkeypatch.delenv("QT_QPA_PLATFORM", raising=False)
    assert _desktop_subprocess_env()["QT_QPA_PLATFORM"] == "wayland"

    monkeypatch.setenv("XDG_SESSION_TYPE", "x11")
    monkeypatch.setenv("DISPLAY", ":5")
    values = _desktop_subprocess_env()
    assert values["DISPLAY"] == ":5"
    assert "QT_QPA_PLATFORM" not in values


def test_sensor_selection_requires_unambiguous_device():
    helper = ROOT / "package/contents/ui/modules/SensorIds.js"
    program = """
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const scope = {};
vm.runInNewContext(fs.readFileSync(process.argv[1], "utf8"), scope);
const ids = ["gpu/gpu4/temperature", "gpu/gpu4/usage", "power/battery_1/chargePercentage"];
assert.equal(scope.gpuBases(ids).join(), "gpu/gpu4");
assert.equal(scope.gpuBases(ids.concat("gpu/gpu9/usage")).length, 2);
assert.equal(scope.unique(ids, /^power\\/[^/]+\\/chargePercentage$/), "power/battery_1/chargePercentage");
assert.equal(scope.unique(ids.concat("power/battery_2/chargePercentage"), /^power\\/[^/]+\\/chargePercentage$/), "");
assert.equal(scope.known(["cpu/all/usage"], ["cpu/all/averageTemperature"]), "");
"""
    subprocess.run(["node", "-e", program, str(helper)], check=True)


def test_runtime_directory_rejects_symlink_without_changing_target(tmp_path):
    import pytest
    from control_bridge import resolve_runtime_dir

    target = tmp_path / "target"
    target.mkdir(mode=0o755)
    runtime = tmp_path / "runtime"
    runtime.symlink_to(target, target_is_directory=True)
    with pytest.raises(OSError):
        resolve_runtime_dir(str(runtime))
    assert target.stat().st_mode & 0o777 == 0o755


def test_wallpaper_hook_requires_explicit_configuration(monkeypatch, tmp_path):
    from control_bridge import BridgeConfig

    monkeypatch.setenv("HOME", str(tmp_path))
    monkeypatch.delenv("VIRTUALNOTCH_WALLPAPER_SCRIPT", raising=False)
    assert BridgeConfig().set_wallpaper_script is None
    monkeypatch.setenv("VIRTUALNOTCH_WALLPAPER_SCRIPT", "~/wallpaper-hook")
    assert BridgeConfig().set_wallpaper_script == str(tmp_path / "wallpaper-hook")


def test_opensuse_uses_plasma6_workspace_and_queries_kwin_alias():
    result = subprocess.check_output(
        ["bash", "-c", """
            source "$1"
            VN_OS_ID=opensuse-tumbleweed
            VN_OS_LIKE=suse
            rpm() {
                case "${@: -1}" in
                    plasma6-workspace) printf '6.8.4\n' ;;
                    plasma6-kwin) printf '6.8.3\n' ;;
                    *) echo 'package not installed'; return 1 ;;
                esac
            }
            vn_installed_version plasma-workspace plasma-workspace plasma-workspace plasma6-workspace
            vn_installed_version kwin kwin-common kwin kwin6 plasma6-kwin
         """, "test", str(ROOT / "scripts/lib/environment.sh")],
        text=True,
    )
    assert result.splitlines() == ["6.8.4", "6.8.3"]


def test_wallpaper_hook_reports_missing_bash(monkeypatch, tmp_path):
    from control_bridge import BridgeConfig, set_wallpaper_image

    picture = tmp_path / "wallpaper.png"
    picture.touch()
    hook = tmp_path / "hook.sh"
    hook.touch()
    config = BridgeConfig(wallpaper_dir=str(tmp_path), set_wallpaper_script=str(hook))
    monkeypatch.setattr("control_bridge.shutil.which", lambda command, **kwargs: None)
    body, status = set_wallpaper_image(str(picture), config)
    assert (body["error"], status) == ("wallpaper_hook_bash_unavailable", 503)
