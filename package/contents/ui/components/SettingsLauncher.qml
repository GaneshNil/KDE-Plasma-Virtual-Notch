import QtQuick
import QtCore
import org.kde.kcmutils as KCM

QtObject {
    readonly property bool hasDisplaySettings: !!StandardPaths.locate(StandardPaths.ApplicationsLocation, "kcm_kscreen.desktop").toString()

    function open(page) {
        KCM.KCMLauncher.openSystemSettings(page);
    }
}
