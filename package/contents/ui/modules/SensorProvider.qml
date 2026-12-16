import QtQuick
import org.kde.ksysguard.sensors as Sensors
import "SensorIds.js" as Ids

QtObject {
    id: provider
    required property var settings

    property var ids: []
    readonly property var gpuCandidates: Ids.gpuBases(ids)
    readonly property string gpuBase: settings.gpuSensor || (gpuCandidates.length === 1 ? gpuCandidates[0] : "")
    readonly property string batteryId: settings.batterySensor
        ? settings.batterySensor + "/chargePercentage"
        : Ids.unique(ids, /^power\/[^/:]+\/chargePercentage$/)
    readonly property string fanId: settings.fanSensor || Ids.unique(ids, /^lmsensors\/[^/]+\/fan[0-9]+$/)
    readonly property string ssdId: settings.ssdSensor || Ids.unique(ids, /^lmsensors\/nvme[^/]*\/temp[0-9]+$/)

    readonly property Sensors.SensorTreeModel tree: Sensors.SensorTreeModel {}
    readonly property Connections treeUpdates: Connections {
        target: provider.tree
        function onRowsInserted() { Qt.callLater(provider.discover) }
        function onRowsRemoved() { Qt.callLater(provider.discover) }
        function onModelReset() { Qt.callLater(provider.discover) }
    }

    function collect(parent, found) {
        for (let row = 0; row < tree.rowCount(parent); row++) {
            const index = tree.index(row, 0, parent);
            const sensor = tree.data(index, Sensors.SensorTreeModel.SensorId);
            if (sensor) found.push(String(sensor));
            else collect(index, found);
        }
    }

    function discover() {
        const found = [];
        collect(tree.index(-1, -1), found);
        ids = found;
    }

    component Reading: Sensors.Sensor {
        updateRateLimit: 1500
        enabled: sensorId !== ""
    }

    Component.onCompleted: Qt.callLater(discover)

    readonly property Reading cpuTemp: Reading { sensorId: Ids.known(provider.ids, ["cpu/all/averageTemperature", "cpu/all/temperature"]) }
    readonly property Reading cpuUse: Reading { sensorId: Ids.known(provider.ids, ["cpu/all/usage"]) }
    readonly property Reading gpuTemp: Reading { sensorId: provider.gpuBase ? provider.gpuBase + "/temperature" : "" }
    readonly property Reading gpuUse: Reading { sensorId: provider.gpuBase ? provider.gpuBase + "/usage" : "" }
    readonly property Reading ramUsed: Reading { sensorId: Ids.known(provider.ids, ["memory/physical/used"]) }
    readonly property Reading ramPct: Reading { sensorId: Ids.known(provider.ids, ["memory/physical/usedPercent"]) }
    readonly property Reading batPct: Reading { sensorId: provider.batteryId }
    readonly property Reading fan: Reading { sensorId: provider.fanId }
    readonly property Reading ssdTemp: Reading { sensorId: provider.ssdId }
    readonly property Reading uptime: Reading { sensorId: Ids.known(provider.ids, ["os/system/uptime"]) }

    function num(s) {
        if (!s || !s.enabled || s.status !== Sensors.Sensor.Ready || s.value == null || s.value === "") return null;
        const v = Number(s.value);
        return Number.isFinite(v) ? v : null;
    }
}
