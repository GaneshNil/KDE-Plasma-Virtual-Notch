# 7. Performance Measurement & Optimization Plan

## 1. Historical targets and guardrails

These targets require measurement on the actual build and desktop session.
- **Idle Compact Mode:**
  - CPU utilization: < 0.2% in the original reference environment.
  - Memory consumption (RSS): < 35 MB total plasmoid footprint.
  - Active Timers: Only 1 clock timer ticking (10-second interval).
  - Sensor polling: 0 active sensors (strictly subscribed on demand).
- **Expanded Card Mode:**
  - Smooth 60 FPS transitions (Wayland frame pacing).
  - Sensor update interval: Configurable (default 1500 ms).
  - Sensors instantly paused/unsubscribed upon collapse (`enabled: root.wantStats`).

---

## 2. Optimization Principles
1. **Lazy Loading via `Loader`:**
   - Expensive visual delegates and models are instantiated only when enabled and visible.
2. **Zero Animation in Background:**
   - Animated components (e.g. `Equalizer`, `pulse`) have animations explicitly stopped when `!visible` or `!active`.
3. **Event-Driven Signal Handling:**
   - D-Bus and PulseAudio models emit signals only on actual state change (`onObjectAdded`, `onCorkedChanged`), preventing busy wait loops.
4. **Artwork Caching & Asynchronous Loading:**
   - Album art loads asynchronously (`asynchronous: true`) with constrained sourceSize (`sourceSize.width: 128`) to prevent memory bloating from 4K artwork.
5. **Weather Request Throttling:**
   - Open-Meteo throttled to 15-minute intervals with backoff retry timer.

---

## 3. Profiling & Measurement Methodology
- **Memory Footprint:** Measured via `smem -u ganesh` and `pmap` isolating the PlasmaShell child worker.
- **CPU Overhead:** Monitored via `pidstat -p $(pgrep plasmashell) 1 10`.
- **D-Bus Traffic:** Audited using `dbus-monitor --session` to ensure no spam loops exist between KWin and Plasmoid.

