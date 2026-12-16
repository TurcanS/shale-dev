import QtQuick
import "../core"

// "C.Tick on value {}": TUI's number and level change. The value runs over to the new one in a short straight line,
// so a number shown with Math.round counts through the values between and a level drawn in cells fills cell by cell.
// Playful counts slower, so it reads; Calm, Reduce motion, power saver and Rack jump.
Behavior {
    enabled: Motion.tuiFull
    NumberAnimation {
        duration: Motion.tuiT.roll
        easing.type: Easing.OutQuad
    }
}
