import QtQuick
import "../core"

// The TUI highlight for a row or key a view draws itself (a table row, a bar key, a tile): fill its parent (or a
// background) with it and colour the text with `ink`. Chosen is inverse video (the accent behind accentInk text),
// hovered a faint wash, else nothing. Rows fill their whole height; keys set line to light only one text line,
// centred. Draws nothing in Rack, where views keep their own fills; `ink` is then `text`.
Rectangle {
    id: root
    property bool chosen: false
    property bool hovered: false
    property bool down: false
    // One text line tall and centred, for keys; the whole height for rows.
    property bool line: false
    property color text: Theme.text
    property color accentColor: Theme.accent
    readonly property color ink: Theme.tui && chosen ? Theme.accentInk : text
    readonly property color inkDim: Theme.tui && chosen ? Theme.tint(Theme.accentInk, 0.72) : Theme.textDim
    anchors.left: parent ? parent.left : undefined
    anchors.right: parent ? parent.right : undefined
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    height: !parent ? 0 : line ? Math.min(parent.height, Theme.line + 2) : parent.height
    visible: Theme.tui && (chosen || hovered || down)
    color: chosen ? accentColor : Theme.rowWash(down)
}
