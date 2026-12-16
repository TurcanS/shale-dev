import QtQuick
import QtQuick.Layouts
import "../core"

// What a list says while it has nothing: a glyph, a title and a line about it, centred. TUI: no tile, the glyph alone
// in faint text, the title in a block title's grey and the line under it dim, so an empty block stays quiet.
ColumnLayout {
    id: root
    property string title: "Nothing here yet"
    property string description: ""
    property bool spinning: false
    property string glyph: "grid"
    spacing: Theme.tui ? Theme.lines(0.3) : Theme.gapS
    GlyphTile {
        visible: !Theme.tui
        size: 48
        glyph: root.glyph
        glyphColor: Theme.textDim
        color: Theme.module
        radius: Theme.radiusTile
        Layout.alignment: Qt.AlignHCenter
    }
    Icon {
        visible: Theme.tui
        name: root.glyph
        spinning: root.spinning
        size: Theme.heading
        color: Theme.textFaint
        Layout.alignment: Qt.AlignHCenter
    }
    Label {
        text: root.title
        color: Theme.tui ? Theme.textSecondary : Theme.text
        font.pixelSize: Theme.tui ? Theme.body : Theme.body + 1
        font.weight: Font.DemiBold
        Layout.fillWidth: true
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
    }
    Label {
        visible: root.description !== ""
        text: root.description
        color: Theme.textDim
        font.pixelSize: Theme.tui ? Theme.small : Theme.label
        wrapMode: Text.WordWrap
        horizontalAlignment: Text.AlignHCenter
        Layout.fillWidth: true
    }
}
