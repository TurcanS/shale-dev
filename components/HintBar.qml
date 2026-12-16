pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// A footer of key hints: [{key: "Esc", text: "close"}, {key: "↵", text: "open"}, …]. Rack shows each key as a small
// keycap with its word beside it; TUI writes "<Esc> close  <↵> open" in textDim, two cells between hints.
RowLayout {
    id: root
    property var model: []
    property color textColor: Theme.textDim
    spacing: Theme.tui ? Theme.cell * 2 : Theme.gapM
    Repeater {
        model: root.model
        RowLayout {
            id: hint
            required property var modelData
            spacing: Theme.tui ? Theme.cell : 6
            KeyHint {
                text: hint.modelData.key
                mono: hint.modelData.key.length === 1
                textColor: Theme.tui ? root.textColor : Theme.textSecondary
                Layout.alignment: Qt.AlignVCenter
            }
            Label {
                visible: text !== ""
                text: hint.modelData.text || ""
                color: root.textColor
                font.pixelSize: Theme.small
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
