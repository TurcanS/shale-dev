pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// A bar counted in character cells, as a terminal draws it: "▕██████▌░░░░▏". The fill is whole blocks with an eighth
// block for the part cell; the rest is the track character. Horizontal by default (meters, sliders, rings and level
// bars in TUI); vertical fills one cell wide from the bottom in eighths of a line, the shape ▁▂▃▄▅▆▇█ make, for level
// columns. Centred bars
// (a pan) fill from the middle in whole cells, to the left for a negative value. It only draws; a control that moves
// it sits on top (SliderRow's Slider). Works in either style; Rack only uses it when asked.
Item {
    id: root
    // 0 … 1, or −1 … 1 when centred.
    property real value: 0
    property bool centered: false
    property bool vertical: false
    // How many cells long; 0 fits as many as the width (the height when vertical) allows.
    property int cells: 0
    property color color: Theme.accent
    property color trackColor: Theme.textFaint
    // The empty part: "░" by default, " " for none.
    property string track: "░"
    // The ends around a horizontal bar: "▕▏" (slim, for sliders), "[]" (for rings and shares) or "" for none.
    property string ends: ""
    property int textSize: Theme.body
    readonly property FontMetrics metrics: FontMetrics {
        font.family: Theme.terminal
        font.pixelSize: root.textSize
    }
    // Read through height: advanceWidth() is a call, and a binding only follows the font through a property.
    readonly property real cell: metrics.height > 0 ? Math.max(1, metrics.advanceWidth("0")) : Theme.cell
    readonly property real lineHeight: Math.max(1, Math.ceil(metrics.height))
    readonly property real endWidth: ends.length === 2 ? 2 * cell : 0
    readonly property int count: cells > 0 ? cells
                               : Math.max(1, Math.floor(vertical ? height / lineHeight : (width - endWidth) / cell))
    // Eighths of the length that are filled.
    readonly property int eighths: Math.round(Math.max(0, Math.min(1, Math.abs(value))) * count * 8)
    implicitWidth: vertical ? cell : (cells > 0 ? cells : 10) * cell + endWidth
    implicitHeight: vertical ? (cells > 0 ? cells : 4) * lineHeight : lineHeight
    function repeat(character, times) {
        return times > 0 ? character.repeat(times) : "";
    }
    // [before (track), fill, after (track)] along the bar.
    readonly property var parts: {
        if (vertical) {
            const full = Math.floor(eighths / 8), part = eighths % 8;
            return [Array(Math.max(0, count - full - (part > 0 ? 1 : 0))).fill(track).join("\n"), "", ""];
        }
        if (centered) {
            const half = Math.floor(count / 2), filled = Math.min(half, Math.round(Math.abs(value) * half));
            return value < 0 ? [repeat(track, half - filled), repeat("█", filled), repeat(track, count - half)]
                             : [repeat(track, count - half), repeat("█", filled), repeat(track, half - filled)];
        }
        const full = Math.floor(eighths / 8), part = eighths % 8;
        const partial = part > 0 ? "▏▎▍▌▋▊▉".charAt(part - 1) : "";
        return ["", repeat("█", full) + partial, repeat(track, count - full - (part > 0 ? 1 : 0))];
    }
    component Cells: Text {
        color: root.trackColor
        font.family: Theme.terminal
        font.pixelSize: root.textSize
        textFormat: Text.PlainText
        lineHeightMode: Text.FixedHeight
        lineHeight: root.lineHeight
    }
    Row {
        visible: !root.vertical
        anchors.verticalCenter: parent.verticalCenter
        Cells { text: root.ends.charAt(0) }
        Cells { text: root.parts[0] }
        Cells { text: root.parts[1]; color: root.color }
        Cells { text: root.parts[2] }
        Cells { text: root.ends.charAt(1) }
    }
    // Vertical: the track as text above, the fill as one block from the bottom in eighths of a line (the same shape
    // the ▁…█ characters make, without the font's gaps between stacked lines).
    Cells {
        visible: root.vertical
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.parts[0]
    }
    Rectangle {
        visible: root.vertical && root.eighths > 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.cell
        height: root.eighths / 8 * root.lineHeight
        color: root.color
    }
}
