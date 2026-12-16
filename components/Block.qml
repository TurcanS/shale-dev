pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// The TUI block: a group inside a panel, framed by a 1 px accent-tinted line (radius 8) over a faint fill, its title
// on a small patch over the top-left edge ("¹connections") and an optional dim note over the top-right edge. While
// the keyboard is inside it (or `focused` is set) the frame turns to the stronger accent and the fill takes a little
// accent; its number lights. Children stack in a column inside. With no children it is a frame to lay behind content
// a view already lays out (anchors.fill, z: -1). Draws nothing in Rack, where it is a plain column with no padding,
// so a view can wrap a group in it without changing the Rack page.
Item {
    id: root
    property string title: ""
    // The small accent number before the title: the key that moves the keyboard here (0 for none).
    property int number: 0
    property string note: ""
    // With a hint the note is a key ("mixer ›"); noteClicked() fires on a click.
    property string noteHint: ""
    signal noteClicked()
    // Lit while the keyboard is inside (from the keyboard, not a click), or when a view sets it.
    property bool focused: holdsFocus
    // What counts as inside for the lit frame and enter(): the block itself, or the item it is drawn behind (a Group).
    property Item scope: root
    property real padding: Theme.tui ? Theme.cells(1.25) : 0
    property real topPadding: Theme.tui ? Theme.lines(0.6) : 0
    property real bottomPadding: Theme.tui ? Theme.lines(0.4) : 0
    property alias spacing: body.spacing
    default property alias content: body.data
    // How far the title patch stands above the frame's top line; the frame starts this far down.
    readonly property real overhang: Theme.tui && (title !== "" || note !== "") ? Math.round(legend.height / 2) : 0
    readonly property Item focusItem: Window.activeFocusItem
    readonly property bool holdsFocus: {
        const item = focusItem;
        if (!Theme.tui || !item || item["visualFocus"] === false)
            return false;
        for (let at = item; at; at = at.parent) {
            if (at === root.scope)
                return true;
        }
        return false;
    }
    // TUI motion: while its panel draws in, the block's frame shows first and its rows draw in under it, down to the
    // case's sweep line (PanelContent.rowsDrawn). While drawing, rowsCut is how far down the block they show.
    readonly property Item sweepHost: {
        // Read sweepGen so the look-up runs again at each draw-in (it is never below 0).
        if (!Theme.tui || Motion.sweepGen < 0)
            return null;
        for (let at = root.parent; at; at = at.parent) {
            if (at["rowsDrawn"] !== undefined)
                return at;
        }
        return null;
    }
    readonly property bool drawing: !!sweepHost && sweepHost["rowsDrawn"] >= 0
    readonly property real rowsCut: drawing ? Math.max(0, Math.min(height, sweepHost["rowsDrawn"] - root.mapToItem(sweepHost, 0, 0).y)) : height
    implicitWidth: body.implicitWidth + 2 * padding
    implicitHeight: overhang + topPadding + body.implicitHeight + bottomPadding
    // The first thing in the block that takes the keyboard, for the panel's number keys.
    function enter() {
        const within = (item, container) => {
            for (let at = item; at; at = at.parent) {
                if (at === container)
                    return true;
            }
            return false;
        };
        const outer = root.scope, inside = outer === root ? body : outer;
        for (let item = outer.nextItemInFocusChain(true); item && item !== outer && within(item, outer); item = item.nextItemInFocusChain(true)) {
            if (within(item, inside) && item.visible && item.enabled) {
                item.forceActiveFocus(Qt.TabFocusReason);
                return true;
            }
        }
        return false;
    }
    Rectangle {
        id: frame
        visible: Theme.tui
        y: root.overhang
        width: root.width
        height: Math.max(0, root.height - root.overhang)
        radius: Theme.radiusModule
        color: root.focused ? Theme.blockFocusFill : Theme.blockFill
        border.width: 1
        border.color: root.focused ? Theme.frameFocused : Theme.frameColor
        Behavior on border.color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
    }
    // The title on its patch, over the frame's top line.
    Rectangle {
        id: legend
        visible: Theme.tui && root.title !== ""
        x: Theme.cells(1.25)
        width: legendRow.implicitWidth + Theme.cells(1.5)
        height: Math.ceil(legendText.implicitHeight * 0.95)
        radius: 3
        color: Theme.legendColor
        Row {
            id: legendRow
            anchors.centerIn: parent
            spacing: Math.round(Theme.cell * 0.4)
            Label {
                visible: root.number > 0
                text: String(root.number)
                color: Theme.accentText
                font.pixelSize: Math.round(Theme.caption * 0.8)
                font.weight: Font.DemiBold
                // Set as a superscript: its top on the title's cap line.
                anchors.top: parent.top
                anchors.topMargin: -1
            }
            Label {
                id: legendText
                text: root.title
                color: root.focused ? Theme.accentText : Theme.textSecondary
                font.pixelSize: Theme.small
                font.weight: Font.DemiBold
                elide: Text.ElideNone
            }
        }
    }
    // The note at the right end of the top line.
    Rectangle {
        visible: Theme.tui && root.note !== ""
        x: root.width - width - Theme.cells(1.25)
        width: Math.ceil(noteText.implicitWidth) + Theme.cells(1.5)
        height: legend.height
        radius: 3
        color: Theme.legendColor
        Label {
            id: noteText
            visible: root.noteHint === ""
            anchors.centerIn: parent
            text: root.note
            color: Theme.textDim
            font.pixelSize: Theme.small
            elide: Text.ElideNone
        }
        Button {
            visible: root.noteHint !== ""
            anchors.centerIn: parent
            text: root.note
            hint: root.noteHint
            flat: true
            labelSize: Theme.small
            foreground: engaged ? Theme.text : Theme.textDim
            implicitHeight: parent.height + 4
            leftPadding: Math.round(Theme.cell / 2)
            rightPadding: Math.round(Theme.cell / 2)
            topPadding: 0
            bottomPadding: 0
            background: Item {}
            onClicked: root.noteClicked()
        }
    }
    Item {
        width: root.width
        height: root.rowsCut
        clip: root.drawing
        ColumnLayout {
            id: body
            x: root.padding
            y: root.overhang + root.topPadding
            width: Math.max(0, root.width - 2 * root.padding)
            height: Math.max(0, root.height - y - root.bottomPadding)
            spacing: 0
        }
    }
}
