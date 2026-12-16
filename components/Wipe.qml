pragma ComponentBehavior: Bound
import QtQuick
import "../core"

// TUI's print-in for toasts and the OSD: "C.Wipe { progress: reveal; edge: "top" }" inside the thing it prints (the
// target, by default its parent). While progress is between 0 and 1 the target is written out cell by cell (C.Print):
// its text and lines first as accent blocks that settle through the shade glyphs, and it goes out the same way back.
// It reads like terminal output, line after line from the top; a card at the bottom edge prints from its bottom line
// up (a side edge still prints from the top, so text never comes in backwards). Only Lively and Playful TUI print; otherwise nothing changes and the view's fade runs. The
// target's layer and the shader pass exist only while it moves.
Item {
    id: root
    property Item target: null
    property real progress: 1
    // The edge it comes in at: "top", "bottom", "left" or "right".
    property string edge: "top"
    readonly property bool active: Motion.tuiFull && !!target && progress > 0 && progress < 1
    visible: false
    property Component effect: Print {
        progress: root.progress
        from: root.edge === "bottom" ? "bottom" : "top"
    }
    Component.onCompleted: {
        const host = target || parent;
        if (!host)
            return;
        target = host;
        host.layer.effect = effect;
        host.layer.enabled = Qt.binding(() => root.active);
    }
}
