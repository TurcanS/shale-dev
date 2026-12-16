import QtQuick
import "../core"
import "../components" as C

// A 28 px key inside modules (Scan, Forget, +5 min). TUI: a small rounded key outlined in the frame colour, washed
// under the pointer, the primary one filled with the accent and an "on" one washed with it.
C.Button {
    id: smallKey
    property color rest: Theme.key
    implicitHeight: 28
    leftPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    rightPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    topPadding: 0
    bottomPadding: 0
    labelSize: Theme.small
    cornerRadius: Theme.tui ? Theme.radiusKey : 8
    background: Rectangle {
        readonly property bool lit: smallKey.hovered || smallKey.down || smallKey.visualFocus
        radius: smallKey.cornerRadius
        border.width: Theme.tui && !smallKey.accent && !smallKey.selected ? 1 : 0
        border.color: Theme.frameColor
        color: Theme.tui ? (!smallKey.enabled ? "transparent" : smallKey.inverse ? (lit ? Theme.accentHover : Theme.accent)
                            : smallKey.selected ? Theme.accentSoft : lit ? smallKey.wash : "transparent")
             : !smallKey.enabled ? Theme.key : smallKey.accent ? (smallKey.hovered || smallKey.down ? Theme.accentHover : Theme.accent) : smallKey.rest
        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        C.Raise {
            shown: smallKey.enabled
            resting: true
            sunk: smallKey.sunk
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: !smallKey.accent && !Theme.tui
            color: smallKey.wash
            opacity: smallKey.enabled && (smallKey.hovered || smallKey.down || smallKey.visualFocus) ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                }
            }
        }
    }
}
