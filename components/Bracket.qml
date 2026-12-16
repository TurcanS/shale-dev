import QtQuick
import "../core"

// A small state tag ("rec", "mic: Firefox"): in TUI a rounded tag outlined in the frame colour with the label in grey
// (`lit` puts it on the accent wash in accent text, for something live); in Rack the label in brackets, "[ text ]", or
// "[text]" when tight. For something pressable use Button or Chip.
Label {
    id: root
    property string label: ""
    property bool tight: true
    property bool lit: false
    text: Theme.tui ? label : tight ? "[" + label + "]" : "[ " + label + " ]"
    color: Theme.tui && lit ? Theme.accentText : Theme.textSecondary
    font.pixelSize: Theme.tui ? Theme.small : Theme.label
    elide: Text.ElideNone
    leftPadding: Theme.tui ? Math.round(Theme.cell * 0.6) : 0
    rightPadding: Theme.tui ? Math.round(Theme.cell * 0.6) : 0
    topPadding: Theme.tui ? 1 : 0
    bottomPadding: Theme.tui ? 1 : 0
    Rectangle {
        visible: Theme.tui
        anchors.fill: parent
        z: -1
        radius: Theme.radiusSegment
        color: root.lit ? Theme.accentSoft : "transparent"
        border.width: root.lit ? 0 : 1
        border.color: Theme.frameColor
    }
}
