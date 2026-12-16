pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

// A box with its title on its top edge, the way the TUI style frames a group: a 1 px rounded line (the block radius)
// over an optional fill, the title on a small patch over the top-left edge, an optional dim note and `tools` (small
// keys) on patches over the top-right edge:
//    title ────────────── note  [×]
//   │ content                       │
//   └───────────────────────────────┘
// Like C.Block, for a box that needs a title colour, a fill of its own or tools on its edge (a floating card sets
// `fill` to Theme.caseColor and `inner: false`). Inner boxes take the frame colour, outer ones the same at a step
// brighter. Children stack in a column inside. Works in either style; Rack only uses it when asked.
Item {
    id: root
    property string title: ""
    property string note: ""
    property color titleColor: Theme.textSecondary
    property color noteColor: Theme.textDim
    property int titleSize: Theme.small
    property bool inner: true
    property color lineColor: inner ? Theme.frameColor : Theme.tint(Theme.text, 0.16)
    // Drawn inside the line: "transparent" on a case, Theme.caseColor for a card that floats on its own.
    property color fill: "transparent"
    property real padding: Theme.cells(1.25)
    property real topPadding: Theme.lines(0.6)
    property real bottomPadding: Theme.lines(0.4)
    property alias spacing: body.spacing
    default property alias content: body.data
    property alias tools: toolsRow.data
    // Where the lines run, for things drawn against them.
    readonly property real sideInset: 0
    readonly property real edgeY: Math.round(header.height / 2)
    readonly property real bottomY: height - 1
    // The patches over the line take the fill where there is one, else the block title's patch colour.
    readonly property color patchColor: fill.a > 0.5 ? fill : Theme.legendColor
    implicitWidth: Math.max(header.implicitWidth + 2 * Theme.cells(1.25), body.implicitWidth + 2 * padding)
    implicitHeight: header.height + topPadding + body.implicitHeight + bottomPadding
    Rectangle {
        y: root.edgeY
        width: root.width
        height: Math.max(0, root.height - root.edgeY)
        radius: Theme.radiusModule
        color: root.fill
        border.width: 1
        border.color: root.lineColor
    }
    RowLayout {
        id: header
        x: Theme.cells(1.25)
        width: root.width - 2 * Theme.cells(1.25)
        height: Math.max(Theme.line, implicitHeight)
        spacing: Theme.cell
        Rectangle {
            visible: root.title !== ""
            implicitWidth: Math.ceil(titleLabel.implicitWidth) + Theme.cells(1.5)
            implicitHeight: Math.ceil(titleLabel.implicitHeight * 0.95)
            Layout.maximumWidth: Math.max(0, root.width - 4 * Theme.cell)
            radius: 3
            color: root.patchColor
            Label {
                id: titleLabel
                anchors.centerIn: parent
                width: Math.min(implicitWidth, parent.width - Theme.cells(1.5))
                text: root.title
                color: root.titleColor
                font.pixelSize: root.titleSize
                font.weight: Font.DemiBold
                Accessible.role: Accessible.Heading
            }
        }
        Item {
            Layout.fillWidth: true
        }
        Rectangle {
            visible: root.note !== ""
            implicitWidth: Math.ceil(noteLabel.implicitWidth) + Theme.cells(1.5)
            implicitHeight: Math.ceil(noteLabel.implicitHeight * 0.95)
            radius: 3
            color: root.patchColor
            Label {
                id: noteLabel
                anchors.centerIn: parent
                text: root.note
                color: root.noteColor
                font.pixelSize: Theme.small
                elide: Text.ElideNone
            }
        }
        Rectangle {
            visible: toolsRow.visibleChildren.length > 0
            implicitWidth: toolsRow.implicitWidth + 4
            implicitHeight: toolsRow.implicitHeight
            radius: 3
            color: root.patchColor
            RowLayout {
                id: toolsRow
                anchors.centerIn: parent
                spacing: 0
            }
        }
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
