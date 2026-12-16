# Compatibility baseline

Source revision `dab623d` contains the runtime recovered from `7c8590e`.
The verification ran on Fedora 45 with Plasma and KWin 6.8.4, Qt 6.12.1,
and a single virtual 1280 × 800 Wayland output at scale 1 and 60 Hz.
KWin ran nested under a headless, software-rendered Mutter session. The test
had private D-Bus, home, XDG directories, network namespace and loopback.
The host desktop and its installed applets were outside the namespace.

| Test | Result | Observation |
| --- | --- | --- |
| Existing regression suite | Pass | 43 tests, including mock installation, rollback, HTTP routes, schema and KWin input logic |
| Native package registration | Pass | `kpackagetool6` installed both source packages into the disposable user account |
| KWin helper | Pass with qualification | The package registered. Reconfigure alone left the script unloaded, so the existing installer fallback explicitly loaded and started the script |
| Bridge health | Pass | Private loopback returned version 2.0.0, healthy status and available Python D-Bus bindings |
| Applet and compact overlay | Pass | Plasma created the applet instance. KWin accepted a 158 × 34 top-layer surface with keyboard interactivity disabled and an input region set |
| Expanded overlay | Pass | A project-scoped toggle command opened Stats. The surface grew to 442 × 141 and requested on-demand keyboard interaction |
| Live visual capture | Blocked | Spectacle caused KWin to exit when capturing from either tested device-free backend. Separate offscreen previews render the unmodified Island component with sample data |
| Physical input, multi-monitor, GPU and wallpaper application | Not tested | The fixture has one output and no physical hardware services |

## Resource samples

These are six one-second samples per state. CPU uses process user and system
ticks divided by elapsed monotonic time and is expressed as a fraction of one
logical core. RSS is process resident memory from `/proc`. The bridge ran in
all three states, including the desktop control case without an applet.

| State | Plasma mean CPU | Plasma median RSS | KWin median RSS | Bridge median RSS |
| --- | ---: | ---: | ---: | ---: |
| Desktop without applet | 0.83% | 407.1 MiB | 88.8 MiB | 28.3 MiB |
| Compact notch | 0.33% | 455.7 MiB | 88.8 MiB | 29.2 MiB |
| Expanded Stats | 0.50% | 456.0 MiB | 88.8 MiB | 29.3 MiB |

These short samples include the full desktop process and have coarse CPU
resolution. They establish a comparison point in this fixture. They do not
establish the cost of the applet alone, hardware GPU usage or delivered FPS.
Use the same renderer and trace settings for the comparison.

## Visual fixtures

The PNGs here were generated using the unchanged `tools/preview.qml` with
its `idle`, `music`, `mic` and `card` arguments. They use synthetic data.
The [process samples](process-samples.csv) are from the separate live Qt
and KWin test.
