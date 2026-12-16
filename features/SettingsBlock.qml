import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// Keep the same rows and drop targets with either Group. Only groups without a title need a separate frame.
Item {
    id: block
    default property alias rows: group.rows
    readonly property alias shown: group.shown
    property string title: ""
    property color color: Theme.group
    readonly property bool framed: "title" in group
    Layout.fillWidth: true
    implicitHeight: group.implicitHeight + group.y + (frame.visible ? frame.bottomPadding : 0)
    C.Block {
        id: frame
        visible: Theme.tui && !block.framed
        anchors.fill: parent
        title: block.title
    }
    C.Group {
        id: group
        x: frame.visible ? frame.padding : 0
        y: frame.visible ? frame.overhang + frame.topPadding : 0
        width: Math.max(0, block.width - 2 * x)
        color: Theme.tui ? "transparent" : block.color
    }
    Binding {
        target: block.framed ? group : null
        property: "title"
        value: block.title
    }
}
