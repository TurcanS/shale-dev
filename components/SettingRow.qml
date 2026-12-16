import QtQuick
import QtQuick.Layouts
import "../core"
import "." as C

// One row of a settings group: its name and a line about it on the left, its control on the right. Stacked rows put
// the control under the name, for controls too wide to share the line. Rows sit on a Group, divided by its hairlines.
// TUI: tighter, in lines and cells, inside the Group's block.
Item {
    id: root
    property string label: ""
    property string description: ""
    // A row's own error or confirmation tints its description.
    property color descriptionColor: Theme.textDim
    property bool stacked: false
    // The setting this row changes, for the reset key beside its name while it differs from how Shale comes.
    property string settingKey: ""
    default property alias control: controls.data
    Layout.fillWidth: true
    readonly property real sideMargin: Theme.tui ? Theme.cells(1.25) : Theme.gapL
    implicitWidth: grid.implicitWidth + 2 * sideMargin
    implicitHeight: Theme.tui ? Math.max(description !== "" || stacked ? Theme.lines(2.6) : Theme.lines(1.9), grid.implicitHeight + Theme.lines(0.7))
                  : Math.max(description !== "" || stacked ? 58 : 48, grid.implicitHeight + 20)
    Accessible.role: Accessible.Grouping
    Accessible.name: label
    Accessible.description: description
    GridLayout {
        id: grid
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.sideMargin
        anchors.rightMargin: root.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        columns: root.stacked ? 1 : 2
        columnSpacing: Theme.tui ? Theme.cells(2) : Theme.gapL
        rowSpacing: Theme.tui ? Theme.lines(0.4) : Theme.gapS + 2
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            // The name wraps when the line is too short; the reset key sits right after it while the setting is changed.
            Item {
                visible: root.label !== ""
                Layout.fillWidth: true
                implicitHeight: caption.implicitHeight
                C.Label {
                    id: caption
                    width: Math.min(implicitWidth, parent.width - (rowReset.visible ? rowReset.width + Theme.gapXs : 0))
                    text: root.label
                    color: root.enabled ? Theme.text : Theme.textFaint
                    wrapMode: Text.WordWrap
                }
                C.RowReset {
                    id: rowReset
                    x: caption.width + Theme.gapXs
                    y: Math.round((Math.min(caption.implicitHeight, caption.font.pixelSize * 1.4) - height) / 2)
                    key: root.settingKey
                    name: root.label
                }
            }
            C.Label {
                visible: text !== ""
                text: root.description
                color: root.descriptionColor
                font.pixelSize: Theme.small
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                Layout.fillWidth: true
            }
        }
        RowLayout {
            id: controls
            spacing: Theme.gapS
            Layout.fillWidth: root.stacked
            Layout.alignment: root.stacked ? Qt.AlignLeft | Qt.AlignVCenter : Qt.AlignRight | Qt.AlignVCenter
        }
    }
}
