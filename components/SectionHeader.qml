import QtQuick
import QtQuick.Layouts
import "../core"

// The one heading style inside panels. Children (a "Clear" or "Refresh" button) line up on the right; only then does
// the row take a button's height, so a plain title sits as close to its group as the text allows. TUI keeps it as
// quiet as a terminal tool does: the title alone in dim text, no rule; a blank line above it does the separating.
RowLayout {
    id: root
    property alias text: label.text
    // The title; anything past it is the page's.
    readonly property int ownItems: 1
    Layout.fillWidth: true
    Layout.minimumHeight: children.length > ownItems ? Theme.controlSmall : 0
    spacing: Theme.tui ? Theme.cell : Theme.gapS
    Label {
        id: label
        color: Theme.tui ? Theme.textDim : Theme.textMuted
        font.pixelSize: Theme.label
        font.weight: Font.DemiBold
        Layout.fillWidth: true
        Accessible.role: Accessible.Heading
    }
}
