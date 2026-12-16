import QtQuick
import QtQuick.Effects
import "../core"

// The 40×22 switch: a key-coloured track that turns accent, with a light knob. The knob clicks over past a detent,
// and the track warms up like a lamp as it turns on. Used by Switch (module headers) and Toggle (rows). TUI draws a
// smaller 26×14 sliding switch centred in the same box: a track on trackColor (accent at 30 % while on), a 10 px knob
// in textDim that slides over and turns accent with a soft glow (no glow when effects are trimmed or motion reduced).
// TUI's knob snaps across in a short crisp step with no overshoot (instant under Calm and when effects are trimmed).
Rectangle {
    id: root
    property bool on: false
    // Hovered, focused or pressed: the "off" track lightens.
    property bool hot: false
    implicitWidth: 40
    implicitHeight: 22
    radius: Theme.round(22)
    color: Theme.tui ? "transparent" : on ? Theme.accent : hot ? Theme.keyHover : Theme.key
    Behavior on color {
        ColorAnimation {
            duration: Theme.slide
        }
    }
    onOnChanged: if (on) lamp.flash()
    WarmUp {
        id: lamp
        visible: !Theme.tui && opacity > 0
        anchors.fill: parent
        radius: parent.radius
        peak: 0.3
    }
    Rectangle {
        id: track
        visible: Theme.tui
        anchors.centerIn: parent
        width: 26
        height: 14
        radius: 7
        color: root.on ? Theme.switchOn : root.hot ? Theme.mix(Theme.trackColor, Theme.text, 0.06) : Theme.trackColor
        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        RectangularShadow {
            anchors.fill: tuiKnob
            visible: root.on && Theme.glows
            radius: tuiKnob.radius
            blur: 6
            color: Theme.accentGlow
        }
        Rectangle {
            id: tuiKnob
            x: root.on ? 14 : 2
            y: 2
            width: 10
            height: 10
            radius: 5
            color: root.on ? Theme.accent : root.hot ? Theme.textSecondary : Theme.textDim
            Behavior on x {
                NumberAnimation {
                    duration: Motion.tuiT.knob
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.tuiEase
                }
            }
        }
    }
    Rectangle {
        visible: !Theme.tui
        x: root.on ? 21 : 3
        y: 3
        width: 16
        height: 16
        radius: 8
        color: Theme.knob
        Detent on x {
            overshoot: 1.4
        }
    }
}
