import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// Keep the grouped rows and their drop targets together in both styles.
C.Block {
    id: block
    default property alias rows: group.rows
    readonly property alias shown: group.shown
    property color color: Theme.group
    Layout.fillWidth: true
    content: C.Group {
        id: group
        color: Theme.tui ? "transparent" : block.color
    }
}
