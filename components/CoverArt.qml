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
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: Theme.mix(Theme.accent, Theme.caseColor, 0.4) }
            GradientStop { position: 1; color: Theme.mix(Theme.second, Theme.caseColor, 0.45) }
        }
    }
    // The placeholder's light spot, up and to the left.
    Rectangle {
        visible: Theme.tui && !root.ready
        x: -width * 0.2
        y: -height * 0.2
        width: root.width
        height: root.height
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0; color: Theme.tint(Theme.mix(Theme.accent, Theme.knob, 0.2), 0.7) }
            GradientStop { position: 0.7; color: Theme.tint(Theme.accent, 0) }
        }
    }
    Icon {
        anchors.centerIn: parent
        visible: !root.ready && !Theme.tui
        name: "music"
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
