# 2. Existing Repository Audit: plasma-virtual-notch

**Base Repository:** `https://github.com/wnibraj/plasma-virtual-notch`  
**License:** GPL-2.0+ (GNU General Public License v2.0 or later)  
**Author:** wnibraj (with Claude Opus 5.5 co-authoring)  
**Latest Git Commit Audited:** `ea60a81` ("Show weather on the notch instead of CPU temperature", 2026-11-09)

---

## 1. Project Structure & Inventory

```
plasma-virtual-notch/
├── LICENSE                          # GNU GPL v2.0+
├── README.md                         # Documentation & installation guide
├── install.sh                        # Shell installer script
├── uninstall.sh                      # Clean removal script
├── docs/                             # Media assets (demo.gif, screenshots)
├── kwin-script/                      # Companion KWin script
│   ├── metadata.json                 # KPackage metadata for KWin script
│   └── contents/code/main.js         # Cursor tracking and zone level dispatcher
├── package/                          # Main Plasmoid package
│   ├── metadata.json                 # Plasmoid metadata (io.github.wnibraj.virtualnotch)
│   └── contents/
│       ├── config/main.xml           # KConfig schema (hover, sensors, weather)
│       └── ui/
│           ├── main.qml              # Host plasmoid + click-through LayerShell Window
│           ├── Island.qml            # Visual notch morphing shape + state container
│           ├── Equalizer.qml         # Procedural multi-bar audio equalizer animation
│           ├── StatsCard.qml         # Expanded dashboard with clock, media, sensors
│           └── StatRow.qml           # Reusable sensor row with animated progress bar
└── tools/                            # Development preview and demo rendering tools
```

---

## 2. Architecture & Design Analysis

### A. Windowing & Display Model
- **Mechanism:** Uses a hidden Plasmoid (0x0 px in panel/desktop) that spawns a standalone Wayland `LayerShell.Window`.
- **Window Flags:** Frameless, non-focus-accepting, and completely **transparent for input** (`Qt.WindowTransparentForInput`).
- **Layer:** `LayerShell.Window.LayerTop`, anchored to top, exclusion zone `-1` (does not push down desktop windows or browser tabs).
- **Advantage:** Tabs directly under the notch remain 100% clickable!
- **Challenge:** Because the window is transparent to input, the widget itself cannot receive mouse clicks or direct hover events.

### B. The KWin Script Bridge
- **Script:** `kwin-script/contents/code/main.js` (ID: `virtualnotch`).
- **Mechanism:** Listens to `workspace.cursorPosChanged`. Calculates distance `(dx, dy)` from top-center screen.
- **Hover Zones:**
  - `0`: Away (normal display).
  - `1`: Approaching / near notch (`dy <= 48px`, `dx <= 160px`) -> tells widget to slide up out of view so underlying browser tabs are visible.
  - `3`: Pushed against top screen edge above notch (`dy <= 1px`, `dx <= 130px`) -> triggers 600ms dwell timer to open the expanded card.
  - `2`: Over the expanded card (`dy <= 470px`, `dx <= 195px`) -> keeps card open.
- **Communication:** Evaluates JavaScript via D-Bus on `org.kde.plasmashell` `/PlasmaShell` to write `hover` level to widget configuration and call `reloadConfig()`.

### C. Visual Rendering & Styling
- **Island Shape:** Implemented via `QtQuick.Shapes` `Shape` with continuous curves: concave top fillets ("shoulders") transitioning smoothly to convex rounded bottom corners.
- **Glow & Rim:** Rendered via `QtQuick.Effects` `MultiEffect` with dynamic rim color based on active state:
  - Violet/purple (`#c77dff`) in idle state.
  - Pink (`#ff8fd8`) when music is playing.
  - Pulsing orange (`#ff9f43`) when microphone is active.
- **Background:** Solid black (`#000000`) matching hardware camera cutouts.

### D. Existing Features Audited
1. **Clock:** 12/24h digital clock in collapsed notch and expanded card.
2. **Microphone Activity Detection:** Real-time PipeWire/PulseAudio monitoring via `org.kde.plasma.private.volume` (`SourceModel` and `SourceOutputModel`). Filters out loopbacks and system apps using regex. Pulses orange when active and shows application name.
3. **MPRIS Media Integration:** Real-time track title, artist, album art, and animated procedural equalizer via `org.kde.plasma.private.mpris`.
4. **Weather vs. CPU Temp:** Fetches Open-Meteo current weather if city is configured; falls back to CPU temperature sensor.
5. **System Stats Card:** CPU temp/load, GPU temp/load, RAM usage, SSD temp, Battery charge, Fan speed, and system uptime.
6. **Lazy Sensor Subscription:** Sensors only update when the card is expanded (`root.wantStats`), preserving battery and CPU when idle.

---

## 3. Historical installation discrepancy

An applet instance and an enabled KWin script were recorded in a local desktop
configuration at a time when the applet package files were absent. Compare
the installed package, applet instance and helper state separately when
diagnosing a missing overlay.

## Source provenance

The four original upstream commits through
[`ea60a81`](https://github.com/wnibraj/plasma-virtual-notch/commit/ea60a81acad447f364a615425eefd4f5d66026d0)
are retained by object ID. The rebuilt contributor history includes 32 commits
that changed application source or public documentation. Each carries its
original fork commit ID, including the final imported snapshot at `7c8590e`.
Contributor attribution uses the public GitHub noreply address. Private audit
files and machine-specific values were omitted or generalized before import.
The complete original repositories and their refs were preserved in a private
verified backup. The project retains the original [GPL license](../../LICENSE)
and credits wnibraj for creating the original Virtual Notch.
