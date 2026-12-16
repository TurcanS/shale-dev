pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"

// Shared shadow for popup notifications and the OSD. Both styles use the same offset.
Loader {
    id: root
    property real radius: Theme.radiusCase
    property bool shown: true
    property real rackBlur: 32
    active: !Theme.lowPower && shown
    sourceComponent: RectangularShadow {
        radius: root.radius
        blur: Theme.tui ? 32 : root.rackBlur
        offset.y: 14
        color: Theme.tui ? Theme.shade(0.55) : Qt.rgba(0, 0, 0, 0.45)
    }
}
