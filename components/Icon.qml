pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import QtQuick.Window
import "../core"
import "../core/icons.js" as Icons
import "../core/glyphs.js" as Glyphs

// An outline glyph from assets/icons, drawn as vector paths in any colour. Not an Image: Qt's image loader sends
// data: URLs through its network stack, and every loader thread then sets up TLS. In the TUI style the same name is
// drawn as a text character from core/glyphs.js, in the same box and colour; names without one keep the line icon.
Item {
    id: root
    property string name: "grid"
    property bool spinning: false
    readonly property bool showSpinner: Theme.tui && spinning
    property int size: Theme.icon
    property color color: Theme.text
    readonly property string character: Theme.tui ? Glyphs.glyph(name) : ""
    readonly property var layers: character !== "" ? [] : Icons.shapes[name] || []
    width: size
    height: size
    implicitWidth: size
    implicitHeight: size
    component Layer: ShapePath {
        id: layer
        property var source: null
        // Scaled here rather than with an item transform, which clipping ancestors don't always honour.
        scale: Qt.size(root.size / 24, root.size / 24)
        strokeWidth: source ? source.w * root.size / 24 : 0
        strokeColor: source ? Qt.rgba(root.color.r, root.color.g, root.color.b, root.color.a * source.o) : "transparent"
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        joinStyle: ShapePath.RoundJoin
        PathSvg { path: layer.source ? layer.source.d : "" }
    }
    Loader {
        active: root.character !== "" && !root.showSpinner
        anchors.centerIn: parent
        width: root.size
        height: root.size
        sourceComponent: Text {
            text: root.character
            color: root.color
            font.family: Theme.terminal
            font.pixelSize: root.size
            // A wide fallback glyph shrinks to the box rather than spill over its neighbours.
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: Math.max(6, Math.round(root.size * 0.6))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            textFormat: Text.PlainText
        }
    }
    Loader {
        active: root.showSpinner
        anchors.centerIn: parent
        width: root.size
        height: root.size
        sourceComponent: Spinner {
            font.pixelSize: root.size
            color: Qt.colorEqual(root.color, Theme.accentInk) ? Theme.accentInk : Theme.accent
        }
    }
    Shape {
        anchors.fill: parent
        visible: root.character === "" && !root.showSpinner
        preferredRendererType: Shape.CurveRenderer
        // Qt's software renderer draws shapes past their ancestors' clip; a layer is an ordinary texture it clips.
        // Only at a scale of 1: with fractional or double scaling the software renderer draws the shape off the
        // layer's texture, cutting the icon or losing it.
        layer.enabled: root.character === "" && GraphicsInfo.api === GraphicsInfo.Software && Screen.devicePixelRatio === 1
        Layer { source: root.layers[0] || null }
        Layer { source: root.layers[1] || null }
        Layer { source: root.layers[2] || null }
    }
}
