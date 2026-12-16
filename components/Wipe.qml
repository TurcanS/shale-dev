pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"

// TUI's line wipe for toasts and the OSD: "C.Wipe { progress: reveal; edge: "top" }" inside the thing it wipes (the
// target; its parent must not be a layout). While progress is between 0 and 1 the target shows only the part from
// its edge to the wipe line, in whole text lines (whole cells for a side edge), so it draws in from that edge like
// terminal output and goes the same way back. Only Lively and Playful TUI wipe; otherwise nothing is masked and the
// view's fade runs. This item is the mask: it moves beside the target (as PanelHost's iris mask sits beside the
// case), and the target's layer and mask pass exist only while the wipe moves.
Item {
    id: root
    property Item target: null
    property real progress: 1
    // The edge it draws in from: "top", "bottom", "left" or "right".
    property string edge: "top"
    readonly property bool active: Motion.tuiFull && !!target && progress > 0 && progress < 1
    readonly property bool across: edge === "left" || edge === "right"
    readonly property real shown: across ? Motion.steps(width * progress, Theme.cell) : Motion.steps(height * progress, Theme.line)
    x: target ? target.x : 0
    y: target ? target.y : 0
    width: target ? target.width : 0
    height: target ? target.height : 0
    visible: false
    // Kept rendered in Lively and Playful TUI, so its first frame is ready the moment a wipe starts.
    layer.enabled: Motion.tuiFull && !!target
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
        const host = target || parent;
        if (!host || !host.parent)
            return;
        target = host;
        parent = host.parent;
        host.layer.effect = effect;
        host.layer.enabled = Qt.binding(() => root.active);
    }
}
