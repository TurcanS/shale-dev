pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"

// A bar counted in character cells: one text line tall, a 4 px rounded track (Theme.trackColor) with the filled part
// over it in `color`, or a second → accent gradient with `gradient`, and a soft glow with `glow` (none when effects
// are trimmed). A fixed bar is `cells` long, one without fills its width, and the fill is exact to the pixel.
// Horizontal by default (meters, rings and level bars in TUI); vertical fills a 4 px column from the bottom, for
// level columns. Centred bars (a pan) fill from a tick in the middle, to the left for a negative value. It only
// draws; a control that moves it sits on top. Works in either style; Rack only uses it when asked.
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
    property bool gradient: false
    property bool glow: false
    property int textSize: Theme.body
    // The track's and fill's thickness.
    property real thickness: 4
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
    // TUI: a new value fills or empties cell by cell (C.Tick); at rest the fill is exact again. Rack draws the level.
    property real ticked: level
    Tick on ticked {}
    readonly property real drawnLevel: {
        if (Math.abs(ticked - level) < 0.0005)
            return level;
        const steps = Math.max(1, length / (vertical ? lineHeight : cell));
        return Math.max(0, Math.min(1, Math.round(ticked * steps) / steps));
    }
    implicitWidth: vertical ? cell : (cells > 0 ? cells : 10) * cell
    implicitHeight: vertical ? (cells > 0 ? cells : 4) * lineHeight : lineHeight
    // Horizontal: the track across the whole length, the fill over it from the start (or from the middle).
    Item {
        visible: !root.vertical
        width: root.length
        height: root.thickness
        anchors.verticalCenter: parent.verticalCenter
        Rectangle {
            anchors.fill: parent
            radius: height / 2
            color: root.trackColor
        }
        Rectangle {
            visible: root.centered
            x: Math.round(parent.width / 2)
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: root.thickness + 6
            color: root.trackColor
        }
        Loader {
            anchors.fill: fill
            active: root.glow && fill.visible && Theme.glows
            sourceComponent: RectangularShadow {
                radius: fill.radius
                blur: 8
                color: Theme.tint(root.color, 0.45)
            }
        }
        Rectangle {
            id: fill
            readonly property real half: Math.round(parent.width / 2)
            readonly property real span: root.centered ? Math.round(root.drawnLevel * half) : Math.round(root.drawnLevel * parent.width)
            visible: span > 0
            x: !root.centered ? 0 : root.value < 0 ? half - span : half
            width: Math.max(span, root.centered ? 1 : root.thickness)
            height: root.thickness
            radius: height / 2
            color: root.color
            gradient: root.gradient && !Theme.tui ? fillGradient : null
            Gradient {
                id: fillGradient
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: Theme.second }
                GradientStop { position: 1; color: root.color }
            }
        }
    }
    // Vertical: a 4 px track up the middle of the cell, the fill from the bottom.
    Rectangle {
        visible: root.vertical
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        width: root.thickness
        height: root.length
        radius: width / 2
        color: root.trackColor
    }
    Rectangle {
        visible: root.vertical && height > 0
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: root.thickness
        height: Math.round(root.drawnLevel * root.length)
        radius: width / 2
        color: root.color
    }
}
