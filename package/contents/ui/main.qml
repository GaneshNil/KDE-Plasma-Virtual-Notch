/*
 * Virtual Notch — Modular Dynamic Island for Plasma 6 (Wayland).
 *
 * - Click-through layer-shell overlay: no panel, no border, never blocks browser tabs.
 * - 3 Morphing States:
 *     1. Compact State: Clock, camera lens, weather/equalizer/CPU fallback.
 *     2. Activity State (Dynamic Island Pulse): Ephemeral notifications, mic activation, volume, track change.
 *     3. Expanded State (Dashboard Card): Media controls, quick toggles, system stats.
 * - Modular feature loading: each module is an isolated component activated on demand.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "components" as Components

PlasmoidItem {
    id: root

    // A provider can fail to load without invalidating the applet.
    readonly property var mediaModule: mediaLoader.item
    Components.FeatureLoader { id: mediaLoader; host: root; implementation: Qt.resolvedUrl("modules/MediaModule.qml"); active: root.enableMedia }
    readonly property var micModule: micLoader.item
    Components.FeatureLoader { id: micLoader; host: root; implementation: Qt.resolvedUrl("modules/MicrophoneModule.qml"); active: root.enableMicrophone }
    readonly property var notificationModule: notificationLoader.item
    Components.FeatureLoader { id: notificationLoader; host: root; implementation: Qt.resolvedUrl("modules/NotificationModule.qml"); active: root.enableNotifications }
    readonly property var audioModule: audioLoader.item
    Components.FeatureLoader { id: audioLoader; host: root; implementation: Qt.resolvedUrl("modules/AudioModule.qml"); active: root.enableAudio }
    readonly property var networkModule: networkLoader.item
    Components.FeatureLoader { id: networkLoader; host: root; implementation: Qt.resolvedUrl("modules/NetworkModule.qml"); active: root.enableNetwork }
    readonly property var bluetoothModule: bluetoothLoader.item
    Components.FeatureLoader { id: bluetoothLoader; host: root; implementation: Qt.resolvedUrl("modules/BluetoothModule.qml"); active: root.enableBluetooth }
    readonly property var batteryModule: batteryLoader.item
    Components.FeatureLoader { id: batteryLoader; host: root; implementation: Qt.resolvedUrl("modules/BatteryModule.qml"); active: root.enableBattery }
    readonly property var brightnessModule: brightnessLoader.item
    Components.FeatureLoader { id: brightnessLoader; host: root; implementation: Qt.resolvedUrl("modules/BrightnessModule.qml") }
    readonly property var powerModule: powerLoader.item
    Components.FeatureLoader { id: powerLoader; host: root; implementation: Qt.resolvedUrl("modules/PowerProfileModule.qml"); active: root.open && root.activePage === 2 }
    readonly property var dockerModule: dockerLoader.item
    Components.FeatureLoader { id: dockerLoader; host: root; implementation: Qt.resolvedUrl("modules/DockerModule.qml"); active: root.wantStats }
    readonly property var backendBridge: backendLoader.item
    Components.FeatureLoader { id: backendLoader; host: root; implementation: Qt.resolvedUrl("components/BackendBridge.qml") }
    readonly property var wallpaperTransitionOverlay: overlayLoader.item ? overlayLoader.item.transition : null

    // ---------- Wallpaper Transitions (Circle Out, Slide, Dissolve, Parallax, Zoom) ----------
    readonly property string wallpaperTransition: Plasmoid.configuration.wallpaperTransition || "circle"
    readonly property int wallpaperTransitionDurationMs: Plasmoid.configuration.wallpaperTransitionDurationMs !== undefined
        ? Plasmoid.configuration.wallpaperTransitionDurationMs : 900
    function setWallpaperTransition(type) {
        Plasmoid.configuration.wallpaperTransition = type;
    }

    readonly property var wallpaperFavorites: Plasmoid.configuration.wallpaperFavorites || []
    readonly property var recentWallpapers: Plasmoid.configuration.recentWallpapers || []
    function toggleWallpaperFavorite(path) {
        const paths = Array.from(wallpaperFavorites);
        const index = paths.indexOf(path);
        if (index < 0) paths.unshift(path);
        else paths.splice(index, 1);
        Plasmoid.configuration.wallpaperFavorites = paths;
    }

    function triggerWallpaperChange(newPath, explicitType) {
        if (!newPath || !backendBridge?.available || wallpaperBusy) return;
        wallpaperBusy = true;
        let trans = explicitType || wallpaperTransition;
        if (trans === "random") {
            const options = ["circle", "slide", "dissolve", "parallax", "zoom"];
            trans = options[Math.floor(Math.random() * options.length)];
        }
        function apply() {
            backendBridge.setWallpaper(newPath, function(ok) {
                wallpaperBusy = false;
                if (wallpaperTransitionOverlay) wallpaperTransitionOverlay.markWallpaperApplied();
                if (ok) {
                    const history = Array.from(recentWallpapers).filter(p => p !== newPath);
                    Plasmoid.configuration.recentWallpapers = [newPath].concat(history).slice(0, 12);
                    eventQueue.postEvent("wallpaper", newPath.split("/").pop(), 1, 2200, cAccent);
                }
            });
        }
        if (reducedMotion || trans === "none" || !backendBridge.currentWallpaper || !wallpaperTransitionOverlay) apply();
        else wallpaperTransitionOverlay.startTransition(backendBridge.currentWallpaper, newPath, trans, apply);
    }
    property bool wallpaperBusy: false

    function wallpaperUrl(path) {
        return path.startsWith("file:") ? path : "file://" + path.split("/").map(encodeURIComponent).join("/");
    }

    readonly property Components.EventQueue eventQueue: Components.EventQueue {
        defaultDurationMs: Plasmoid.configuration.activityDurationMs || 3500
        defaultAccent: root.cAccent
        userInteracting: root.open
    }

    readonly property string themeMode: Plasmoid.configuration.themeMode || "custom"
    property string _prevThemeMode: "custom"
    function toggleWallpaperTheme() {
        if (themeMode === "wallpaper") {
            Plasmoid.configuration.themeMode = (_prevThemeMode && _prevThemeMode !== "wallpaper") ? _prevThemeMode : "custom";
        } else {
            _prevThemeMode = themeMode;
            Plasmoid.configuration.themeMode = "wallpaper";
        }
    }
    function openSettings() {
        const act = Plasmoid.internalAction("configure");
        if (act && act.trigger) {
            open = false;
            act.trigger();
        }
    }
    onThemeModeChanged: {
        if (themeMode === "wallpaper" && backendBridge && backendBridge.available && !backendBridge.currentWallpaper) {
            backendBridge.loadState();
        }
    }
    function _analyzeWallpaperPalette(ready, dominant, highlight, paletteList) {
        if (!ready) {
            return {
                chromatic: false, hue: 0.72, bgSat: 0.0,
                bgL: 0.12, surfaceL: 0.185, raisedL: 0.255,
                accent: Plasmoid.configuration.accentColor || "#c084fc"
            };
        }
        const candidates = [dominant, highlight];
        for (let i = 0; paletteList && i < paletteList.length; i++) {
            if (paletteList[i] && paletteList[i].color) candidates.push(paletteList[i].color);
        }
        let base = null;
        for (let i = 0; i < candidates.length; i++) {
            const c = candidates[i];
            if (c && c.hslHue >= 0 && c.hslSaturation >= 0.08) {
                base = c;
                break;
            }
        }
        const chromatic = base !== null;
        const hue = chromatic ? base.hslHue : 0.72;
        const bgSat = chromatic ? Math.max(0.24, Math.min(0.50, base.hslSaturation * 0.85)) : 0.0;

        let lumaSum = 0.0;
        let weightSum = 0.0;
        if (paletteList && paletteList.length > 0) {
            const count = Math.min(5, paletteList.length);
            for (let i = 0; i < count; i++) {
                const item = paletteList[i];
                if (!item || !item.color) continue;
                const c = item.color;
                const w = (item.ratio !== undefined && item.ratio > 0) ? item.ratio : 1.0;
                const luma = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
                lumaSum += luma * w;
                weightSum += w;
            }
        }
        const meanLuma = weightSum > 0
            ? (lumaSum / weightSum)
            : (0.299 * dominant.r + 0.587 * dominant.g + 0.114 * dominant.b);
        const veryLightWp = meanLuma >= 0.66;
        const bgL = veryLightWp ? 0.19 : (0.115 + Math.min(0.60, Math.max(0.0, meanLuma)) * 0.08);
        const surfaceL = bgL + 0.065;
        const raisedL = bgL + 0.135;

        let bestAccent = null;
        let bestScore = -1.0;
        const accentPool = [highlight, dominant];
        for (let i = 0; paletteList && i < paletteList.length; i++) {
            if (paletteList[i] && paletteList[i].color) accentPool.push(paletteList[i].color);
        }
        for (let i = 0; i < accentPool.length; i++) {
            const c = accentPool[i];
            if (!c || c.hslHue < 0 || c.hslSaturation < 0.10) continue;
            const lVal = c.hslLightness;
            const score = c.hslSaturation * (1.15 - Math.abs(lVal - 0.54));
            if (score > bestScore) {
                bestScore = score;
                bestAccent = c;
            }
        }
        const accent = bestAccent
            ? Qt.hsla(bestAccent.hslHue,
                      Math.max(0.55, Math.min(0.90, bestAccent.hslSaturation)),
                      Math.max(0.66, Math.min(0.76, bestAccent.hslLightness)),
                      1.0)
            : (chromatic ? Qt.hsla(hue, Math.max(0.58, bgSat * 1.4), 0.72, 1.0) : "#e4e4e7");

        return {
            chromatic: chromatic, hue: hue, bgSat: bgSat,
            bgL: bgL, surfaceL: surfaceL, raisedL: raisedL,
            accent: accent
        };
    }

    readonly property bool wallpaperPaletteReady: root.themeMode === "wallpaper"
        && wallpaperSampler.status === Image.Ready
        && wallpaperColors.palette.length > 0
    readonly property color _wallpaperDominant: wallpaperPaletteReady ? wallpaperColors.dominant : "#0b0c10"
    readonly property color _wallpaperHighlight: wallpaperPaletteReady ? wallpaperColors.highlight : "#c084fc"
    readonly property var _wpTheme: _analyzeWallpaperPalette(
        wallpaperPaletteReady, _wallpaperDominant, _wallpaperHighlight,
        wallpaperPaletteReady ? wallpaperColors.palette : []
    )
    readonly property var _themePresets: ({
        obsidian: { bg: "#0b0c10", surface: "#17191f", raised: "#272a32", text: "#f5f5f7", accent: "#c084fc" },
        midnight: { bg: "#090e1a", surface: "#121b2f", raised: "#1e2c4a", text: "#f1f5f9", accent: "#60a5fa" },
        graphite: { bg: "#121110", surface: "#1e1c1a", raised: "#2e2a27", text: "#f5f2ed", accent: "#f59e0b" },
        emerald:  { bg: "#091210", surface: "#111f1b", raised: "#1c312b", text: "#f0fdf4", accent: "#34d399" }
    })
    readonly property color cBg: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, _wpTheme.bgSat, _wpTheme.bgL, 1.0);
        if (themeMode === "plasma") return Kirigami.Theme.backgroundColor;
        if (_themePresets[themeMode]) return _themePresets[themeMode].bg;
        return Plasmoid.configuration.backgroundColor || "#0b0c10";
    }
    readonly property bool _isLightBg: Kirigami.ColorUtils.brightnessForColor(cBg) === Kirigami.ColorUtils.Light
    readonly property color cText: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, _wpTheme.chromatic ? 0.10 : 0.0, 0.96, 1.0);
        if (themeMode === "plasma") return Kirigami.Theme.textColor;
        if (_themePresets[themeMode]) return _themePresets[themeMode].text;
        return Plasmoid.configuration.textColor || "#f5f5f7";
    }
    readonly property color cSurface: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, Math.min(0.54, _wpTheme.bgSat * 1.06), _wpTheme.surfaceL, 1.0);
        if (themeMode === "plasma") {
            const alt = Kirigami.Theme.alternateBackgroundColor;
            return alt === cBg ? Qt.tint(cBg, Qt.rgba(cText.r, cText.g, cText.b, 0.05)) : alt;
        }
        if (_themePresets[themeMode]) return _themePresets[themeMode].surface;
        return Plasmoid.configuration.surfaceColor || "#17191f";
    }
    readonly property color cRaised: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, Math.min(0.58, _wpTheme.bgSat * 1.12), _wpTheme.raisedL, 1.0);
        if (_themePresets[themeMode]) return _themePresets[themeMode].raised;
        return _isLightBg ? Qt.tint(cSurface, Qt.rgba(0, 0, 0, 0.08))
                          : Qt.tint(cSurface, Qt.rgba(1, 1, 1, 0.08));
    }
    readonly property color cDim: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, _wpTheme.chromatic ? Math.min(0.22, _wpTheme.bgSat * 0.55) : 0.0, 0.82, 1.0);
        return _isLightBg ? Qt.rgba(cText.r, cText.g, cText.b, 0.74)
                          : Qt.tint(cText, Qt.rgba(cBg.r, cBg.g, cBg.b, 0.28));
    }
    readonly property color cMuted: {
        if (themeMode === "wallpaper") return Qt.hsla(_wpTheme.hue, _wpTheme.chromatic ? Math.min(0.18, _wpTheme.bgSat * 0.45) : 0.0, 0.69, 1.0);
        return _isLightBg ? Qt.rgba(cText.r, cText.g, cText.b, 0.56)
                          : Qt.tint(cText, Qt.rgba(cBg.r, cBg.g, cBg.b, 0.42));
    }
    readonly property color cAccent: {
        if (themeMode === "wallpaper") return _wpTheme.accent;
        if (Plasmoid.configuration.systemAccent || themeMode === "plasma") return Kirigami.Theme.highlightColor;
        if (_themePresets[themeMode]) return _themePresets[themeMode].accent;
        return Plasmoid.configuration.accentColor || "#c084fc";
    }
    readonly property color cPink: Plasmoid.configuration.musicAccentColor
    readonly property color cCyan: cAccent
    readonly property color cMic: Plasmoid.configuration.micAccentColor
    readonly property color cGood: _isLightBg ? "#15803d" : "#7edaa4"
    readonly property color cWarn: _isLightBg ? "#b45309" : "#f5c767"
    readonly property color cHot: _isLightBg ? "#be123c" : "#fb8092"
    readonly property string monoFont: Kirigami.Theme.fixedWidthFont.family
    readonly property bool rimGlowEnabled: Plasmoid.configuration.rimGlowEnabled
    readonly property real customBackgroundOpacity: Plasmoid.configuration.customBackgroundOpacity
    readonly property bool reducedMotion: Plasmoid.configuration.reducedMotion || Kirigami.Units.longDuration === 0
    readonly property bool artworkAccentEnabled: Plasmoid.configuration.artworkAccentEnabled
    readonly property bool compactLayout: Plasmoid.configuration.compactLayout
    readonly property int motionFast: reducedMotion ? 0 : Kirigami.Units.shortDuration
    readonly property int motionPanel: reducedMotion ? 0 : Kirigami.Units.longDuration
    readonly property int motionMorph: Math.round(motionPanel * 1.5)

    // ---------- Geometry (Configurable) (Fix BUG-032: Allow 0 value) ----------
    readonly property int notchW: Plasmoid.configuration.notchWidth !== undefined ? Plasmoid.configuration.notchWidth : 136
    readonly property int notchH: Plasmoid.configuration.notchHeight !== undefined ? Plasmoid.configuration.notchHeight : 32
    readonly property int cardW: Plasmoid.configuration.cardWidth !== undefined ? Plasmoid.configuration.cardWidth : 420
    readonly property int fillet: Plasmoid.configuration.filletRadius !== undefined ? Plasmoid.configuration.filletRadius : 10
    readonly property int notchCornerRadius: Plasmoid.configuration.notchCornerRadius !== undefined ? Plasmoid.configuration.notchCornerRadius : 14
    readonly property int cardCornerRadius: Plasmoid.configuration.cardCornerRadius !== undefined ? Plasmoid.configuration.cardCornerRadius : 26

    // ---------- Feature Switches ----------
    readonly property bool enableMedia: Plasmoid.configuration.enableMedia !== undefined ? Plasmoid.configuration.enableMedia : true
    readonly property bool enableMicrophone: Plasmoid.configuration.enableMicrophone !== undefined ? Plasmoid.configuration.enableMicrophone : true
    readonly property bool enableNotifications: Plasmoid.configuration.enableNotifications !== undefined ? Plasmoid.configuration.enableNotifications : true
    readonly property bool enableSystemMonitor: Plasmoid.configuration.enableSystemMonitor !== undefined ? Plasmoid.configuration.enableSystemMonitor : true
    readonly property bool enableAudio: Plasmoid.configuration.enableAudio !== undefined ? Plasmoid.configuration.enableAudio : true
    readonly property bool enableNetwork: Plasmoid.configuration.enableNetwork !== undefined ? Plasmoid.configuration.enableNetwork : true
    readonly property bool enableBluetooth: Plasmoid.configuration.enableBluetooth !== undefined ? Plasmoid.configuration.enableBluetooth : true
    readonly property bool enableBattery: Plasmoid.configuration.enableBattery !== undefined ? Plasmoid.configuration.enableBattery : true
    readonly property bool enableUsb: Plasmoid.configuration.enableUsb !== undefined ? Plasmoid.configuration.enableUsb : true
    readonly property bool enableClipboard: Plasmoid.configuration.enableClipboard !== undefined ? Plasmoid.configuration.enableClipboard : false
    readonly property bool enableWeather: Plasmoid.configuration.enableWeather !== undefined ? Plasmoid.configuration.enableWeather : true
    readonly property bool slideAwayEnabled: Plasmoid.configuration.slideAwayEnabled !== undefined ? Plasmoid.configuration.slideAwayEnabled : true

    // ---------- State (Delegated to specialized modules) ----------
    readonly property var micApps: micModule ? micModule.activeApps : []
    readonly property bool micActive: enableMicrophone && !!micModule && micModule.isMicInUse
    readonly property int hoverLevel: Plasmoid.configuration.hover
    property bool open: false
    property bool openedByCommand: false
    readonly property bool cardHovered: open && ((islandWidget && islandWidget.cardHovered) || hoverLevel === 2 || hoverLevel === 3)
    onOpenChanged: {
        if (!open) {
            openedByCommand = false;
            leaveCloseTimer.stop();
            if (backendBridge) {
                backendBridge.clearCachedClipboard();
            }
        } else {
            dwell.stop();
            if (themeMode === "wallpaper" && backendBridge && backendBridge.available) {
                backendBridge.loadState();
            }
            if (!cardHovered && !openedByCommand) {
                leaveCloseTimer.restart();
            } else {
                leaveCloseTimer.stop();
            }
        }
    }
    onCardHoveredChanged: {
        if (cardHovered) {
            leaveCloseTimer.stop();
        } else if (open && !openedByCommand) {
            leaveCloseTimer.restart();
        }
    }
    readonly property int activePage: islandWidget ? islandWidget.cardContent.currentCardIndex : 0
    readonly property bool wantStats: open && activePage === 0 && enableSystemMonitor
    readonly property bool gpuSleeping: hasGpu && sensors.gpuCandidates.length === 1 &&
        sensors.gpuCandidates[0] === sensors.gpuBase && !!backendBridge?.gpuSuspended
    readonly property string cpuThermalState: {
        if (v_cpuTemp === null || !backendBridge) return "";
        const h = backendBridge.thermal;
        if (h.critical != null && v_cpuTemp >= h.critical) return "Critical";
        if (h.high != null && v_cpuTemp >= h.high) return "Elevated";
        return h.high != null ? "Normal" : "";
    }

    // Media (MPRIS) delegated to MediaModule (BUG-021 fix: eliminate duplicate model & events)
    readonly property var player: mediaModule ? mediaModule.player : null
    readonly property bool playing: enableMedia && !!mediaModule && mediaModule.isPlaying
    readonly property string trackTitle: mediaModule ? mediaModule.trackTitle : ""
    readonly property string trackArtist: mediaModule ? mediaModule.trackArtist : ""

    // ---------- Hosting Applet (Invisible in panel) ----------
    preferredRepresentation: compactRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    compactRepresentation: Item {
        Layout.minimumWidth: 0; Layout.preferredWidth: 0; Layout.maximumWidth: 0
        Layout.minimumHeight: 0; Layout.preferredHeight: 0
    }
    fullRepresentation: Item {}
    toolTipMainText: overlayReady ? "" : "Virtual Notch overlay unavailable"
    toolTipSubText: ""

    // ---------- Hover Logic (KWin Script Bridge) ----------
    readonly property bool hidden: hoverLevel === 1 && !open
    Timer {
        id: leaveCloseTimer
        interval: 300
        onTriggered: if (root.open && !root.cardHovered && !root.openedByCommand) root.open = false
    }
    Timer {
        id: dwell
        interval: Plasmoid.configuration.dwellTimeMs || 600
        onTriggered: if (root.hoverLevel === 3) {
            root.openedByCommand = false;
            root.open = true;
        }
    }
    onHoverLevelChanged: {
        if (hoverLevel === 3) {
            if (!open) dwell.restart();
        } else {
            dwell.stop();
        }
    }

    Loader {
        id: sensorLoader
        active: root.wantStats
        Component.onCompleted: setSource(Qt.resolvedUrl("modules/SensorProvider.qml"),
                                         { settings: Plasmoid.configuration })
    }
    readonly property var sensors: sensorLoader.item
    readonly property bool hasGpu: !!sensors && sensors.gpuBase !== ""
    readonly property bool hasBattery: (!!sensors && sensors.batteryId !== "") ||
                                       (!!batteryModule && batteryModule.hasBattery)
    readonly property bool hasFan: !!sensors && sensors.fanId !== ""
    readonly property bool hasSsd: !!sensors && sensors.ssdId !== ""

    function sensorValue(key) {
        return sensors ? sensors.num(sensors[key]) : null;
    }
    readonly property var v_cpuTemp: sensorValue("cpuTemp")
    readonly property var v_cpuUse: sensorValue("cpuUse")
    readonly property var v_gpuTemp: sensorValue("gpuTemp")
    readonly property var v_gpuUse: sensorValue("gpuUse")
    readonly property var v_ramUsed: sensorValue("ramUsed")
    readonly property var v_ramPct: sensorValue("ramPct")
    readonly property var v_batPct: batteryModule && batteryModule.hasBattery && batteryModule.percent !== null
        ? batteryModule.percent : sensorValue("batPct")
    readonly property var v_fan: sensorValue("fan")
    readonly property var v_ssdTemp: sensorValue("ssdTemp")
    readonly property var v_uptime: sensorValue("uptime")

    // ---------- Weather (Open-Meteo with Exponential Backoff BUG-041) ----------
    readonly property string weatherCity: Plasmoid.configuration.weatherCity || ""
    property real wLat: NaN
    property real wLon: NaN
    property real weatherTemp: NaN
    property int weatherCode: -1
    property bool weatherDay: true
    readonly property bool weatherOk: enableWeather && weatherCity !== "" && !isNaN(weatherTemp)
    readonly property string weatherIcon: weatherIconFor(weatherCode, weatherDay)
    property int weatherRetryMs: 60000

    function weatherIconFor(c, day) {
        if (c < 0) return "";
        if (c === 0) return day ? "weather-clear" : "weather-clear-night";
        if (c === 1 || c === 2) return day ? "weather-few-clouds" : "weather-few-clouds-night";
        if (c === 3) return "weather-overcast";
        if (c === 45 || c === 48) return "weather-fog";
        if ((c >= 51 && c <= 57) || c === 61 || c === 80) return "weather-showers-scattered";
        if ((c >= 62 && c <= 67) || c === 81 || c === 82) return "weather-showers";
        if ((c >= 71 && c <= 77) || c === 85 || c === 86) return "weather-snow";
        if (c >= 95) return "weather-storm";
        return "weather-clouds";
    }
    property var weatherRequest: null

    function getJson(url, accept) {
        const request = new XMLHttpRequest();
        weatherRequest = request;
        const requestedCity = weatherCity;
        request.onreadystatechange = function() {
            if (request.readyState !== XMLHttpRequest.DONE || weatherRequest !== request) return;
            weatherRequest = null;
            weatherDeadline.stop();
            let data = null;
            if (request.status === 200) {
                try { data = JSON.parse(request.responseText); } catch (error) {}
            }
            if (requestedCity !== weatherCity || !enableWeather) return;
            if (!data || !accept(data)) scheduleWeatherRetry();
        };
        request.open("GET", url);
        weatherDeadline.restart();
        request.send();
    }

    function cancelWeatherRequest() {
        if (!weatherRequest) return;
        const request = weatherRequest;
        weatherRequest = null;
        weatherDeadline.stop();
        request.abort();
    }

    function resetWeather() {
        cancelWeatherRequest();
        weatherRetry.stop();
        wLat = NaN;
        wLon = NaN;
        weatherTemp = NaN;
        weatherCode = -1;
        weatherRetryMs = 60000;
        Qt.callLater(refreshWeather);
    }

    function scheduleWeatherRetry() {
        if (!enableWeather || weatherCity === "") return;
        weatherRetry.interval = weatherRetryMs;
        weatherRetryMs = Math.min(weatherRetryMs * 2, 900000);
        weatherRetry.restart();
    }

    function refreshWeather() {
        if (!enableWeather || weatherCity === "" || weatherRequest) return;
        if (isNaN(wLat)) {
            getJson("https://geocoding-api.open-meteo.com/v1/search?count=1&name=" + encodeURIComponent(weatherCity), function(data) {
                const result = data.results && data.results[0];
                if (!result || !Number.isFinite(result.latitude) || !Number.isFinite(result.longitude) ||
                    Math.abs(result.latitude) > 90 || Math.abs(result.longitude) > 180) return false;
                wLat = result.latitude;
                wLon = result.longitude;
                refreshWeather();
                return true;
            });
            return;
        }
        getJson("https://api.open-meteo.com/v1/forecast?current=temperature_2m,weather_code,is_day&latitude=" + wLat + "&longitude=" + wLon, function(data) {
            const current = data.current;
            if (!current || !Number.isFinite(current.temperature_2m) || !Number.isInteger(current.weather_code)) return false;
            weatherTemp = current.temperature_2m;
            weatherCode = current.weather_code;
            weatherDay = current.is_day === 1;
            weatherRetryMs = 60000;
            weatherRetry.stop();
            return true;
        });
    }

    onWeatherCityChanged: Qt.callLater(resetWeather)
    onEnableWeatherChanged: Qt.callLater(resetWeather)
    Timer {
        interval: 15 * 60 * 1000
        repeat: true
        triggeredOnStart: true
        running: root.enableWeather && root.weatherCity !== ""
        onTriggered: Qt.callLater(root.refreshWeather)
    }
    Timer { id: weatherRetry; onTriggered: root.refreshWeather() }
    Timer {
        id: weatherDeadline
        interval: 15000
        onTriggered: {
            root.cancelWeatherRequest();
            root.scheduleWeatherRetry();
        }
    }

    function tempColor(t) { return t === null ? cMuted : cAccent; }
    function loadColor(p) { return (p !== null && p >= 85) ? cHot : (p !== null && p >= 60) ? cWarn : cAccent; }

    // =====================================================================
    //  LayerShell Overlay Window
    // =====================================================================
    readonly property int configActiveTab: Plasmoid.configuration.activeTab !== undefined ? Plasmoid.configuration.activeTab : -1
    onConfigActiveTabChanged: {
        if (configActiveTab >= 0 && configActiveTab < 4 && islandWidget && islandWidget.cardContent) {
            islandWidget.cardContent.currentCardIndex = configActiveTab;
        }
    }
    readonly property string configToggleCommand: Plasmoid.configuration.toggleCommand || ""
    property bool _toggleReady: false
    Component.onCompleted: Qt.callLater(function() { _toggleReady = true; })
    onConfigToggleCommandChanged: {
        if (!_toggleReady || !configToggleCommand) return;
        const parts = configToggleCommand.split(":");
        const tabIdx = parseInt(parts[0], 10);
        if (!Number.isInteger(tabIdx) || tabIdx < 0 || tabIdx > 3 || !islandWidget || !islandWidget.cardContent) return;
        if (root.open && root.activePage === tabIdx) {
            root.open = false;
        } else {
            islandWidget.cardContent.currentCardIndex = tabIdx;
            root.openedByCommand = true;
            root.open = true;
        }
    }

    readonly property var islandWidget: overlayLoader.item ? overlayLoader.item.island : null
    readonly property var containmentScreen: {
        const geometry = root.screenGeometry;
        const screens = Qt.application.screens;
        if (screens.length === 1) return screens[0];
        return Array.from(screens).find(screen =>
            screen.virtualX === geometry.x && screen.virtualY === geometry.y &&
            Math.abs(screen.width - geometry.width) <= 1 &&
            Math.abs(screen.height - geometry.height) <= 1) || null;
    }
    readonly property bool overlayReady: overlayLoader.status === Loader.Ready && !!containmentScreen

    Loader {
        id: overlayLoader
        active: Plasmoid.configuration.overlayEnabled !== false && Qt.platform.pluginName.indexOf("wayland") === 0
        Component.onCompleted: setSource(Qt.resolvedUrl("platform/WaylandOverlay.qml"), { host: root })
    }

    Image {
        id: wallpaperSampler
        anchors.top: parent.top
        anchors.left: parent.left
        width: 64
        height: 64
        visible: true
        opacity: 0
        asynchronous: true
        cache: false
        sourceSize: Qt.size(64, 64)
        Accessible.ignored: true
        source: (root.themeMode === "wallpaper" && root.backendBridge && root.backendBridge.currentWallpaper)
                ? root.wallpaperUrl(root.backendBridge.currentWallpaper)
                : ""
    }
    Kirigami.ImageColors {
        id: wallpaperColors
        source: (root.themeMode === "wallpaper" && wallpaperSampler.status === Image.Ready) ? wallpaperSampler : null
    }
}
