import QtQuick
import QtQuick.Layouts
import "../core"

// A 1 px separator across a column (or down a row when vertical): a hairline in Rack, a rule line in TUI. For a rule
// with a title, use SectionHeader.
Rectangle {
    property bool vertical: false
    implicitWidth: vertical ? 1 : 0
    implicitHeight: vertical ? 0 : 1
    Layout.fillWidth: !vertical
    Layout.fillHeight: vertical
    color: Theme.separator
}
