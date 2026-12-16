pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// What one output shows while locked, in the chosen style. `context` is the shared LockScreen (or a preview
// stand-in). Only counts are shown for notifications; their contents stay private. The TUI style always draws the
// classic layout in its own dress (the lockStyle setting keeps its value for Rack).
Item {
    id: root
    required property var context
    property string screenName: ""
    Loader {
        anchors.fill: parent
        focus: true
        sourceComponent: ShellState.setting("lockStyle") === "classic" || Theme.tui ? classic : particles
    }
    Component {
        id: particles
        LockParticles {
            context: root.context
            screenName: root.screenName
        }
    }
    Component {
        id: classic
        LockClassic {
            context: root.context
            screenName: root.screenName
        }
    }
}
