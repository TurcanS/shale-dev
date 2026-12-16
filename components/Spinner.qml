import QtQuick
import "../core"

Text {
    id: root
    property bool running: true
    readonly property string frames: "⠋⠙⠹⠸⠼⠴⠦⠧⠇⠏"
    property int frame: 0
    text: Motion.tuiFull && running ? frames.charAt(frame) : "⠿"
    font.family: Theme.mono
    font.pixelSize: Theme.icon
    color: Theme.accent
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    Timer {
        interval: 80
        repeat: true
        running: root.visible && root.running && Motion.tuiFull
        onTriggered: root.frame = (root.frame + 1) % root.frames.length
    }
}
