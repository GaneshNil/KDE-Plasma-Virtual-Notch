# Isolated Wayland verification

The candidate runtime at `8afeafb` was compared with the
[recovered baseline](baseline/README.md) on Fedora 45, Plasma and KWin 6.8.4,
Qt 6.12.1 and a software-rendered nested Wayland session. These results apply
to this fixture.

| Case | Observed result |
| --- | --- |
| Single output | Compact surface 158 × 34 with an empty input region and keyboard interaction disabled. Stats expanded to 442 × 141 with on-demand keyboard interaction. |
| Two outputs | Two 900 × 600 outputs, each with its own Plasma containment and notch applet. The Wayland protocol trace showed a different output handle for each notch. |
| Hover handoff | The scripted test exercised approach, dwell, expanded hysteresis, output removal and negative-origin output handoff. It checked that the old output’s applet received only the reset and that the new output’s applet received the dwell state. Physical input was not exercised. |
| Missing optional providers | The Controls page and the overlay loaded after hiding the volume, MPRIS, NetworkManager and Plasma5Support QML modules inside the fixture. Missing providers emitted import diagnostics scoped to their own components. |
| Native installation | Both native archives registered. The combined bundle passed dry run, update, disable, rollback, removal, reinstall restoring a saved notch width, and purge. The fixture had no systemd user manager. Unit lifecycle was checked with test shims. |
| Live screenshot | KWin exited on screenshot capture with the device-free renderer. The images below come from the offscreen fixture. |
| Display hotplug, mixed scale, lock/fullscreen, physical keyboard and mouse, GPU acceleration, login and suspend | Not tested in this fixture. |

## Visual comparison

The matching Qt Quick fixture loads the real Island, stats and equalizer code
with synthetic data. Pixel comparisons cover the captured frames rather than
the timing of physical pointer interactions.

| Scene | Before | After | Pixels changed |
| --- | --- | --- | ---: |
| Compact clock | [Before](visuals/before/idle.png) | [After](visuals/after/idle.png) | 0 / 51,840 |
| Playing media | [Before](visuals/before/music.png) | [After](visuals/after/music.png) | 24 / 51,840 |
| Microphone activity | [Before](visuals/before/mic.png) | [After](visuals/after/mic.png) | 0 / 51,840 |
| Expanded stats | [Before](visuals/before/card.png) | [After](visuals/after/card.png) | 0 / 331,200 |

## Process comparison

Six one-second samples per state in the same KWin/Mutter setup. CPU is mean
single-core process utilization, and memory is median process RSS.

| Plasma process | Baseline CPU | Candidate CPU | Baseline RSS | Candidate RSS |
| --- | ---: | ---: | ---: | ---: |
| Desktop without applet | 0.83% | 2.33% | 407.1 MiB | 406.8 MiB |
| Compact | 0.33% | 0.33% | 455.7 MiB | 452.7 MiB |
| Expanded Stats | 0.50% | 0.50% | 456.0 MiB | 453.9 MiB |

The empty-session CPU measurements varied. These short, full-process samples
are suitable for spotting a large regression in the fixture. They do not
establish a performance improvement, GPU utilization, or animation FPS.
See the [candidate samples](candidate-process-samples.csv).
