pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// A footer of key hints: [{key: "Esc", text: "close"}, {key: "↵", text: "open"}, …]. Each key is a small keycap with
// its word beside it; TUI spaces them as Control's footer (the word lower case, dim, three quarters of a cell after the
// cap, a cell and a half between hints). Put a C.DashRule above it for a TUI footer.
RowLayout {
    id: root
    property var model: []
    property color textColor: Theme.textDim
    spacing: Theme.tui ? Theme.cells(1.5) : Theme.gapM
    Repeater {
        model: root.model
        RowLayout {
            id: hint
            required property var modelData
            spacing: Theme.tui ? Math.round(Theme.cell * 0.75) : 6
            KeyHint {
                text: hint.modelData.key
                keyOnly: true
                mono: hint.modelData.key.length === 1
                textColor: Theme.tui ? root.textColor : Theme.textSecondary
                Layout.alignment: Qt.AlignVCenter
            }
            Label {
                visible: text !== ""
                text: hint.modelData.text || ""
                color: root.textColor
                font.pixelSize: Theme.small
                font.capitalization: Theme.tui ? Font.AllLowercase : Font.MixedCase
                elide: Text.ElideNone
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
