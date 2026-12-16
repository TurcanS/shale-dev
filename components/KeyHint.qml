import QtQuick
import "../core"

// A small key chip in footers and on keyed actions ("Esc", "↵ Open", "L"). Mono for single keys. TUI writes it as text:
// "<Esc>", "<↵> Open" (the first word is the key), in textDim.
Rectangle {
    id: root
    property string text: ""
    property bool mono: false
    property int textSize: 11
    property color textColor: Theme.tui ? Theme.textDim : Theme.textSecondary
    readonly property string tuiText: {
        const space = text.indexOf(" ");
        return space < 0 ? "<" + text + ">" : "<" + text.slice(0, space) + ">" + text.slice(space);
    }
    implicitWidth: label.implicitWidth + (Theme.tui ? 0 : 14)
    implicitHeight: label.implicitHeight + (Theme.tui ? 0 : 4)
    radius: Theme.tui ? 0 : 6
    color: Theme.tui ? "transparent" : Theme.module
    Accessible.ignored: true
    // A little keycap.
    Raise {
        resting: true
    }
    Label {
        id: label
        anchors.centerIn: parent
        text: Theme.tui ? root.tuiText : root.text
        color: root.textColor
        font.family: root.mono ? Theme.mono : Theme.font
        font.pixelSize: root.textSize
    }
}
