import QtQuick

Loader {
    id: loader
    required property var host
    required property url implementation

    Component.onCompleted: setSource(implementation, { host: host })
}
