pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// A 1 px dashed rule across its width (TUI: above Control's footer keys), in the accent-tinted frame colour.
Item {
    id: root
    property color color: Theme.frameColor
    property int dash: 3
    property int gap: 3
    implicitHeight: 1
    clip: true
    Row {
        spacing: root.gap
        Repeater {
            model: root.visible ? Math.ceil(root.width / (root.dash + root.gap)) : 0
            Rectangle {
                width: root.dash
                height: root.height
                color: root.color
            }
        }
    }
}
