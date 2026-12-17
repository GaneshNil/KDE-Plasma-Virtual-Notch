import QtQuick
import org.kde.notificationmanager as NotificationManager

/*
 * NotificationModule.qml
 * Full two-way KDE Plasma Notification integration.
 * Real system reactivity, dismiss & action support (BUG-034 fix).
 */
BaseModule {
    id: notifyMod
    moduleId: "notifications"
    priority: 3
    preferredAccentColor: host ? host.cCyan : "#5cf2ff"

    NotificationManager.Settings { id: settings; live: true }
    readonly property bool dndAvailable: NotificationManager.Server.valid
    readonly property bool inhibited: NotificationManager.Server.inhibited
    readonly property bool manualDnd: {
        const until = settings.notificationsInhibitedUntil;
        if (!until || typeof until.getTime !== "function") return false;
        const ts = until.getTime();
        return Number.isFinite(ts) && ts > Date.now();
    }
    function toggleDnd() {
        if (!dndAvailable || (inhibited && !manualDnd)) return
        if (manualDnd) {
            settings.notificationsInhibitedUntil = undefined
        } else {
            const until = new Date()
            until.setFullYear(until.getFullYear() + 1)
            settings.notificationsInhibitedUntil = until
        }
        settings.save()
    }

    NotificationManager.Notifications {
        id: notificationsModel
        showExpired: true
        showJobs: false
        showNotifications: true
    }

    readonly property bool hasExpired: notificationsModel.expiredNotificationsCount > 0
    readonly property int count: notificationsModel.count
    readonly property bool hasNotifications: count > 0
    property var notificationList: []

    function plainText(raw) {
        if (raw === null || raw === undefined) return "";
        let text = String(raw);
        if (!text) return "";
        text = text.replace(/<\?[\s\S]*?\?>/g, " ");
        text = text.replace(/<!--[\s\S]*?-->/g, " ");
        text = text.replace(/<(?:br(?:\s[^>]*)?\/?|\/(?:p|div|li|tr|h[1-6]))>/gi, " ");
        text = text.replace(/<\/?[A-Za-z][^>]*>/g, "");
        const entities = {
            amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'", nbsp: " "
        };
        text = text.replace(/&(#x?[0-9a-fA-F]+|[a-zA-Z]+);/g, function(full, code) {
            if (code.charAt(0) === "#") {
                const isHex = code.charAt(1) === "x" || code.charAt(1) === "X";
                const cp = parseInt(code.slice(isHex ? 2 : 1), isHex ? 16 : 10);
                if (Number.isFinite(cp) && cp > 0 && cp <= 0x10FFFF) {
                    return String.fromCodePoint(cp);
                }
                return full;
            }
            const key = code.toLowerCase();
            return Object.prototype.hasOwnProperty.call(entities, key) ? entities[key] : full;
        });
        return text.replace(/\s+/g, " ").trim();
    }

    function updateList() {
        var items = [];
        var maxItems = Math.min(notificationsModel.count, 6);
        for (let i = 0; i < maxItems; i++) {
            const idx = notificationsModel.index(i, 0);
            const app = plainText(notificationsModel.data(idx, NotificationManager.Notifications.ApplicationNameRole)) || "System";
            const summary = plainText(notificationsModel.data(idx, NotificationManager.Notifications.SummaryRole)) || app || "Notification";
            let body = plainText(notificationsModel.data(idx, NotificationManager.Notifications.BodyRole));
            if (body === summary) body = "";
            items.push({ row: i, summary: summary, body: body, app: app,
                actionable: !!notificationsModel.data(idx, NotificationManager.Notifications.HasDefaultActionRole),
                closable: !!notificationsModel.data(idx, NotificationManager.Notifications.ClosableRole) });
        }
        notificationList = items;
    }

    // Capture incoming notification event and react to model changes
    Connections {
        target: notificationsModel
        function onRowsInserted(parent, first, last) {
            notifyMod.updateList();
            if (!notifyMod.moduleEnabled || !host || !host.eventQueue) return;
            var idx = notificationsModel.index(first, 0);
            var app = notifyMod.plainText(notificationsModel.data(idx, NotificationManager.Notifications.ApplicationNameRole)) || "System";
            var summary = notifyMod.plainText(notificationsModel.data(idx, NotificationManager.Notifications.SummaryRole)) || app || "Notification";
            var body = notifyMod.plainText(notificationsModel.data(idx, NotificationManager.Notifications.BodyRole));
            if (body === summary) body = "";
            var text = summary + (body ? " — " + body : "");
            host.eventQueue.postEvent("notifications", text, 3, 5500, notifyMod.preferredAccentColor, {
                title: summary,
                body: body,
                app: app
            });
        }
        function onRowsRemoved(parent, first, last) {
            notifyMod.updateList();
        }
        function onModelReset() {
            notifyMod.updateList();
        }
        function onDataChanged() {
            notifyMod.updateList();
        }
    }

    Component.onCompleted: updateList()

    function dismiss(row) {
        if (notificationsModel && row >= 0 && row < notificationsModel.count) {
            const idx = notificationsModel.index(row, 0);
            notificationsModel.close(idx);
        }
    }

    function invokeDefault(row) {
        if (notificationsModel && row >= 0 && row < notificationsModel.count) {
            const idx = notificationsModel.index(row, 0);
            notificationsModel.invokeDefaultAction(idx);
        }
    }

    function clearAll() {
        if (notificationsModel) {
            notificationsModel.clear(NotificationManager.Notifications.ClearExpired);
        }
    }
}
