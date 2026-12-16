import QtQuick
import "../core"

// TUI's print, as a layer effect: "layer.effect: C.Print { progress: p }". The item comes up cell by cell in reading
// order (line after line, each line left to right; columns for a side edge), every cell with text or a line in it
// first as a solid block in the accent, then through the shade glyphs ▓ ▒ ░ to what it really shows, like a terminal
// writing it out. Run backwards it goes out the same way. Turn the layer on only while it runs (shaders/print.frag).
ShaderEffect {
    property var source
    // 0: nothing shown, 1: the item as it is.
    property real progress: 1
    // "top", "bottom", "left", "right", or "scatter" (every cell in its own turn).
    property string from: "top"
    // Blocks keep to the item's own shape (a rounded card); off, a cell with ink fills whole (text on a clear page).
    property bool keepShape: true
    // The area the print order is laid out over, when the item is still growing into it (a case drawing in).
    property size span: Qt.size(width, height)
    property real cellWidth: Theme.cell
    property real cellHeight: Theme.line
    property color color: Theme.accent
    readonly property real edge: Math.max(0, ["top", "bottom", "left", "right", "scatter"].indexOf(from))
    readonly property real clipShape: keepShape ? 1 : 0
    readonly property size area: Qt.size(width, height)
    readonly property size cell: Qt.size(Math.max(1, cellWidth), Math.max(1, cellHeight))
    readonly property vector4d tint: Qt.vector4d(color.r * 0.8, color.g * 0.8, color.b * 0.8, 0.8)
    fragmentShader: "../assets/shaders/print.frag.qsb"
}
