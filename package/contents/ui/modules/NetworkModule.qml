import QtQuick
import org.kde.plasma.networkmanagement as PlasmaNM

/*
 * NetworkModule.qml
 * Full NetworkManager integration: status, SSID, signal strength, and genuine Wi-Fi toggle (BUG-027).
 */
BaseModule {
    id: netMod
    moduleId: "network"
    priority: 1
    preferredAccentColor: host ? host.cCyan : "#5cf2ff"

    PlasmaNM.Handler {
        id: handler
    }

    PlasmaNM.AvailableDevices { id: devices }
    readonly property bool available: devices.wirelessDeviceAvailable && enabledConnections.networkingEnabled && enabledConnections.wirelessHwEnabled
    readonly property alias actions: handler

    PlasmaNM.ConnectionIcon {
        id: connIcon
    }

    PlasmaNM.WirelessStatus {
        id: wirelessStatus
    }

    PlasmaNM.EnabledConnections {
        id: enabledConnections
    }

    readonly property string iconName: connIcon.connectionIcon || "network-wireless-symbolic"
    readonly property bool isConnecting: connIcon.connecting
    readonly property string ssid: wirelessStatus.wifiSSID || ""
    readonly property bool isConnected: ssid !== "" || (connIcon.connectionIcon !== "" && !connIcon.connectionIcon.includes("disconnected") && !connIcon.connectionIcon.includes("unavailable"))
    readonly property bool wifiEnabled: enabledConnections.wirelessEnabled

    readonly property Component networks: Component { PlasmaNM.NetworkModel {} }
    readonly property int activated: PlasmaNM.Enums.Activated
    readonly property int deactivated: PlasmaNM.Enums.Deactivated

    function visibleNetwork(model) {
        return wifiEnabled && model.Type === PlasmaNM.Enums.Wireless &&
            model.ItemType !== PlasmaNM.NetworkModelItem.UnavailableConnection && !model.Duplicate;
    }

    function requiresPassword(model) {
        return [PlasmaNM.Enums.StaticWep, PlasmaNM.Enums.WpaPsk,
                PlasmaNM.Enums.Wpa2Psk, PlasmaNM.Enums.SAE].includes(model.SecurityType);
    }

    function canConnectInline(model) {
        return !!model.Uuid || requiresPassword(model) ||
            model.SecurityType === PlasmaNM.Enums.NoneSecurity || model.SecurityType === PlasmaNM.Enums.OWE;
    }

    function toggleWifi() {
        // PlasmaNM.Handler.enableWireless is the official KDE Plasma 6 toggle API
        handler.enableWireless(!enabledConnections.wirelessEnabled);
    }
}
