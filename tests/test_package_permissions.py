"""Regression checks for directory modes in the DEB payload."""

import importlib.util
from pathlib import Path
import tarfile

import pytest

spec = importlib.util.spec_from_file_location(
    "validate", Path(__file__).resolve().parents[1] / "scripts/validate.py"
)
validate = importlib.util.module_from_spec(spec)
spec.loader.exec_module(validate)


def directory(name, mode):
    entry = tarfile.TarInfo(name)
    entry.type = tarfile.DIRTYPE
    entry.mode = mode
    return entry


@pytest.mark.parametrize("root", [".", "./"])
def test_deb_accepts_world_traversable_directories(root):
    validate.verify_deb_directories([directory(root, 0o755), directory("./usr", 0o755)])


@pytest.mark.parametrize(
    ("members", "message"),
    [
        ([directory(".", 0o700)], "root must have mode 0755"),
        ([directory("./usr", 0o755)], "root must have mode 0755"),
        ([directory(".", 0o755), directory("./usr", 0o750)], "not world-traversable"),
    ],
)
def test_deb_rejects_nontraversable_or_missing_directories(members, message):
    with pytest.raises(SystemExit, match=message):
        validate.verify_deb_directories(members)
