pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"

// TUI: the soft shadow under a card that floats on its own (a toast, the OSD), a near-black from the backdrop as
// under the panel case, sized for the room a toast window leaves round its card. Fill the card with it (anchors.fill,
// placed before the card). Loaded only while shown and never when effects are trimmed; draws nothing in Rack, where
// the views keep their own shadows.
Loader {
    id: root
    property real radius: Theme.radiusCase
    property bool shown: true
    active: Theme.tui && !Theme.lowPower && shown
    sourceComponent: RectangularShadow {
        radius: root.radius
        blur: 32
        offset.y: 14
        color: Theme.shade(0.55)
    }
}
