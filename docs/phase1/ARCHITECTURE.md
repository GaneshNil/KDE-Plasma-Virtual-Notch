# 5. Modular System Architecture

This is the original architecture proposal. In the recovered 2.0 source,
`main.qml` hosts the applet and overlay, `Island.qml` renders its three visual
states, and `StatsCard.qml` loads the selected dashboard page. The KWin helper
signals hover changes through Plasma scripting. The Python user service
provides authenticated loopback access to platform controls and wallpapers.

```mermaid
flowchart TD
    subgraph KWin_and_Compositor ["KWin & Wayland Compositor"]
        KWScript["KWin Cursor Script<br/>(kwin-script/contents/code/main.js)"]
        LayerShellService["LayerShell Qt Protocol"]
    end

    subgraph Dynamic_Island_Plasmoid ["Plasmoid: io.github.wnibraj.virtualnotch"]
        PlasmoidHost["PlasmoidItem (Panel Host)"]
        ConfigManager["KConfig / Plasmoid.configuration<br/>(main.xml + ConfigPages)"]
        
        subgraph Overlay_Window ["Wayland LayerShell Window (Click-through)"]
            ShapeContainer["Island Shape & Rim<br/>(QtQuick.Shapes + MultiEffect)"]
            StateController["State Machine<br/>(Compact | Expanded | Activity)"]
            EventQueue["Event Prioritizer & Queue"]
            
            subgraph Modules ["Modular Feature Components (modules/)"]
                ModClock["ClockWeatherModule"]
                ModMedia["MediaModule (MPRIS)"]
                ModMic["MicrophoneModule (PipeWire)"]
                ModNotify["NotificationModule"]
                ModSys["SystemMonitorModule"]
                ModNet["NetworkModule"]
                ModBT["BluetoothModule"]
                ModAudio["AudioControlModule"]
                ModBat["BatteryModule"]
                ModUSB["UsbModule"]
                ModClip["ClipboardModule"]
            end
        end
        
        subgraph Config_Dialog ["Graphical Settings Dialog (kcm)"]
            ConfGen["General & Positioning"]
            ConfApp["Appearance & Theme Presets"]
            ConfMod["Module Switches & Order"]
            ConfPerf["Performance & Refresh Rates"]
        end
    end

    subgraph KDE_System_Services ["Underlying KDE System Services (Preserved)"]
        MprisService["org.kde.plasma.private.mpris"]
        VolumeService["org.kde.plasma.private.volume (PipeWire)"]
        SensorService["org.kde.ksysguard.sensors (ksystemstats)"]
        NotifyService["org.kde.notificationmanager"]
        NetworkService["org.kde.networkmanager"]
        BluezService["org.kde.bluezqt"]
        ClipboardService["org.kde.plasma.private.clipboard"]
    end

    %% Connections
    KWScript -->|D-Bus hover levels| PlasmoidHost
    PlasmoidHost --> ConfigManager
    PlasmoidHost --> Overlay_Window
    LayerShellService --> Overlay_Window

    StateController --> ShapeContainer
    EventQueue --> StateController
    Modules --> EventQueue
    Modules --> StateController

    ModMedia <--> MprisService
    ModMic <--> VolumeService
    ModSys <--> SensorService
    ModNotify <--> NotifyService
    ModNet <--> NetworkService
    ModBT <--> BluezService
    ModClip <--> ClipboardService

    ConfigManager <--> Config_Dialog
    ConfigManager --> Modules
```

---

## 1. Modular Architecture Principles

1. **Pluggable Component Directory (`package/contents/ui/modules/`):**
   - Each module is an isolated QML file implementing a standard contract (`BaseModule.qml` or property interface: `enabled`, `activeState`, `compactView`, `expandedView`, `priority`).
2. **Dynamic Loader Pattern:**
   - Modules are instantiated via `Loader` components guarded by `Plasmoid.configuration.<module>Enabled`.
   - Disabled modules incur **zero** runtime memory, **zero** D-Bus subscriptions, and **zero** timer ticks.
3. **Event Priority Engine:**
   - Priority hierarchy:
     1. High: Microphone activity & Incoming Notifications (temporary expand/toast).
     2. Medium: Media track changes & USB connect/disconnect alerts.
     3. Low / Ambient: Clock, weather, background sensors.
4. **Decoupled Settings Interface:**
   - Uses standard KDE Plasma Applet Configuration mechanism (`package/contents/ui/configGeneral.qml`, `configAppearance.qml`, `configModules.qml`), accessible directly via right-click settings without manual code edits.

