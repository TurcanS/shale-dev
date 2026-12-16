import QtQuick
import QtQuick.Layouts
import "../core"

// The one heading style inside panels. Children (a "Clear" or "Refresh" button) line up on the right; only then does
// the row take a button's height, so a plain title sits as close to its group as the text allows. TUI draws it as a
// rule with the title set in: "── Title ──────────" and the children after the rule.
RowLayout {
    id: root
    property alias text: label.text
    // Its own two lines (TUI) and the title; anything past them is the page's.
    readonly property int ownItems: 3
    Layout.fillWidth: true
    Layout.minimumHeight: children.length > ownItems ? Theme.controlSmall : 0
    spacing: Theme.tui ? Theme.cell : Theme.gapS
    Item {
        visible: Theme.tui
        implicitWidth: Theme.cell
        implicitHeight: 1
        Layout.alignment: Qt.AlignVCenter
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.ruleColor
        }
    }
    Label {
        id: label
        color: Theme.textMuted
        font.pixelSize: Theme.label
        font.weight: Font.DemiBold
        Layout.fillWidth: !Theme.tui
        Accessible.role: Accessible.Heading
    }
    Item {
        visible: Theme.tui
        implicitHeight: 1
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignVCenter
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.ruleColor
        }
    }
}
