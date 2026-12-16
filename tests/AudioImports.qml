import QtQuick
import org.kde.plasma.private.volume as Volume

QtObject {
    readonly property var outputs: Volume.SinkModel {}
    readonly property var inputs: Volume.SourceModel {}
    readonly property var recordingStreams: Volume.SourceOutputModel {}

    Component.onCompleted: {
        if (!outputs || !inputs || !recordingStreams) {
            Qt.callLater(() => Qt.exit(1));
        } else {
            console.info("plasma-pa audio models instantiated");
            Qt.callLater(Qt.quit);
        }
    }
}
