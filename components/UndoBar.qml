pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../core"
import "." as C

// Floats 14 px above the bottom of a panel after something was removed: what went, and Undo for a few seconds.
// show(text) opens it (again); undone() fires on Undo, expired() when it goes without one. Resting the pointer on it
// holds it open. Anchor it to the bottom of the page; it ignores the pointer while hidden.
Item {
    id: root
    property string text: ""
    property int timeout: 5000
    property bool open: false
    signal undone()
    signal expired()
    function show(message) {
        text = message;
        open = true;
        timer.restart();
    }
    function close() {
        open = false;
        timer.stop();
    }
    implicitHeight: Theme.tui ? Theme.lines(2) : 44
    visible: reveal > 0
    enabled: open
    z: 5
    property real reveal: open ? 1 : 0
    Behavior on reveal {
        NumberAnimation {
            duration: Theme.tui ? Theme.fast : root.open ? Theme.panelEnter : Theme.panelLeave
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.easeOut
        }
    }
    opacity: reveal
    transform: Translate {
        y: (1 - root.reveal) * Theme.panelRise
    }
    Timer {
        id: timer
        interval: root.timeout
        onTriggered: {
            root.open = false;
            root.expired();
        }
    }
    HoverHandler {
        onHoveredChanged: if (hovered)
            timer.stop();
        else if (root.open)
            timer.restart()
    }
    Loader {
        anchors.fill: bar
        active: !Theme.lowPower && !Theme.tui
        sourceComponent: RectangularShadow {
            radius: bar.radius
            blur: 24
            offset.y: 10
            color: Qt.rgba(0, 0, 0, 0.45)
        }
    }
    Rectangle {
        id: bar
        anchors.fill: parent
        radius: Theme.radiusCard
        // TUI: a framed line a step above the case, like a tooltip.
        color: Theme.keySelected
        border.width: Theme.tui ? 1 : 0
        border.color: Theme.frameColor
        Accessible.role: Accessible.StatusBar
        Accessible.name: root.text
        // Takes the clicks that miss Undo, so they don't reach the rows underneath.
        MouseArea {
            anchors.fill: parent
        }
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.tui ? Theme.cells(1.25) : 14
            anchors.rightMargin: Theme.tui ? Math.round(Theme.cell / 2) : 6
            spacing: Theme.gapS
            C.Label {
                text: root.text
                font.pixelSize: Theme.label
                Layout.fillWidth: true
            }
            C.Button {
                id: undoKey
                text: "Undo"
                // TUI: an outlined key; the word in the accent, the one thing here to do.
                flat: !Theme.tui
                bracketed: true
                labelSize: Theme.label
                implicitHeight: Theme.tui ? 24 : 32
                cornerRadius: Theme.tui ? Theme.radiusKey : 8
                foreground: Theme.accentText
                onClicked: {
                    root.close();
                    root.undone();
                }
            }
        }
    }
}
