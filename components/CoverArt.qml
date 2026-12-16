import QtQuick
import Quickshell.Widgets
import "../core"

// Rounded album cover with a music glyph while the image is missing or loading. TUI: radius 6, and while there is no
// image a placeholder in the accent's colours (accent to second, with a light spot) instead of the glyph.
ClippingRectangle {
    id: root
    property string source: ""
    property int glyphSize: Math.max(10, Math.round(width * 0.45))
    readonly property bool ready: cover.status === Image.Ready
    radius: Theme.tui ? Theme.radiusKey + 1 : Math.round(width / 5)
    color: Theme.keyTile
    Rectangle {
        anchors.fill: parent
        visible: Theme.tui && !root.ready
        color: Theme.raised
    }
    Icon {
        anchors.centerIn: parent
        visible: !root.ready
        name: "music"
        spinning: cover.status === Image.Loading
        size: root.glyphSize
        color: Theme.textDim
    }
    Image {
        id: cover
        anchors.fill: parent
        source: root.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        // Covers are drawn small; decode at twice the size for HiDPI without holding full images.
        sourceSize.width: root.width * 2
        sourceSize.height: root.height * 2
        opacity: root.ready ? 1 : 0
        Behavior on opacity {
            NumberAnimation {
                duration: Theme.fast
            }
        }
    }
}
