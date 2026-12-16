import QtQuick
import "../core"

// A label in brackets, "[ text ]", or "[text]" when tight: TUI's way of marking a state or a value as a field of its
// own ("[rec]", "[mic: Firefox]"). For something pressable use Button or Chip, which bracket themselves in TUI.
Label {
    property string label: ""
    property bool tight: true
    text: tight ? "[" + label + "]" : "[ " + label + " ]"
    color: Theme.textSecondary
    font.pixelSize: Theme.label
}
