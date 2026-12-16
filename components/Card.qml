import QtQuick
import "../core"

// A module: the one surface for cards and groups inside a panel. In TUI an inner frame: the case's own fill inside a
// 1 px rule line.
Rectangle {
    color: Theme.module
    radius: Theme.radiusModule
    border.width: Theme.tui ? 1 : 0
    border.color: Theme.ruleColor
}
