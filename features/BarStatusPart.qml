import QtQuick
import "../core"
import "../components" as C

// One part of the status key: its own click, scroll and hint, with a wash on hover. TUI: a bare glyph or word, as
// BarKey; `on` (Wi-Fi connected, say) puts the glyph in the accent, and an open panel fills the part with it.
BarKey {
    id: part
    property bool on: false
    glyphColor: Theme.tui && on && !selected ? Theme.accentText : foreground
    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    leftPadding: Theme.tui ? Math.round(Theme.cell / 2) : 6
    rightPadding: Theme.tui ? Math.round(Theme.cell / 2) : 6
    cornerRadius: Theme.radiusSegment
    background: Item {
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 2
            anchors.bottomMargin: 2
            radius: Theme.radiusSegment
            color: Theme.tui ? (part.selected ? Theme.accent : part.hovered || part.down || part.visualFocus ? part.wash : "transparent")
                 : part.selected ? Theme.keySelected : part.hovered || part.down || part.visualFocus ? part.wash : "transparent"
            Behavior on color {
                ColorAnimation {
                    duration: Theme.fast
                }
            }
            C.Raise {
                shown: part.selected
            }
        }
    }
}
