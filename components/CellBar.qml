pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// A bar counted in character cells, drawn the quiet way a terminal tool draws it: one text line tall, a thin accent
// line for the filled part over a 1 px dim line for the rest, "━━━━━━━━━━──────". No block textures, no ends; a
// fixed bar is `cells` long, one without fills its width, and the fill is exact to the pixel. Horizontal by default (meters, sliders, rings and level bars
// in TUI); vertical fills one cell wide from the bottom, the shape ▁▂▃▄▅▆▇█ make, for level columns. Centred bars (a
// pan) fill from a tick in the middle, to the left for a negative value. It only draws; a control that moves it sits
// on top (SliderRow's Slider). Works in either style; Rack only uses it when asked.
Item {
    id: root
    // 0 … 1, or −1 … 1 when centred.
    property real value: 0
    property bool centered: false
    property bool vertical: false
    // How many cells long; 0 fits as many as the width (the height when vertical) allows.
    property int cells: 0
    property color color: Theme.accent
    property color trackColor: Theme.trackColor
    property int textSize: Theme.body
    // The filled line's thickness; the track is always 1 px.
    property real thickness: Math.max(2, Math.round(lineHeight * 0.16))
    readonly property FontMetrics metrics: FontMetrics {
        font.family: Theme.terminal
        font.pixelSize: root.textSize
    }
    // Read through height: advanceWidth() is a call, and a binding only follows the font through a property.
    readonly property real cell: metrics.height > 0 ? Math.max(1, metrics.advanceWidth("0")) : Theme.cell
    readonly property real lineHeight: Math.max(1, Math.ceil(metrics.height))
    // A bar given a size by its layout runs its whole length, so a slider's pointer and fill stay in step.
    readonly property real length: cells > 0 ? Math.round(cells * (vertical ? lineHeight : cell)) : vertical ? height : width
    readonly property real level: Math.max(0, Math.min(1, Math.abs(value)))
    implicitWidth: vertical ? cell : (cells > 0 ? cells : 10) * cell
    implicitHeight: vertical ? (cells > 0 ? cells : 4) * lineHeight : lineHeight
    // Horizontal: the track across the whole length, the fill over it from the start (or from the middle).
    Item {
        visible: !root.vertical
        width: root.length
        height: Math.max(root.thickness, 1)
        anchors.verticalCenter: parent.verticalCenter
        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 1
            color: root.trackColor
        }
        Rectangle {
            visible: root.centered
            x: Math.round(parent.width / 2)
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: root.thickness + 4
            color: root.trackColor
        }
        Rectangle {
            readonly property real half: Math.round(parent.width / 2)
            readonly property real span: root.centered ? Math.round(root.level * half) : Math.round(root.level * parent.width)
            visible: span > 0
            x: !root.centered ? 0 : root.value < 0 ? half - span : half
            width: span
            height: root.thickness
            anchors.verticalCenter: parent.verticalCenter
            color: root.color
        }
    }
    // Vertical: a 1 px track up the middle of the cell, the fill a cell-wide block from the bottom.
    Rectangle {
        visible: root.vertical
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: 1
        height: root.length
        color: root.trackColor
    }
    Rectangle {
        visible: root.vertical && height > 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.round(root.cell * 0.7)
        height: Math.round(root.level * root.length)
        color: root.color
    }
}
