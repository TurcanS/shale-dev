import QtQuick
import "../core"
import "../components" as C

// A 28 px key inside modules (Scan, Forget, +5 min). TUI: C.Button's own "[ Scan ]", the primary one inverse while
// engaged.
C.Button {
    id: smallKey
    property color rest: Theme.key
    implicitHeight: 28
    leftPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    rightPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    topPadding: 0
    bottomPadding: 0
    labelSize: Theme.small
    cornerRadius: Theme.tui ? 0 : 8
    background: Rectangle {
        radius: smallKey.cornerRadius
        color: Theme.tui ? "transparent" : !smallKey.enabled ? Theme.key : smallKey.accent ? (smallKey.hovered || smallKey.down ? Theme.accentHover : Theme.accent) : smallKey.rest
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
        C.Highlight {
            line: true
            inverse: smallKey.inverse
        }
    }
}
