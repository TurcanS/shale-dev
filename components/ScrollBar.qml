import QtQuick
import QtQuick.Controls as Controls
import "../core"

// A thin thumb that shows while the view moves. TUI keeps it shown while the view can scroll, as a rounded grey thumb
// on a 1 px rule line, brighter under the pointer.
Controls.ScrollBar {
    id: root
    readonly property bool scrollable: size > 0 && size < 1 && policy !== Controls.ScrollBar.AlwaysOff
    policy: Controls.ScrollBar.AsNeeded
    minimumSize: 0.12
    padding: 2
    implicitWidth: 8
    hoverEnabled: true
    contentItem: Rectangle {
        implicitWidth: 4
        implicitHeight: 24
        radius: 2
        color: Theme.tui ? Theme.tint(Theme.text, root.pressed ? 0.45 : root.hovered ? 0.3 : 0.18)
             : root.pressed ? Theme.textSecondary : root.hovered ? Theme.textDim : Theme.textFaint
        opacity: root.size <= 0 || root.size >= 1 || root.policy === Controls.ScrollBar.AlwaysOff ? 0 : Theme.tui ? 1 : root.active || root.hovered || root.pressed ? 0.65 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }
    background: Item {
        Rectangle {
            visible: Theme.tui && root.scrollable
            x: root.orientation === Qt.Vertical ? Math.round(parent.width / 2) : 0
            y: root.orientation === Qt.Vertical ? 0 : Math.round(parent.height / 2)
            width: root.orientation === Qt.Vertical ? 1 : parent.width
            height: root.orientation === Qt.Vertical ? parent.height : 1
            color: Theme.ruleColor
        }
    }
}
