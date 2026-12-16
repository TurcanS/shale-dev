import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import "../core"
import "../services"
import "../components" as C

BarLiveChip {
    id: focusButton
    // The bar this item is on: its screen, layout, weather and helpers.
    required property var bar
    shown: Focus.active
    readonly property string remaining: Focus.remainingSeconds < 60 ? Focus.remainingSeconds + "s" : Focus.minutesText(Focus.remainingSeconds)
    hint: "Focus · " + remaining + " left\nClick to end · Scroll to add or take 5 min"
    tooltip: bar.tooltip
    Accessible.name: "Focus, " + remaining + " left"
    onClicked: Focus.end(true)
    WheelHandler {
        property real travelled: 0
        onWheel: event => {
            travelled += event.angleDelta.y;
            const steps = Math.trunc(travelled / 120);
            if (!steps)
                return;
            travelled -= steps * 120;
            Focus.extend(steps > 0 ? 5 : -5);
        }
    }
    contentItem: RowLayout {
        spacing: Theme.tui ? Theme.cell : 6
        // TUI: the focus glyph in place of the ring.
        C.Icon {
            visible: Theme.tui
            name: "focus"
            size: Theme.icon
            color: focusButton.glyphColor
        }
        // The ring empties as the session runs out.
        Shape {
            visible: !Theme.tui
            Layout.preferredWidth: 14
            Layout.preferredHeight: 14
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeColor: Theme.accentLine
                strokeWidth: 2
                fillColor: "transparent"
                PathAngleArc { centerX: 7; centerY: 7; radiusX: 5.5; radiusY: 5.5; startAngle: 0; sweepAngle: 360 }
            }
            ShapePath {
                strokeColor: Theme.accentText
                strokeWidth: 2
                fillColor: "transparent"
                capStyle: ShapePath.RoundCap
                PathAngleArc { centerX: 7; centerY: 7; radiusX: 5.5; radiusY: 5.5; startAngle: -90; sweepAngle: 360 * Focus.progress }
            }
        }
        C.Label {
            text: focusButton.remaining
            color: focusButton.foreground
            font.pixelSize: focusButton.textSize
            font.underline: Theme.tui && focusButton.engaged
            font.weight: Font.DemiBold
            font.features: ({"tnum": 1})
            elide: Text.ElideNone
        }
    }
}
