pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Effects
import org.kde.layershell as LayerShell

Window {
    id: overlay
    property var host
    property string oldWallpaperUrl: ""
    property string newWallpaperUrl: ""
    property string currentType: "dissolve"
    property bool isRunning: false
    property var finishCallback: null
    property real progress: 0
    readonly property int transitionDuration: host ? (host.reducedMotion ? 0 : Math.max(250, host.wallpaperTransitionDurationMs || 900)) : 900

    flags: Qt.FramelessWindowHint | Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput
    color: "transparent"
    visible: isRunning && incoming.status === Image.Ready && outgoing.status === Image.Ready
    LayerShell.Window.layer: LayerShell.Window.LayerBottom
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop | LayerShell.Window.AnchorBottom |
                               LayerShell.Window.AnchorLeft | LayerShell.Window.AnchorRight
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.scope: "virtualnotch-wallpaper-transition"

    Component.onCompleted: {
        const layer = LayerShell.Window;
        if (layer.activateOnShow !== undefined) layer.activateOnShow = false;
    }

    function startTransition(oldPath, newPath, type, onReady) {
        release.stop();
        animation.stop();
        progress = 0;
        currentType = type;
        finishCallback = onReady;
        oldWallpaperUrl = host.wallpaperUrl(oldPath);
        newWallpaperUrl = host.wallpaperUrl(newPath);
        isRunning = true;
        preloadTimeout.restart();
        checkImages();
    }
    function checkImages() {
        if (!isRunning || !finishCallback || animation.running) return;
        if (incoming.status === Image.Error || outgoing.status === Image.Error) finishTransition();
        else if (incoming.status === Image.Ready && outgoing.status === Image.Ready) {
            preloadTimeout.stop();
            animation.start();
        }
    }
    function finishTransition() {
        preloadTimeout.stop();
        const apply = finishCallback;
        finishCallback = null;
        if (apply) apply();
    }
    function markWallpaperApplied() {
        if (isRunning) release.restart();
    }
    Timer { id: preloadTimeout; interval: 2500; onTriggered: overlay.finishTransition() }
    Timer {
        id: release
        interval: 420
        onTriggered: {
            overlay.isRunning = false;
            overlay.oldWallpaperUrl = "";
            overlay.newWallpaperUrl = "";
        }
    }
    NumberAnimation {
        id: animation
        target: overlay; property: "progress"
        from: 0; to: 1
        duration: overlay.transitionDuration
        easing.type: overlay.currentType === "dissolve" ? Easing.InOutCubic : Easing.InOutQuart
        onFinished: overlay.finishTransition()
    }
    Image {
        id: outgoing
        width: parent.width; height: parent.height
        source: overlay.oldWallpaperUrl
        sourceSize.width: Math.max(1, Screen.width * Screen.devicePixelRatio)
        asynchronous: true; cache: false; smooth: true
        fillMode: Image.PreserveAspectCrop
        x: overlay.currentType === "parallax" ? -width * 0.24 * overlay.progress :
           overlay.currentType === "slide" ? -width * 0.30 * overlay.progress : 0
        scale: overlay.currentType === "circle" ? 1 + 0.025 * overlay.progress :
               overlay.currentType === "zoom" ? 1 - 0.04 * overlay.progress :
               overlay.currentType === "parallax" || overlay.currentType === "dissolve" ? 1 - 0.015 * overlay.progress : 1
        opacity: overlay.currentType === "zoom" ? 1 - 0.55 * overlay.progress :
                 overlay.currentType === "slide" ? 1 - 0.35 * overlay.progress :
                 overlay.currentType === "circle" || overlay.currentType === "parallax" ? 1 - 0.25 * overlay.progress : 1
        onStatusChanged: Qt.callLater(overlay.checkImages)
    }
    Image {
        id: incoming
        width: parent.width; height: parent.height
        source: overlay.newWallpaperUrl
        sourceSize.width: outgoing.sourceSize.width
        asynchronous: true; cache: false; smooth: true
        fillMode: Image.PreserveAspectCrop
        onStatusChanged: Qt.callLater(overlay.checkImages)
        x: overlay.currentType === "slide" || overlay.currentType === "parallax" ? width * (1 - overlay.progress) : 0
        opacity: overlay.currentType === "dissolve" || overlay.currentType === "zoom" ? overlay.progress : 1
        scale: overlay.currentType === "zoom" ? 1 + 0.08 * (1 - overlay.progress) :
               overlay.currentType === "circle" ? 1 + 0.04 * (1 - overlay.progress) :
               overlay.currentType === "dissolve" ? 1 + 0.025 * (1 - overlay.progress) : 1
        layer.enabled: overlay.isRunning && overlay.currentType === "circle"
        layer.effect: MultiEffect { maskEnabled: true; maskSource: aperture }
    }
    Item {
        id: aperture
        anchors.fill: parent
        visible: false
        layer.enabled: incoming.layer.enabled
        readonly property real featherRadius: Math.max(1, Math.hypot(width, height) * 0.60 * overlay.progress)
        Shape {
            anchors.fill: parent
            ShapePath {
                strokeWidth: -1
                fillGradient: RadialGradient {
                    centerX: aperture.width / 2
                    centerY: aperture.height / 2
                    focalX: aperture.width / 2
                    focalY: aperture.height / 2
                    centerRadius: aperture.featherRadius
                    GradientStop { position: 0.0; color: "#ffffffff" }
                    GradientStop { position: 0.84; color: "#ffffffff" }
                    GradientStop { position: 1.0; color: "#00ffffff" }
                }
                startX: 0; startY: 0
                PathLine { x: aperture.width; y: 0 }
                PathLine { x: aperture.width; y: aperture.height }
                PathLine { x: 0; y: aperture.height }
                PathLine { x: 0; y: 0 }
            }
        }
    }
}
