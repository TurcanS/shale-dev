import QtQuick
import "../core"

// A module: the one surface for cards and groups inside a panel. TUI draws no box of its own: a view frames the group
// with a C.Block (around it, or behind it with anchors.fill and z: -1), so frames are never doubled or nested.
Rectangle {
    color: Theme.tui ? "transparent" : Theme.module
    radius: Theme.radiusModule
}
