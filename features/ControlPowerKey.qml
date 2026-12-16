import QtQuick
import "../core"
import "../components" as C

// A 44 px key in the power row (Rack; TUI's footer has keycaps). TUI: a rounded key that lights under the pointer,
// washed with the accent while armed (selected).
C.Button {
    id: powerKey
    implicitHeight: Theme.tui ? Theme.controlHeight : 44
    labelSize: Theme.label
    cornerRadius: Theme.radiusCard
    background: Rectangle {
        radius: powerKey.cornerRadius
        color: Theme.tui ? (powerKey.selected ? Theme.accentSoft : powerKey.engaged ? powerKey.wash : "transparent") : powerKey.selected ? Theme.raised : powerKey.hovered || powerKey.down || powerKey.visualFocus ? Theme.mix(Theme.module, Theme.text, 0.05) : Theme.module
        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        C.Raise {
            resting: !powerKey.selected
            sunk: powerKey.sunk
        }
    }
}
