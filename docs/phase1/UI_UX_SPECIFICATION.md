# 6. UI/UX Design & Interaction Specification

This historical design specification records interaction and styling goals.
The recovered source has three settings pages and four dashboard tabs
(Stats, Media, Controls and Wallpapers), plus adaptive wallpaper colors and
a reduced-motion mode. Use the running build to verify precise dimensions
and available interactions.

## 1. Aesthetic Identity & Token Continuity
- **Notch Baseline:** Deep dark surface (`#000000` or `#0a0a10` in dark themes), matching hardware webcam cutouts.
- **Silhouette Geometry:** Continuous parametric curve (`QtQuick.Shapes` `ShapePath`) with top concave fillets (radius: 10px default, configurable) transitioning smoothly to rounded bottom corners.
- **Accent Lighting (Rim):** MultiEffect drop-shadow & glow reacting to desktop activity:
  - Ambient Idle: Subtle violet accent (`#c77dff`).
  - Music Active: Vibrant magenta/pink (`#ff8fd8`).
  - Microphone In Use: Pulsing amber/orange (`#ff9f43`).
  - Alert / Priority Event: Cyan / emerald green / crimson glow based on context.

---

## 2. Interaction States

### State 1: Compact Notch (Ambient Mode)
- **Dimensions:** Width: 250px (auto-expands to 280px with active mic), Height: 32px.
- **Layout:**
  - Left: Digital clock (or microphone recording pill if active).
  - Center: Hardware camera lens simulation aperture.
  - Right: Contextual widget (Active Equalizer if music playing -> Weather icon & temp -> CPU temp fallback).
- **Behavior:** Unobtrusive, click-through; slides up when cursor approaches top tabs.

### State 2: Expanded Notch (Dashboard / Card Mode)
- **Dimensions:** Width: 380px–420px, Height: Dynamic based on active modules (up to 480px).
- **Trigger:** Top-edge cursor dwell (~500ms–600ms) or configurable keyboard shortcut / hotkey.
- **Layout:**
  - Header: Time (large), date, and mic status badge.
  - Interactive Media Section: Track info, album art, animated equalizer, playback controls (Play/Pause/Skip/Back).
  - Quick Toggles / System Bar: Master volume slider with mute, Wi-Fi status, Bluetooth status, Battery charge & ETA.
  - Performance Grid: CPU, GPU, RAM, NVMe SSD, Fan RPM with responsive color-coded health meters.

### State 3: Activity / Notification State (Dynamic Island Pulse)
- **Trigger:** Ephemeral system event (e.g. microphone stream opened, new music track started, notification received).
- **Dimensions:** Morphing pill (width adapts smoothly to content, e.g. 320px × 40px).
- **Duration:** Configurable timeout (default 3.5 seconds) with graceful ease-in/ease-out spring animation before collapsing back to compact state.

---

## 3. Graphical Configuration System (Plasma Native KCM)
Exposes the following settings tabs in the widget settings dialog:
1. **General:** Position offset, screen attachment, hotkey trigger, hover slide-away behavior.
2. **Appearance:** Fill color, rim color mode (auto-accent vs custom), opacity, corner radius, fillet curve radius.
3. **Modules:** Checkboxes to enable/disable each of the 11 modular components.
4. **Behavior & Animation:** Dwell duration, activity alert duration, spring bounce tension.
5. **Hardware Sensors:** Manual override dropdowns for GPU, Fan, SSD, and Battery sensor paths.

