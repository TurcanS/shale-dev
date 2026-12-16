import QtQuick
import "../core"

// A count beside a title or a key: a round badge in Rack, "(3)" in TUI. Hidden at 0.
Rectangle {
    id: root
    property int count: 0
    property color textColor: Theme.tui ? Theme.textDim : Theme.textSecondary
    visible: count > 0
    implicitWidth: Theme.tui ? label.implicitWidth : Math.max(22, label.implicitWidth + 12)
    implicitHeight: Theme.tui ? label.implicitHeight : 20
    radius: Theme.round(20)
    color: Theme.tui ? "transparent" : Theme.key
    Accessible.ignored: true
    Label {
        id: label
        anchors.centerIn: parent
        text: Theme.tui ? "(" + root.count + ")" : root.count
        color: root.textColor
        font.pixelSize: Theme.small
        font.weight: Theme.tui ? Font.Normal : 650
        font.features: ({"tnum": 1})
    }
}
