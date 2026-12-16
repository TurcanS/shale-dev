import QtQuick
import QtQuick.Shapes
import "../core"
import "../components" as C

Shape {
    id: signalIcon
    property int bars: 4
    property color color: Theme.text
    implicitWidth: 18
    implicitHeight: 18
    preferredRendererType: Shape.CurveRenderer
    ControlSignalArc { d: Theme.tui ? "" : "M4 9.5a12 12 0 0 1 16 0"; lit: signalIcon.bars >= 4; color: signalIcon.color }
    ControlSignalArc { d: Theme.tui ? "" : "M7 13a7.5 7.5 0 0 1 10 0"; lit: signalIcon.bars >= 3; color: signalIcon.color }
    ControlSignalArc { d: Theme.tui ? "" : "M10 16.5a3 3 0 0 1 4 0"; lit: signalIcon.bars >= 2; color: signalIcon.color }
    ControlSignalArc { d: Theme.tui ? "" : "M12 19.5h.01"; color: signalIcon.color }
    // TUI: the Wi-Fi glyph for the strength, ≋ ≈ ∼, in place of the arcs.
    C.Icon {
        visible: Theme.tui
        anchors.centerIn: parent
        name: signalIcon.bars >= 4 ? "wifi" : signalIcon.bars >= 3 ? "wifi-2" : "wifi-1"
        color: signalIcon.color
    }
}
