pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"

// TUI's line wipe for toasts and the OSD: "C.Wipe { target: card; progress: reveal; edge: "top" }" as a child of
// the thing it wipes. While progress is between 0 and 1 the target shows only the part from its edge to the wipe
// line, in whole text lines (whole cells for a side edge), so it draws in from that edge like terminal output and
// goes the same way back. Only Lively and Playful TUI wipe; otherwise nothing is masked and the view's fade runs.
// The mask pass exists only while the wipe moves.
Item {
    id: root
    property Item target: parent
    property real progress: 1
    // The edge it draws in from: "top", "bottom", "left" or "right".
    property string edge: "top"
    readonly property bool active: Motion.tuiFull && progress > 0 && progress < 1
    readonly property bool across: edge === "left" || edge === "right"
    readonly property real shown: across ? Motion.steps(width * progress, Theme.cell) : Motion.steps(height * progress, Theme.line)
    width: target ? target.width : 0
    height: target ? target.height : 0
    visible: false
    layer.enabled: active
    Rectangle {
        x: root.edge === "right" ? root.width - width : 0
        y: root.edge === "bottom" ? root.height - height : 0
        width: root.across ? Math.min(root.width, root.shown) : root.width
        height: root.across ? root.height : Math.min(root.height, root.shown)
        color: "white"
    }
    property Component effect: MultiEffect {
        maskEnabled: true
        maskSource: root
        maskThresholdMin: 0.5
        maskSpreadAtMin: 1
    }
    Component.onCompleted: {
        if (!target)
            return;
        target.layer.effect = effect;
        target.layer.enabled = Qt.binding(() => root.active);
    }
}
