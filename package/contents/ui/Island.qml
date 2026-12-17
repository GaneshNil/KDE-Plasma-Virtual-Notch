import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: island
    required property var n
    property alias cardContent: card
    readonly property bool cardHovered: isExpanded && (cardHover.hovered || card.menuOpen)
    Accessible.role: Accessible.Pane
    Accessible.name: "Dynamic Island" + (contextText ? ": " + contextText : "")
    readonly property bool isExpanded: n.open
    readonly property bool isActivity: !isExpanded && !!n.eventQueue && n.eventQueue.hasActiveEvent
    readonly property bool isCompact: !isExpanded && !isActivity
    readonly property bool shouldHide: n.slideAwayEnabled && n.hidden && !isExpanded
    readonly property string mode: isActivity ? n.eventQueue.activeModuleId :
        n.micActive ? "microphone" : n.playing ? "media" : n.weatherOk && n.enableWeather ? "weather" : "idle"
    readonly property bool isNotificationBanner: isActivity && mode === "notifications"
    readonly property var icons: ({
        media: "media-playback-start-symbolic", microphone: "audio-input-microphone-symbolic",
        volume: "audio-volume-high-symbolic", brightness: "display-brightness-symbolic",
        bluetooth: "preferences-system-bluetooth-symbolic", battery: "battery-symbolic",
        network: "network-wireless-symbolic", notifications: "mail-unread-symbolic",
        wallpaper: "preferences-desktop-wallpaper-symbolic"
    })
    readonly property var activeMeta: (isActivity && n.eventQueue && n.eventQueue.activeMeta) ? n.eventQueue.activeMeta : null
    readonly property string notifTitle: (activeMeta && activeMeta.title) ? activeMeta.title : contextText
    readonly property string notifBody: (activeMeta && activeMeta.body) ? activeMeta.body : ""
    readonly property string notifApp: (activeMeta && activeMeta.app && activeMeta.app !== notifTitle) ? activeMeta.app : ""
    readonly property string notifStamp: (notifApp ? notifApp + " · " : "") + Qt.formatTime(clock.now, Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property string contextText: isActivity ? n.eventQueue.activeReason :
        mode === "microphone" ? (n.micApps.join(", ") || "Microphone active") :
        mode === "media" ? (n.trackTitle || "Playing") :
        mode === "weather" ? Math.round(n.weatherTemp) + "°" : ""
    readonly property color accent: isActivity ? n.eventQueue.activeAccentColor :
        mode === "microphone" ? n.cMic : mode === "media" ? n.cPink : n.cAccent
    readonly property real screenLimit: Math.max(1, Screen.width - 2 * n.fillet - 8)
    TextMetrics { id: notifTitleMetrics; font.pixelSize: 13; font.weight: Font.DemiBold; text: island.notifTitle }
    TextMetrics { id: notifBodyMetrics; font.pixelSize: 12; text: island.notifBody }
    TextMetrics { id: notifStampMetrics; font.family: island.n.monoFont; font.pixelSize: 11; text: island.notifStamp }
    readonly property int notifTargetWidth: Math.min(screenLimit, Math.max(
        Math.max(280, n.notchW + 100),
        Math.min(Math.max(n.cardW + 100, 520), Math.ceil(Math.max(
            notifTitleMetrics.width + notifStampMetrics.width + 92,
            notifBodyMetrics.width + 76
        )))
    ))
    readonly property int panelWidth: Math.min(screenLimit, Math.max(300, n.cardW +
        [0, 32, 80, 128][card.currentCardIndex]))
    readonly property int targetWidth: isExpanded ? panelWidth :
        isNotificationBanner ? notifTargetWidth :
        Math.min(screenLimit, contextText.length ? Math.max(n.notchW, Math.min(n.cardW, compact.implicitWidth + 32)) : n.notchW)
    readonly property int targetHeight: isExpanded ? card.implicitHeight :
        isNotificationBanner ? Math.max(n.notchH + 18, notifBanner.implicitHeight + 18) :
        n.notchH + (isActivity ? 8 : 0)
    readonly property real corner: Math.min(isExpanded ? n.cardCornerRadius : isNotificationBanner ? Math.min(n.cardCornerRadius, 22) : n.notchCornerRadius, height / 2, width / 2)
    property bool tabMorphActive: false
    onIsExpandedChanged: if (!isExpanded) tabMorphActive = false
    onWidthChanged: if (isExpanded && !tabMorphActive && width >= Math.min(panelWidth, 380)) tabMorphActive = true
    width: targetWidth
    height: targetHeight
    y: shouldHide ? -height - 2 : 0
    Behavior on width { NumberAnimation { duration: island.n.motionMorph; easing.type: Easing.OutCubic } }
    Behavior on height { NumberAnimation { duration: island.n.motionMorph; easing.type: Easing.OutCubic } }
    Behavior on y { NumberAnimation { duration: island.n.motionPanel; easing.type: Easing.OutCubic } }

    property real mediaPulse: 0.32
    SequentialAnimation on mediaPulse {
        running: island.mode === "media" && !island.isExpanded && !island.shouldHide && !island.n.reducedMotion && island.visible
        loops: Animation.Infinite
        onRunningChanged: if (!running) island.mediaPulse = 0.32
        NumberAnimation { from: 0.24; to: 0.62; duration: 950; easing.type: Easing.InOutSine }
        NumberAnimation { from: 0.62; to: 0.24; duration: 950; easing.type: Easing.InOutSine }
    }

    Shape {
        id: shell
        readonly property real f: Math.min(island.n.fillet, island.height / 2)
        x: -f
        width: parent.width + 2 * f
        height: parent.height + 1
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            fillColor: Qt.rgba(island.n.cBg.r, island.n.cBg.g, island.n.cBg.b, island.n.customBackgroundOpacity)
            strokeWidth: island.n.rimGlowEnabled ? 1 : -1
            strokeColor: Qt.rgba(island.accent.r, island.accent.g, island.accent.b,
                                 island.isActivity || island.n.micActive ? 0.50 :
                                 island.mode === "media" && !island.isExpanded ? island.mediaPulse : 0.16)
            startX: 0; startY: -1
            PathQuad { controlX: shell.f; controlY: 0; x: shell.f; y: shell.f }
            PathLine { x: shell.f; y: island.height - island.corner }
            PathQuad { controlX: shell.f; controlY: island.height; x: shell.f + island.corner; y: island.height }
            PathLine { x: shell.width - shell.f - island.corner; y: island.height }
            PathQuad { controlX: shell.width - shell.f; controlY: island.height; x: shell.width - shell.f; y: island.height - island.corner }
            PathLine { x: shell.width - shell.f; y: shell.f }
            PathQuad { controlX: shell.width - shell.f; controlY: 0; x: shell.width; y: -1 }
        }
    }

    Item {
        anchors.fill: parent
        clip: true
        RowLayout {
            id: compact
            anchors.centerIn: parent
            width: Math.min(implicitWidth, Math.max(1, parent.width - 32))
            spacing: 10
            visible: opacity > 0
            opacity: (!island.isExpanded && !island.isNotificationBanner) ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: island.n.motionFast; easing.type: Easing.OutCubic } }
            Text {
                text: Qt.formatTime(clock.now, Qt.locale().timeFormat(Locale.ShortFormat))
                color: island.n.cText
                font.family: island.n.monoFont
                font.pixelSize: 14
                font.weight: Font.DemiBold
            }
            Rectangle {
                visible: island.contextText.length > 0
                implicitWidth: 1; implicitHeight: 14
                color: island.n.cMuted; opacity: 0.55
                Accessible.ignored: true
            }
            Equalizer {
                id: compactEq
                visible: island.contextText.length > 0 && (island.mode === "media" || (island.n.playing && island.n.eventQueue && island.n.eventQueue.activeModuleId === "media")) && !n.reducedMotion
                active: visible && !island.isExpanded && !island.shouldHide && island.visible
                Layout.preferredWidth: implicitWidth
                Layout.preferredHeight: 14
                Layout.alignment: Qt.AlignVCenter
                n: island.n
                accentColor: island.accent
                bars: 4
            }
            Kirigami.Icon {
                visible: island.contextText.length > 0 && !compactEq.visible
                Layout.preferredWidth: 16; Layout.preferredHeight: 16
                source: island.mode === "weather" ? island.n.weatherIcon : island.icons[island.mode] || "dialog-information-symbolic"
                color: island.accent; isMask: true
            }
            Text {
                visible: island.contextText.length > 0
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                text: island.contextText
                textFormat: Text.PlainText
                color: island.n.cText
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
        RowLayout {
            id: notifBanner
            anchors.centerIn: parent
            width: Math.max(180, island.notifTargetWidth - 28)
            spacing: 10
            visible: opacity > 0
            opacity: (!island.isExpanded && island.isNotificationBanner) ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: island.n.motionFast; easing.type: Easing.OutCubic } }
            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                Layout.alignment: island.notifBody.length > 0 ? Qt.AlignTop : Qt.AlignVCenter
                radius: 15
                color: Qt.rgba(island.accent.r, island.accent.g, island.accent.b, 0.16)
                Kirigami.Icon {
                    anchors.centerIn: parent
                    width: 16; height: 16
                    source: island.icons.notifications
                    color: island.accent; isMask: true
                }
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 2
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: island.notifTitle
                        textFormat: Text.PlainText
                        color: island.n.cText
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Text {
                        text: island.notifStamp
                        textFormat: Text.PlainText
                        color: island.n.cDim
                        font.family: island.n.monoFont
                        font.pixelSize: 11
                    }
                }
                Text {
                    visible: island.notifBody.length > 0
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: island.notifBody
                    textFormat: Text.PlainText
                    color: island.n.cDim
                    font.pixelSize: 12
                    lineHeight: 1.25
                    wrapMode: Text.Wrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                }
            }
        }
        StatsCard {
            id: card
            n: island.n
            targetContentWidth: island.panelWidth
            width: island.tabMorphActive ? Math.max(300, island.width) : island.panelWidth
            anchors.horizontalCenter: parent.horizontalCenter
            height: island.tabMorphActive ? Math.max(160, island.height) : implicitHeight
            enabled: island.isExpanded
            opacity: island.isExpanded ? 1 : 0
            visible: island.isExpanded || opacity > 0
            Behavior on opacity { NumberAnimation { duration: island.n.motionPanel; easing.type: Easing.OutCubic } }
            HoverHandler {
                id: cardHover
                enabled: island.isExpanded
            }
        }
    }
    Timer {
        id: clock
        property date now: new Date()
        interval: Math.max(100, 60000 - (now.getSeconds() * 1000 + now.getMilliseconds()))
        running: !island.shouldHide && !island.isExpanded && island.visible
        repeat: true
        onRunningChanged: if (running) now = new Date()
        onTriggered: now = new Date()
    }
}
