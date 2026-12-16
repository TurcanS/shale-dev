pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// Settings rows on one grouped card, divided by hairlines. Toggles placed here draw flat and light up on hover only.
// TUI: the group is a block (Block's frame behind the rows, lit while the keyboard is in it), its rows stacked without
// rules; `title`, `number` and `note` go on the block's top edge (Rack draws none of them: its pages keep their
// SectionHeader above the group).
Card {
    id: root
    default property alias rows: column.data
    property string title: ""
    property int number: 0
    property string note: ""
    property string noteHint: ""
    signal noteClicked()
    // TUI: room inside the block's frame, above and below the rows (the rows keep their own side padding).
    readonly property real topInset: frame ? frame.overhang + Theme.lines(0.25) : 0
    readonly property real bottomInset: Theme.tui ? Theme.lines(0.25) : 0
    // Moves the keyboard to the group's first control, as a block's number key does.
    function enter() {
        return !!frame && frame.enter();
    }
    color: Theme.tui ? "transparent" : Theme.group
    radius: Theme.tui ? Theme.radiusModule : Theme.radiusTile
    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + topInset + bottomInset
    readonly property Block frame: frameLoader.item as Block
    Loader {
        id: frameLoader
        active: Theme.tui
        anchors.fill: parent
        z: -1
        sourceComponent: Block {
            scope: root
            title: root.title
            number: root.number
            note: root.note
            noteHint: root.noteHint
            onNoteClicked: root.noteClicked()
        }
    }
    // TUI motion: the rows draw in under the block's frame while the panel draws in (Block.rowsCut).
    Item {
        width: root.width
        readonly property bool cut: !!root.frame && root.frame.drawing
        height: cut ? root.frame.rowsCut : root.height
        clip: cut
        ColumnLayout {
            id: column
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.topMargin: root.topInset
            // TUI: half a cell in from the frame, so a row's hover wash doesn't touch it.
            anchors.leftMargin: Theme.tui ? Math.round(Theme.cell / 2) : 0
            anchors.rightMargin: Theme.tui ? Math.round(Theme.cell / 2) : 0
            spacing: 0
        }
    }
    // Rows that take up space; a Repeater is a visible child too, but has no size.
    readonly property var shown: column.visibleChildren.filter(item => item.height > 0)
    // Hairlines between visible rows; drawn over the gaps, so rows keep their own hover shape.
    Repeater {
        model: Theme.tui ? 0 : Math.max(0, root.shown.length - 1)
        Rectangle {
            required property int index
            readonly property Item above: root.shown[index] || null
            // TUI: rows stack without rules between them.
            visible: !!above && !Theme.tui
            x: 0
            width: root.width
            height: 1
            y: above ? column.y + above.y + above.height : 0
            color: Theme.separator
        }
    }
}
