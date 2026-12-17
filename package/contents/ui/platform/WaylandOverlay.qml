import QtQuick
import QtQuick.Window
import org.kde.layershell as LayerShell
import ".."
import "../components" as Components

Window {
    id: overlay
    required property var host
    property alias island: islandWidget
    property alias transition: wallpaperTransition
    property bool initialized: false
    property bool reattaching: false

    screen: host.containmentScreen
    x: host.containmentScreen ? host.containmentScreen.virtualX : 0
    y: host.containmentScreen ? host.containmentScreen.virtualY : 0
    transientParent: null
    title: "Virtual Notch Capsule"
    readonly property int neededWidth: Math.ceil(Math.max(islandWidget.width, islandWidget.targetWidth)) + 2 * host.fillet + 2
    readonly property int neededHeight: Math.ceil(Math.max(islandWidget.height, islandWidget.targetHeight)) + 2
    property int settledWidth: neededWidth
    property int settledHeight: neededHeight
    onNeededWidthChanged: {
        if (neededWidth > settledWidth) settledWidth = neededWidth;
        if (neededWidth !== settledWidth) shrinkWindowTimer.restart();
    }
    onNeededHeightChanged: {
        if (neededHeight > settledHeight) settledHeight = neededHeight;
        if (neededHeight !== settledHeight) shrinkWindowTimer.restart();
    }
    Timer {
        id: shrinkWindowTimer
        interval: Math.max(80, overlay.host.motionMorph + 60)
        onTriggered: {
            overlay.settledWidth = overlay.neededWidth;
            overlay.settledHeight = overlay.neededHeight;
        }
    }
    width: settledWidth
    height: settledHeight
    color: "transparent"
    flags: Qt.FramelessWindowHint | (host.open ? 0 : Qt.WindowDoesNotAcceptFocus | Qt.WindowTransparentForInput)
    visible: initialized && !!host.containmentScreen && !reattaching

    LayerShell.Window.layer: LayerShell.Window.LayerTop
    LayerShell.Window.anchors: LayerShell.Window.AnchorTop
    LayerShell.Window.exclusionZone: -1
    LayerShell.Window.keyboardInteractivity: host.open ? LayerShell.Window.KeyboardInteractivityOnDemand : LayerShell.Window.KeyboardInteractivityNone
    LayerShell.Window.scope: "virtual-notch"

    Component.onCompleted: {
        const layer = LayerShell.Window;
        if (layer.activateOnShow !== undefined) layer.activateOnShow = false;
        initialized = true;
    }

    onScreenChanged: if (initialized) reattach.restart()
    Timer {
        id: reattach
        interval: 100
        onTriggered: {
            overlay.reattaching = true;
            Qt.callLater(function() { overlay.reattaching = false; });
        }
    }

    Island {
        id: islandWidget
        n: overlay.host
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Components.WallpaperTransition {
        id: wallpaperTransition
        host: overlay.host
        screen: overlay.screen
        x: overlay.x
        y: overlay.y
        transientParent: null
    }
}
