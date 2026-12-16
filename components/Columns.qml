pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// The header of a table: column names over their columns, [{text, width, align}] with width in pixels (TUI tables
// count it in cells: Theme.cell * n) or omitted for the one column that fills, align "right" for numbers. The rows
// under it use the same widths and `spacing`. TUI: the names lower case in dim text, a rule line under them.
ColumnLayout {
    id: root
    property var model: []
    property real columnSpacing: Theme.tui ? Theme.cell * 2 : Theme.gapM
    Layout.fillWidth: true
    spacing: Theme.tui ? 2 : 4
    RowLayout {
        Layout.fillWidth: true
        spacing: root.columnSpacing
        Repeater {
            model: root.model
            Label {
                required property var modelData
                text: modelData.text || ""
                color: Theme.textDim
                font.pixelSize: Theme.small
                font.weight: Font.DemiBold
                font.capitalization: Theme.tui ? Font.AllLowercase : Font.MixedCase
                horizontalAlignment: modelData.align === "right" ? Text.AlignRight : Text.AlignLeft
                Layout.fillWidth: modelData.width === undefined
                Layout.preferredWidth: modelData.width === undefined ? -1 : modelData.width
                Layout.minimumWidth: 0
            }
        }
    }
    Rule {
        visible: Theme.tui
    }
}
