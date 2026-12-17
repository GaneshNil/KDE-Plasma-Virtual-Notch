# 9. Implementation Roadmap

Historical development roadmap recorded during the original modular port. It describes the goals of that phase.

```mermaid
flowchart LR
    P1[Phase 1: Research & Audit] --> P2[Phase 2: Foundation & Branch]
    P2 --> P3[Phase 3: Core Dynamic Island States]
    P3 --> P4[Phase 4: Modular Integrations]
    P4 --> P5[Phase 5: Graphical Settings KCM]
    P5 --> P6[Phase 6: Profiling & Optimization]
    P6 --> P7[Phase 7: Packaging & Release]
```

---

## Roadmap Phases & Deliverables

### Phase 1: Research & Environment Audit (Completed)
- [x] Complete repository audit and source code inspection.
- [x] Inspect existing user configuration and discrepancy resolution.
- [x] System environment verification on Fedora 45 / KDE 6.8.2 / Wayland.
- [x] QML module and D-Bus availability audit.
- [x] Production of 9 comprehensive Phase 1 reports.

### Phase 2: Foundation & Project Structuring
- [ ] Establish development branch `feature/modular-dynamic-island`.
- [ ] Back up project-owned state privately before deployment.
- [ ] Create modular folder structure (`package/contents/ui/modules/`, `package/contents/ui/components/`).
- [ ] Establish `BaseModule.qml` contract.
- [ ] Implement enhanced `main.xml` configuration schema with individual module flags.

### Phase 3: Core Dynamic Island Morphing Engine
- [ ] Implement robust 3-state state machine (Compact, Expanded, Activity).
- [ ] Implement parametric SVG/Shape continuous curve with smooth spring physics.
- [ ] Implement temporary activity event queue with priority arbitration.
- [ ] Preserve original aesthetic (violet/pink/orange dynamic rim and black fill).

### Phase 4: System Integrations (Modules A through K)
- [ ] Module A: MPRIS Media (full playback controls, track metadata, responsive artwork).
- [ ] Module B: Microphone Activity (PipeWire source monitoring, app badges, ignore list).
- [ ] Module C: Notifications (active alert pill, dismiss actions, category filters).
- [ ] Module D & E: Network & Bluetooth (quick status indicators, connected devices).
- [ ] Module F: Audio Master Control (volume slider, mute toggle, output sink).
- [ ] Module G: Battery & Power Management (charging states, health, AC profile).
- [ ] Module H: System Monitoring (CPU, GPU, RAM, Fan, NVMe SSD sensors via ksystemstats).
- [ ] Module I: USB storage insert/remove toasts (non-privileged). Deferred until after 2.1.0.
- [ ] Module J: Clipboard (KDE Klipper preview with privacy toggle).
- [ ] Module K: Clock & Weather (Open-Meteo throttled forecast with CPU temp fallback).

### Phase 5: Graphical Settings (Plasma Native KCM)
- [ ] Build QML configuration pages (`configGeneral.qml`, `configAppearance.qml`, `configModules.qml`).
- [ ] Wire up real-time live preview of color themes, corner radius, and notch dimensions.
- [ ] Verify instant settings persistence without requiring plasmashell restart.

### Phase 6: Profiling & Resource Optimization
- [ ] Memory and CPU profiling under idle and stress workloads.
- [ ] Verification of lazy-loading and complete timer suspension when idle.
- [ ] D-Bus event audit to eliminate any redundant polling.

### Phase 7: Verification, Packaging & Handover
- [ ] Full regression testing across Wayland display resizing, suspend/resume, and player switching.
- [ ] Hardened `install.sh` and `uninstall.sh` with safe rollback hooks.
- [ ] User and developer documentation update.

