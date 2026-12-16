import QtQuick
import "../core"

// A small key chip in footers and on keyed actions ("Esc", "↵ Open", "L"). Mono for single keys. TUI draws a keycap:
// an 18 px key with a faint fill, a hairline edge and a darker lip along its bottom, the key in text; a word after the
// key ("↵ Open") stands beside the cap in the label's colour; keyOnly puts the whole text on the cap ("Ctrl ↵").
Rectangle {
    id: root
    property string text: ""
    property bool mono: false
    property int textSize: 11
    property color textColor: Theme.tui ? Theme.textDim : Theme.textSecondary
    // TUI: the whole text is the key (a chord such as "Ctrl P"), with no word after the cap.
    property bool keyOnly: false
    // TUI: the key on the cap and the rest of the text after it.
    readonly property string capText: {
        const space = keyOnly ? -1 : text.indexOf(" ");
        return space < 0 ? text : text.slice(0, space);
    }
    readonly property string restText: {
        const space = keyOnly ? -1 : text.indexOf(" ");
        return space < 0 ? "" : text.slice(space + 1);
    }
    implicitWidth: Theme.tui ? cap.width + (restText !== "" ? Math.round(Theme.cell * 0.75) + rest.implicitWidth : 0) : label.implicitWidth + 14
    implicitHeight: Theme.tui ? cap.height : label.implicitHeight + 4
    radius: Theme.tui ? 0 : 6
    color: Theme.tui ? "transparent" : Theme.module
    Accessible.ignored: true
    // A little keycap.
    Raise {
        resting: true
    }
    Label {
        id: label
        visible: !Theme.tui
        anchors.centerIn: parent
        text: root.text
        color: root.textColor
        font.family: root.mono ? Theme.mono : Theme.font
        font.pixelSize: root.textSize
    }
    Rectangle {
        id: cap
        visible: Theme.tui
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(height, Math.ceil(capLabel.implicitWidth) + 8)
        height: Math.max(18, Math.ceil(capLabel.implicitHeight) + 2)
        radius: 4
        color: Theme.tint(Theme.text, 0.06)
        border.width: 1
        border.color: Theme.tint(Theme.text, 0.08)
        // The lip: the cap's bottom edge, darker.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            height: 1
            color: Theme.shade(0.4)
        }
        Label {
            id: capLabel
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1
            text: root.capText
            color: Theme.text
            font.pixelSize: Theme.caption
            elide: Text.ElideNone
        }
    }
    Label {
        id: rest
        visible: Theme.tui && root.restText !== ""
        x: cap.width + Math.round(Theme.cell * 0.75)
        anchors.verticalCenter: parent.verticalCenter
        text: root.restText
        color: root.textColor
        font.pixelSize: Theme.small
        elide: Text.ElideNone
    }
}
