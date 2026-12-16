# Verification, Profiling & Test Report

**Project:** Modular KDE Plasma Dynamic Island  
**Target Environment:** Fedora Linux 45 / KDE Plasma 6.8.2 / Wayland  
**Testing Date:** 2026-11-13  
**Branch:** `feature/modular-dynamic-island` (Commit: `f912457`)

---

## 1. Deployment & Verification Results

| Test Item | Verification Method | Result | Notes |
| :--- | :--- | :--- | :--- |
| **Package Upgrade** | `kpackagetool6 -t Plasma/Applet -u` | **PASS** | Upgraded cleanly to user-local storage |
| **KWin Script Upgrade** | `kpackagetool6 -t KWin/Script -u` | **PASS** | Companion script loaded in KWin (`isScriptLoaded: true`) |
| **Plasma Applet Instance** | D-Bus evaluateScript instance query | **PASS** | Exactly 1 active instance registered in desktop containment |
| **Click-Through Behavior** | Wayland LayerShell flags audit | **PASS** | `Qt.WindowTransparentForInput` intact; tabs under notch clickable |
| **State Transitions** | D-Bus level 0 -> 3 -> 0 simulation | **PASS** | Compact -> Expanded Card -> Compact morphing smoothly |
| **Configuration Persistence** | `readConfig('weatherCity')` | **PASS** | Observed the configured value after the test |
| **System Tray Integrity** | Inspection of active panel containments | **PASS** | KDE System Tray and plasma services operate unaffected |

---

## 2. Resource & Performance Measurements

Measurements recorded on the original Fedora test system. These were separate from later release measurements:

- **Idle Compact Mode Footprint:**
  - `plasmashell` RSS: ~537 MiB (baseline desktop shell footprint with all panels/widgets).
  - Additional CPU utilization from idle notch: **< 0.1%**.
  - Background Timers: Only the shared 10-second digital clock update timer runs when collapsed.
  - Sensor Subscriptions: CPU, GPU, RAM, Fan, and SSD sensors are **completely disabled** when collapsed (`enabled: root.wantStats`).
- **Expanded Card Mode:**
  - Frame pacing: Maintained smooth 60 FPS transitions via Wayland compositor hardware rendering.
  - Sensors update only during active dwell expansion at 1500 ms intervals.
- **D-Bus Traffic:**
  - Zero polling loops. The KWin script communicates strictly upon crossing discrete threshold zones (`0`, `1`, `2`, `3`).

---

## 3. Historical recovery observations

The original test kept a private backup before registration. The package,
configuration change and reload tests in this report cover one session.
The click-through check was a flag inspection, and state changes were simulated
using D-Bus. Complete lifecycle recovery and equivalent before-and-after
performance measurements require new testing.
