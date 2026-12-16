import QtQuick
import "../core"

// A 28 px round chip for a quick choice or a small toggle: a hairline edge at rest (or a `rest` fill), and when
// selected ("on") a raised neutral key with an accent glyph. TUI: a rounded key with an edge in the frame colour, grey
// text that lights over a faint wash under the pointer; "on" is a 14 % accent wash with the glyph in the accent.
Button {
    id: root
    property color rest: "transparent"
    implicitHeight: 28
    leftPadding: glyph !== "" && text !== "" ? 10 : 12
    rightPadding: 12
    topPadding: 0
    bottomPadding: 0
    labelSize: 12
    cornerRadius: Theme.tui ? Theme.radiusKey + 1 : Theme.round(height)
    bracketed: true
    bracketPad: ""
    foreground: Theme.tui ? tuiForeground : !enabled ? Theme.textFaint : Theme.text
    background: Rectangle {
        radius: root.cornerRadius
        color: Theme.tui ? (root.selected ? Theme.accentSoft : "transparent") : root.selected ? Theme.raised : root.rest
        border.width: Theme.tui && root.selected ? 0 : 1
        border.color: root.selected ? "transparent" : Theme.tui ? Theme.frameColor : Theme.edge
        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        Raise {
            shown: root.selected
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.wash
            opacity: root.enabled && (root.hovered || root.down || root.visualFocus) ? 1 : 0
            Behavior on opacity {
                NumberAnimation {
                    duration: Theme.fast
                }
            }
        }
    }
}
