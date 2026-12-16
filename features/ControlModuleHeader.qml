import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// A module's title row: title and a quiet note, then whatever controls it holds. TUI: the title in dim text, as a
// SectionHeader, the note after it; in a module framed by a C.Block (legend) the block shows both on its edge, and the
// row keeps only its controls, at the right.
RowLayout {
    id: moduleHeader
    property string title: ""
    property string note: ""
    property bool large: false
    property bool noteRight: false
    property bool legend: false
    readonly property bool bare: Theme.tui && legend
    Layout.fillWidth: true
    Layout.minimumHeight: Theme.tui ? 0 : 28
    spacing: Theme.tui ? Theme.cell : Theme.gapS
    C.Label {
        visible: !moduleHeader.bare
        text: moduleHeader.title
        color: Theme.tui ? Theme.textDim : Theme.text
        font.pixelSize: Theme.tui ? Theme.label : moduleHeader.large ? 15 : 14
        font.weight: moduleHeader.large ? Theme.titleWeight : Font.DemiBold
        elide: Text.ElideNone
    }
    C.Label {
        text: moduleHeader.bare ? "" : moduleHeader.note
        color: Theme.textDim
        font.pixelSize: Theme.small
        horizontalAlignment: moduleHeader.noteRight ? Text.AlignRight : Text.AlignLeft
        Layout.fillWidth: true
        Layout.minimumWidth: 0
        Layout.leftMargin: Theme.tui ? 0 : 2
    }
}
