pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// A signal's strength as four rising bars, the lit ones in the accent and the rest on the track colour: Wi-Fi
// networks in TUI. `bars` is 0 to 4.
Row {
    id: root
    property int bars: 4
    property color color: Theme.accent
    spacing: 1
    height: 10
    Repeater {
        model: root.visible ? [0.3, 0.5, 0.8, 1] : []
        Rectangle {
            required property real modelData
            required property int index
            anchors.bottom: parent.bottom
            width: 3
            height: Math.round(root.height * modelData)
            radius: 1
            color: index < root.bars ? root.color : Theme.trackColor
        }
    }
}
