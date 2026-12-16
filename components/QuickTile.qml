import QtQuick
import QtQuick.Layouts
import "../core"

// A 60 px quick tile: a module at rest; "on" is a raised neutral key and fills the glyph tile with the accent. TUI: a
// rounded key outlined in the frame colour with two lines of text, "≋ Wi-Fi / MOLDTELECOM  ›"; "on" is the 14 % accent
// wash with the glyph in the accent (as an "on" Button), and the pointer lays a faint wash on it.
Button {
    id: root
    property string subtitle: ""
    // Split tiles: the body toggles, a trailing chevron segment opens details.
    property string detailHint: ""
    readonly property bool split: detailHint !== ""
    readonly property int detailWidth: Theme.tui ? Theme.cells(3) : 40
    signal detailRequested()
    // Turning on, the glyph tile warms up like an indicator lamp.
    onSelectedChanged: if (selected) lamp.flash()
    // Hovering the chevron segment must not also light up the body it doesn't act on.
    readonly property bool bodyActive: root.down || root.visualFocus || (root.hovered && !(split && detailButton.hovered))
    implicitHeight: Math.max(Theme.tui ? 0 : 60, tileContent.implicitHeight + topPadding + bottomPadding)
    cornerRadius: Theme.tui ? Theme.radiusKey : Theme.radiusTile
    padding: Theme.tui ? Theme.cell : Theme.gapM
    topPadding: Theme.tui ? Theme.lines(0.25) : Theme.gapS
    bottomPadding: Theme.tui ? Theme.lines(0.25) : Theme.gapS
    rightPadding: split ? detailWidth + (Theme.tui ? 0 : Theme.gapS) : Theme.tui ? Theme.cell : Theme.gapM
    background: Rectangle {
        radius: root.cornerRadius
        color: Theme.tui ? (root.selected ? Theme.accentSoft : root.bodyActive ? Theme.rowWash(root.down) : "transparent")
             : root.selected ? Theme.raised : root.bodyActive ? Theme.mix(Theme.module, Theme.text, 0.05) : Theme.module
        border.width: Theme.tui && !root.selected ? 1 : 0
        border.color: Theme.frameColor
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        Raise {
            resting: !root.selected
            sunk: root.sunk
        }
        // Hover on an "on" tile: a light wash over the raised key.
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            visible: root.selected
            color: Theme.keyWash(root.down)
            opacity: root.bodyActive ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
    }
    contentItem: RowLayout {
        // Named: contentItem is created late, and a binding through it doesn't see later size changes.
        id: tileContent
        opacity: root.enabled ? 1 : Theme.disabledOpacity
        spacing: Theme.tui ? Theme.cell : Theme.gapM
        GlyphTile {
            size: Theme.tui ? Theme.cells(2) : 36
            Layout.alignment: Theme.tui ? Qt.AlignTop : Qt.AlignVCenter
            glyph: root.glyph
            selected: root.selected
            WarmUp {
                id: lamp
                anchors.fill: parent
                radius: parent.radius
                peak: 0.4
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Label {
                text: root.text
                color: Theme.tui && !root.selected && !root.bodyActive ? Theme.textSecondary : Theme.text
                font.pixelSize: Theme.body
                font.weight: Theme.tui && !root.selected ? Font.Normal : Font.DemiBold
                Layout.fillWidth: true
            }
            Label {
                visible: root.subtitle !== ""
                text: root.subtitle
                color: root.selected && !Theme.tui ? Theme.mix(Theme.textSecondary, Theme.text, 0.4) : Theme.textDim
                font.pixelSize: Theme.small
                Layout.fillWidth: true
            }
        }
    }
    // Hairline between the two targets; hidden while either side is highlighted.
    Rectangle {
        visible: root.split && !Theme.tui
        x: root.width - root.detailWidth
        anchors.verticalCenter: parent.verticalCenter
        width: 1
        height: parent.height * 0.46
        color: Theme.text
        opacity: detailButton.hovered || detailButton.down || root.bodyActive ? 0 : 0.10
        Behavior on opacity { NumberAnimation { duration: Theme.fast } }
    }
    Button {
        id: detailButton
        visible: root.split
        enabled: root.split
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: root.detailWidth
        glyph: "chevron"
        hint: root.detailHint
        padding: 0
        scale: 1
        pressDepth: 0
        onClicked: root.detailRequested()
        // A translucent tint reads correctly on both the neutral and the selected tile colors.
        background: Rectangle {
            radius: root.cornerRadius
            topLeftRadius: 0
            bottomLeftRadius: 0
            color: Theme.text
            opacity: detailButton.down ? (Theme.tui ? 0.06 : 0.12) : detailButton.hovered || detailButton.visualFocus ? (Theme.tui ? 0.035 : 0.06) : 0
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
        contentItem: Item {
            Icon {
                anchors.centerIn: parent
                name: "chevron"
                size: 16
                color: Theme.tui ? (detailButton.hovered || detailButton.visualFocus ? Theme.text : Theme.textDim) : root.selected ? Theme.accentText : Theme.text
                opacity: Theme.tui || detailButton.hovered || detailButton.visualFocus ? 1 : 0.7
                Behavior on opacity { NumberAnimation { duration: Theme.fast } }
            }
        }
    }
}
