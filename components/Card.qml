import QtQuick
import "../core"

// A module: the one surface for cards and groups inside a panel. TUI draws no box at all: the module's rows sit on
// the case, and a blank line (or a dim SectionHeader) sets it apart. A group that really needs a box takes a C.Frame.
Rectangle {
    color: Theme.tui ? "transparent" : Theme.module
    radius: Theme.radiusModule
}
