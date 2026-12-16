import QtQuick
import "../../core"

// TUI's "on": inverse video, a line of the accent (or danger) behind accentInk text. Put it inside a control's
// background; it fills the control's width at one text line's height, centred, so a tall key still reads as a lit
// line of text rather than a block. Taller rows set fillHeight.
Rectangle {
    property bool shown: false
    property bool fillHeight: false
    anchors.verticalCenter: parent ? parent.verticalCenter : undefined
    width: parent ? parent.width : 0
    height: !parent ? 0 : fillHeight ? parent.height : Math.min(parent.height, Theme.line + 2)
    color: Theme.accent
    visible: shown && Theme.tui
}
