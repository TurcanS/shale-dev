import QtQuick
import "../core"

// The TUI highlight for a row or key a view draws itself (a table row, a bar key, a tile): fill its parent (or a
// background) with it and colour the text with `ink` / `inkDim`. Chosen is the list cursor: an accent wash
// (Theme.lineSelected) with a 2 px accent edge at the left under accent text; hovered a faint grey wash, else nothing.
// Inverse is a primary key (a view-drawn key's Button.inverse): the accent behind accentInk text. Rows fill their
// whole height; keys set line to light only one text line, centred, and get no edge. Draws nothing in Rack, where
// views keep their own fills; `ink` is then `text`.
Rectangle {
    id: root
    property bool chosen: false
    property bool hovered: false
    property bool down: false
    property bool inverse: false
    // One text line tall and centred, for keys; the whole height for rows.
    property bool line: false
    property color text: Theme.text
    readonly property color ink: !Theme.tui ? text : inverse ? Theme.accentInk : chosen ? Theme.accentText : text
    readonly property color inkDim: Theme.tui && inverse ? Theme.tint(Theme.accentInk, 0.72) : Theme.textDim
    anchors.left: parent ? parent.left : undefined
    anchors.right: parent ? parent.right : undefined
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    height: !parent ? 0 : line ? Math.min(parent.height, Theme.line + 6) : parent.height
    visible: Theme.tui && (inverse || chosen || hovered || down)
    radius: Theme.radiusKey
    color: inverse ? (hovered || down ? Theme.accentHover : Theme.accent) : chosen ? (down ? Theme.tint(Theme.accent, 0.16) : Theme.lineSelected)
         : Theme.rowWash(down)
    Rectangle {
        visible: root.chosen && !root.inverse && !root.line
        width: 2
        height: parent.height
        radius: 1
        color: Theme.accent
    }
}
