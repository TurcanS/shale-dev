pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// A box drawn with 1 px lines and its title set into the top edge, the way a terminal program frames a pane:
//   ┌─ Title ───────────── note ─[×]┐
//   │ content                       │
//   └───────────────────────────────┘
// The lines run through the middle of the outer character cells (half a cell in from the sides, half a line from the
// top and bottom), so the box sits on the character grid at any text size. Lines, not box characters, so it stays
// sharp at any scale. Inner frames (modules inside a panel) take the lighter rule line, outer ones (a floating card)
// the frame line. Children stack in a column inside, two cells in from the sides and one line under the title;
// `tools` go at the right end of the top edge. Works in either style; Rack only uses it when asked.
Item {
    id: root
    property string title: ""
    property string note: ""
    property color titleColor: Theme.text
    property color noteColor: Theme.textDim
    property int titleSize: Theme.body
    property bool inner: true
    property color lineColor: inner ? Theme.ruleColor : Theme.frameColor
    // Drawn under everything, edge to edge (the outer half cells too): "transparent" on a case, Theme.caseColor for a
    // card that floats on its own.
    property color fill: "transparent"
    property real padding: Theme.cell * 2
    property real topPadding: 0
    property real bottomPadding: Theme.line
    property alias spacing: body.spacing
    default property alias content: body.data
    property alias tools: toolsRow.data
    // Where the lines run, for things drawn against them.
    readonly property real sideInset: Math.round(Theme.cell / 2)
    readonly property real edgeY: Math.round(header.height / 2)
    readonly property real bottomY: height - Math.round(Theme.line / 2) - 1
    implicitWidth: Math.max(header.implicitWidth + 2 * sideInset, body.implicitWidth + 2 * padding)
    implicitHeight: header.height + topPadding + body.implicitHeight + bottomPadding
    component Edge: Item {
        implicitHeight: 1
        Layout.alignment: Qt.AlignVCenter
        Rectangle {
            width: parent.width
            height: 1
            color: root.lineColor
        }
    }
    Rectangle {
        anchors.fill: parent
        visible: root.fill.a > 0
        color: root.fill
    }
    RowLayout {
        id: header
        x: root.sideInset
        width: root.width - 2 * root.sideInset
        height: Math.max(Theme.line, implicitHeight)
        spacing: Theme.cell
        Edge {
            visible: root.title !== ""
            implicitWidth: Theme.cell
        }
        Label {
            visible: root.title !== ""
            text: root.title
            color: root.titleColor
            font.pixelSize: root.titleSize
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            Layout.minimumWidth: 0
            Layout.maximumWidth: Math.max(0, root.width - 2 * root.sideInset - 4 * Theme.cell)
            Accessible.role: Accessible.Heading
        }
        Edge {
            Layout.fillWidth: true
        }
        Label {
            visible: root.note !== ""
            text: root.note
            color: root.noteColor
            font.pixelSize: Theme.label
        }
        Edge {
            visible: root.note !== ""
            implicitWidth: Theme.cell
        }
        RowLayout {
            id: toolsRow
            visible: visibleChildren.length > 0
            spacing: 0
            // Tight against the line before it and the corner after it: "─[×]┐".
            Layout.leftMargin: -Theme.cell
        }
    }
    // The sides and the bottom; the top is the header's own line pieces.
    Rectangle {
        x: root.sideInset
        y: root.edgeY
        width: 1
        height: Math.max(0, root.bottomY - root.edgeY + 1)
        color: root.lineColor
    }
    Rectangle {
        x: root.width - root.sideInset - 1
        y: root.edgeY
        width: 1
        height: Math.max(0, root.bottomY - root.edgeY + 1)
        color: root.lineColor
    }
    Rectangle {
        x: root.sideInset
        y: root.bottomY
        width: Math.max(0, root.width - 2 * root.sideInset)
        height: 1
        color: root.lineColor
    }
    ColumnLayout {
        id: body
        x: root.padding
        y: header.height + root.topPadding
        width: Math.max(0, root.width - 2 * root.padding)
        height: Math.max(0, root.height - y - root.bottomPadding)
        spacing: Theme.gapS
    }
}
