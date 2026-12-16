import QtQuick
import "../core"

// The TUI highlight for a row or key a view draws itself (a table row, a bar key, a tile): fill its parent (or a
// background) with it and colour the text with `ink` / `inkDim`. Chosen is a terminal list's highlight: a line a few
// percent lighter than the case (Theme.lineSelected) under accent text; hovered a fainter wash, else nothing. Inverse
// is the primary key while engaged (a view-drawn key's Button.inverse): the accent behind accentInk text. Rows fill
// their whole height; keys set line to light only one text line, centred. Draws nothing in Rack, where views keep
// their own fills; `ink` is then `text`.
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
    height: !parent ? 0 : line ? Math.min(parent.height, Theme.line + 2) : parent.height
    visible: Theme.tui && (inverse || chosen || hovered || down)
    color: inverse ? Theme.accent : chosen ? (hovered || down ? Theme.mix(Theme.lineSelected, Theme.text, 0.03) : Theme.lineSelected)
         : Theme.rowWash(down)
}
