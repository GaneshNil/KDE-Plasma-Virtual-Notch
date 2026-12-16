import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Dialogs as Dialogs
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Kirigami.FormLayout {
    id: page

    property string cfg_themeMode: "custom"
    property alias cfg_backgroundColor: bgColorField.text
    property alias cfg_surfaceColor: surfaceColorField.text
    property alias cfg_textColor: textColorField.text
    property alias cfg_accentColor: accentColorField.text
    property alias cfg_musicAccentColor: musicAccentColorField.text
    property alias cfg_micAccentColor: micAccentColorField.text
    property alias cfg_rimGlowEnabled: rimGlowCheck.checked
    property alias cfg_customBackgroundOpacity: opacitySlider.value

    property alias cfg_reducedMotion: reducedMotionCheck.checked
    property alias cfg_systemAccent: systemAccentCheck.checked
    property alias cfg_artworkAccentEnabled: artworkAccentEnabledCheck.checked
    property alias cfg_compactLayout: compactLayoutCheck.checked
    property string cfg_wallpaperTransition: "circle"
    property alias cfg_wallpaperTransitionDurationMs: wallpaperSpeedSlider.value

    readonly property var presets: ({
        obsidian: { bg: "#0b0c10", surface: "#17191f", text: "#f5f5f7", accent: "#c084fc" },
        midnight: { bg: "#090e1a", surface: "#121b2f", text: "#f1f5f9", accent: "#60a5fa" },
        graphite: { bg: "#121110", surface: "#1e1c1a", text: "#f5f2ed", accent: "#f59e0b" },
        emerald:  { bg: "#091210", surface: "#111f1b", text: "#f0fdf4", accent: "#34d399" }
    })

    readonly property var themeChoices: [
        { value: "wallpaper", label: "Match Applied Wallpaper" },
        { value: "plasma",    label: "KDE Plasma Native" },
        { value: "obsidian",  label: "Obsidian Dark" },
        { value: "midnight",  label: "Midnight Sapphire" },
        { value: "graphite",  label: "Warm Graphite" },
        { value: "emerald",   label: "Emerald Slate" },
        { value: "custom",    label: "Custom Palette" }
    ]

    function syncCombo() {
        const idx = themeModeCombo.indexOfValue(cfg_themeMode)
        if (idx >= 0 && themeModeCombo.currentIndex !== idx) themeModeCombo.currentIndex = idx
    }
    onCfg_themeModeChanged: syncCombo()
    Component.onCompleted: syncCombo()

    function previewColor(kind) {
        if (cfg_themeMode === "plasma") {
            if (kind === "bg") return Kirigami.Theme.backgroundColor
            if (kind === "surface") return Kirigami.Theme.alternateBackgroundColor
            if (kind === "text") return Kirigami.Theme.textColor
            return Kirigami.Theme.highlightColor
        }
        const p = presets[cfg_themeMode]
        if (p) return (kind === "accent" && systemAccentCheck.checked) ? Kirigami.Theme.highlightColor : p[kind]
        if (kind === "bg") return bgColorField.validHex ? bgColorField.text : "#0b0c10"
        if (kind === "surface") return surfaceColorField.validHex ? surfaceColorField.text : "#17191f"
        if (kind === "text") return textColorField.validHex ? textColorField.text : "#f5f5f7"
        return systemAccentCheck.checked ? Kirigami.Theme.highlightColor : (accentColorField.validHex ? accentColorField.text : "#c084fc")
    }

    component ColorHexRow: RowLayout {
        id: hexRow
        property alias text: field.text
        property alias placeholderText: field.placeholderText
        property string dialogTitle: "Choose Color"
        property bool inputEnabled: true
        readonly property bool validHex: /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/.test(field.text)
        readonly property color effectiveColor: validHex ? field.text : (field.placeholderText || "#0b0c10")
        spacing: Kirigami.Units.smallSpacing

        QQC2.AbstractButton {
            id: colorButton
            implicitWidth: 28
            implicitHeight: 28
            enabled: hexRow.inputEnabled
            hoverEnabled: true
            Accessible.name: hexRow.dialogTitle
            QQC2.ToolTip.visible: hovered && enabled
            QQC2.ToolTip.text: "Pick color"
            onClicked: {
                colorPicker.selectedColor = hexRow.effectiveColor
                colorPicker.title = hexRow.dialogTitle
                colorPicker.open()
            }
            contentItem: Rectangle {
                radius: 6
                color: hexRow.effectiveColor
                border.width: colorButton.hovered ? 2 : 1
                border.color: colorButton.hovered ? Kirigami.Theme.highlightColor : Kirigami.Theme.disabledTextColor
                opacity: hexRow.inputEnabled ? 1.0 : 0.45
            }
            Dialogs.ColorDialog {
                id: colorPicker
                onAccepted: {
                    const s = selectedColor.toString()
                    hexRow.text = (s.length === 9 && s.startsWith("#")) ? ("#" + s.slice(3)) : s.slice(0, 7)
                }
            }
        }
        QQC2.TextField {
            id: field
            Layout.fillWidth: true
            enabled: hexRow.inputEnabled
            validator: RegularExpressionValidator { regularExpression: /^#[0-9A-Fa-f]{6}([0-9A-Fa-f]{2})?$/ }
        }
    }

    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Theme & Adaptive Colors" }

    QQC2.ComboBox {
        id: themeModeCombo
        Kirigami.FormData.label: "Theme:"
        Layout.fillWidth: true
        textRole: "label"
        valueRole: "value"
        model: page.themeChoices
        onActivated: page.cfg_themeMode = currentValue
    }

    QQC2.Label {
        Layout.fillWidth: true
        wrapMode: Text.WordWrap
        opacity: 0.78
        font: Kirigami.Theme.smallFont
        visible: page.cfg_themeMode === "wallpaper" || page.cfg_themeMode === "plasma"
        text: page.cfg_themeMode === "wallpaper"
              ? "Automatically extracts dominant and highlight colors from your active desktop wallpaper with high-contrast dark surfaces."
              : "Adapts background, surface cards, text, and accent directly from your active KDE Plasma / MaterialYou color scheme."
    }

    Rectangle {
        Kirigami.FormData.label: "Preview:"
        visible: page.cfg_themeMode !== "wallpaper"
        implicitWidth: 280
        implicitHeight: 46
        radius: 14
        color: page.previewColor("bg")
        border.width: 1
        border.color: Qt.rgba(page.previewColor("accent").r, page.previewColor("accent").g, page.previewColor("accent").b, 0.55)
        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 9
                color: page.previewColor("surface")
                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    QQC2.Label {
                        text: "Dynamic Island"
                        color: page.previewColor("text")
                        font.weight: Font.DemiBold
                        Layout.fillWidth: true
                    }
                    Rectangle {
                        implicitWidth: 46
                        implicitHeight: 18
                        radius: 9
                        color: page.previewColor("accent")
                    }
                }
            }
        }
    }

    QQC2.CheckBox {
        id: systemAccentCheck
        Kirigami.FormData.label: "System accent:"
        text: "Follow KDE Plasma accent color"
        enabled: page.cfg_themeMode !== "plasma" && page.cfg_themeMode !== "wallpaper"
    }
    QQC2.CheckBox { id: artworkAccentEnabledCheck; Kirigami.FormData.label: "Media:"; text: "Use album artwork colors in Media" }

    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Layout & Effects" }

    QQC2.CheckBox { id: reducedMotionCheck; Kirigami.FormData.label: "Motion:"; text: "Reduce motion" }

    QQC2.ComboBox {
        id: wallpaperTransitionCombo
        Kirigami.FormData.label: "Wallpaper transition:"
        enabled: !reducedMotionCheck.checked
        model: [
            { value: "circle",   label: "Iris Reveal (Circle)" },
            { value: "slide",    label: "Smooth Slide" },
            { value: "dissolve", label: "Cross Dissolve" },
            { value: "parallax", label: "Parallax Glide" },
            { value: "zoom",     label: "Depth Zoom" },
            { value: "random",   label: "Random Effect" },
            { value: "none",     label: "Instant (None)" }
        ]
        textRole: "label"
        valueRole: "value"
        currentIndex: {
            for (let i = 0; i < model.length; i++) {
                if (model[i].value === page.cfg_wallpaperTransition) return i
            }
            return 0
        }
        onActivated: page.cfg_wallpaperTransition = model[currentIndex].value
    }

    RowLayout {
        Kirigami.FormData.label: "Transition speed:"
        enabled: !reducedMotionCheck.checked && page.cfg_wallpaperTransition !== "none"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: wallpaperSpeedSlider
            Layout.fillWidth: true
            from: 350; to: 2200; stepSize: 50
            value: 900
            Accessible.name: "Wallpaper transition duration in milliseconds"
        }
        QQC2.Label {
            readonly property int ms: Math.round(wallpaperSpeedSlider.value)
            readonly property string tier: ms <= 550 ? "Fast" : ms <= 1150 ? "Smooth" : "Cinematic"
            text: ms + " ms · " + tier
            Layout.minimumWidth: 112
            horizontalAlignment: Text.AlignRight
        }
    }

    QQC2.CheckBox { id: compactLayoutCheck; Kirigami.FormData.label: "Density:"; text: "Use compact panel spacing" }
    QQC2.CheckBox {
        id: rimGlowCheck
        Kirigami.FormData.label: "Capsule edge:"
        text: "Show a subtle activity outline"
    }

    RowLayout {
        Kirigami.FormData.label: "Background Opacity:"
        spacing: Kirigami.Units.smallSpacing
        QQC2.Slider {
            id: opacitySlider
            Layout.fillWidth: true
            from: 0.2; to: 1.0; stepSize: 0.05
            Accessible.name: "Background opacity"
        }
        QQC2.Label {
            text: Math.round(opacitySlider.value * 100) + "%"
            Layout.minimumWidth: 40
            horizontalAlignment: Text.AlignRight
        }
    }

    Kirigami.Separator { Kirigami.FormData.isSection: true; Kirigami.FormData.label: "Custom Color Palette" }

    RowLayout {
        visible: page.cfg_themeMode !== "custom"
        Kirigami.FormData.label: ""
        QQC2.Button {
            text: page.presets[page.cfg_themeMode] ? "Copy Preset to Custom Colors" : "Switch to Custom Colors"
            onClicked: {
                const p = page.presets[page.cfg_themeMode]
                if (p) {
                    bgColorField.text = p.bg
                    surfaceColorField.text = p.surface
                    textColorField.text = p.text
                    accentColorField.text = p.accent
                }
                page.cfg_themeMode = "custom"
            }
        }
    }

    ColorHexRow {
        id: bgColorField
        Kirigami.FormData.label: "Background Color:"
        dialogTitle: "Choose Background Color"
        placeholderText: "#0b0c10"
        inputEnabled: page.cfg_themeMode === "custom"
    }

    ColorHexRow {
        id: surfaceColorField
        Kirigami.FormData.label: "Card Surface Color:"
        dialogTitle: "Choose Card Surface Color"
        placeholderText: "#17191f"
        inputEnabled: page.cfg_themeMode === "custom"
    }

    ColorHexRow {
        id: textColorField
        Kirigami.FormData.label: "Primary Text Color:"
        dialogTitle: "Choose Text Color"
        placeholderText: "#f5f5f7"
        inputEnabled: page.cfg_themeMode === "custom"
    }

    ColorHexRow {
        id: accentColorField
        Kirigami.FormData.label: "Accent Color (Idle):"
        dialogTitle: "Choose Accent Color"
        placeholderText: "#c084fc"
        inputEnabled: !systemAccentCheck.checked && page.cfg_themeMode === "custom"
    }

    ColorHexRow {
        id: musicAccentColorField
        Kirigami.FormData.label: "Music Accent Color:"
        dialogTitle: "Choose Music Accent Color"
        placeholderText: "#edafc6"
    }

    ColorHexRow {
        id: micAccentColorField
        Kirigami.FormData.label: "Microphone Accent Color:"
        dialogTitle: "Choose Microphone Accent Color"
        placeholderText: "#ff9f43"
    }
}
