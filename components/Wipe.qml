pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// Print the parent while its progress changes. Bind its opacity to shown so the first and last frames
// stay clear at zero, and software rendering (which has no ShaderEffect) gets a fade.
Item {
    id: root
    property real progress: 1
    property bool bottomUp: false
    property bool keepShape: true
    readonly property bool printing: Motion.tuiFull && GraphicsInfo.api !== GraphicsInfo.Software
    readonly property real shown: printing && progress > 0 ? 1 : progress
    visible: false
    property Component effect: Print {
        progress: root.progress
        bottomUp: root.bottomUp
        keepShape: root.keepShape
    }
    Component.onCompleted: {
        parent.layer.effect = effect;
        parent.layer.enabled = Qt.binding(() => root.printing && root.progress > 0 && root.progress < 1);
    }
}
