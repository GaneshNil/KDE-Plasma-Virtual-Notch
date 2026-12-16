# Contributing

Use a feature branch from the current development tip. Keep the Plasma applet
and KWin IDs stable. Avoid storing personal hardware identifiers, complete
desktop configurations or tokens in tests and docs.

Build and validate the project locally:

```bash
./scripts/build-native.sh
python3 scripts/validate.py --archives dist --qmllint
PYTHONDONTWRITEBYTECODE=1 python3 -m pytest -q -p no:cacheprovider
```

If `qmllint` is outside your PATH, pass its full path. Use temporary KDE
sessions for install, update, or compositor tests. Document the exact Plasma,
KWin, Qt, hardware and session versions with each verification result.
Use sample data for screenshots and recordings. Preserve applicable source
notices and the original GPL license. See the
[distribution recipe guide](packaging/README.md) for builders.
