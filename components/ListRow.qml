import QtQuick
import QtQuick.Layouts
import "../core"

// One row of a list: glyph (or an app image), title, subtitle, a check when selected, and a trailing slot for
// buttons. Children go below the main line (a password field, a confirmation). Rows that only hold buttons set
// interactive: false so the row itself doesn't light up. TUI: no tiles; the chosen row, and the row the keyboard is
// on, take an accent wash (Theme.lineSelected) with a 2 px accent edge at the left and the title in accent text; hover
// is a fainter grey wash. Compact rows are one 24 px line with a dim value and a `›` chevron at the right end.
Button {
    id: root
    property string subtitle: ""
    property string image: ""
    property bool positive: false
    property bool interactive: true
    // Lists on a case (Find): no fill at rest, the subtitle on the title's line, the image inside the tile.
    property bool quiet: false
    property bool inline: false
    property bool tileImage: false
    // A trailing check marks the current choice in single-choice lists.
    property bool checkmark: selected
    // TUI: one short line (Control's connections), a dim value before the trailing slot (accent while lit), a `›`
    // at the end for a row that opens a page, and lit for a thing that is on (glyph and value in the accent).
    property bool compact: false
    property string value: ""
    property bool lit: false
    property bool chevron: false
    property alias trailing: trailingRow.data
    default property alias details: detailColumn.data
    readonly property bool highlighted: interactive && (hovered || down || visualFocus)
    // While the row is hidden its children count as hidden too, so the slots below only judge themselves while
    // the row shows; otherwise a row that starts hidden would keep its slots hidden once it appears.
    function shows(slot) {
        return !root.visible || slot.visibleChildren.length > 0;
    }
    hoverEnabled: interactive
    focusPolicy: interactive ? Qt.StrongFocus : Qt.NoFocus
    implicitHeight: rowContent.implicitHeight + topPadding + bottomPadding
    readonly property bool tight: Theme.tui && compact
    padding: tight ? Math.round(Theme.cell * 0.75) : Theme.tui ? Theme.cell : Theme.gapM - 2
    topPadding: tight ? 0 : 7
    bottomPadding: tight ? 0 : 7
    cornerRadius: Theme.tui ? Theme.radiusKey : Theme.radiusKey + 2
    readonly property bool chosen: selected && interactive
    // TUI: the keyboard's row reads like a chosen one, a list cursor.
    readonly property bool cursor: Theme.tui && interactive && (chosen || visualFocus)
    // TUI motion: the cursor steps over from the row that had it (Motion.cursorFrom) a whole row at a time, and lands
    // as a block (▌) that shrinks back to its 2 px edge, like a terminal cursor.
    onCursorChanged: {
        if (!Theme.tui)
            return;
        if (!cursor) {
            Motion.cursorLeft(root);
            return;
        }
        // Next turn, once the row that lost the cursor has left its mark.
        Qt.callLater(() => {
            const dy = root.cursor ? Motion.cursorFrom(root) : 0;
            if (dy === 0) {
                if (root.cursor && Motion.tuiFull)
                    cursorLand.restart();
                return;
            }
            cursorGlide.stop();
            cursorGlide.from = dy;
            cursorGlide.start();
        });
    }
    onCursorOffsetChanged: if (cursorOffset === 0 && cursor && Motion.tuiFull) cursorLand.restart()
    property real cursorOffset: 0
    NumberAnimation {
        id: cursorGlide
        target: root
        property: "cursorOffset"
        to: 0
        duration: Motion.tuiT.cursor
        easing.type: Easing.BezierSpline
        easing.bezierCurve: Motion.tuiEase
    }
    property bool landing: false
    SequentialAnimation {
        id: cursorLand
        PropertyAction { target: root; property: "landing"; value: true }
        PauseAnimation { duration: 90 }
        PropertyAction { target: root; property: "landing"; value: false }
    }
    readonly property color titleColor: Theme.tui && chosen ? Theme.accentText : Theme.text
    readonly property color subtitleColor: Theme.textDim
    // A whole row only gives a little under the pointer.
    scale: down && !Theme.reduced ? Theme.rowPressScale : 1
    pressDepth: 0
    // A module at rest; the chosen row is a raised neutral key.
    background: Rectangle {
        radius: root.cornerRadius
        color: Theme.tui ? (root.cursor ? "transparent" : root.highlighted ? Theme.rowWash(root.down) : "transparent")
             : root.quiet ? (root.highlighted && !root.selected ? root.wash : "transparent")
             : root.highlighted ? Theme.mix(Theme.module, Theme.text, 0.05) : Theme.module
        Behavior on color { ColorAnimation { duration: Theme.fast } }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: Theme.raised
            visible: !Theme.tui
            opacity: root.selected && root.interactive ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: Theme.fast } }
        }
        Raise {
            shown: root.selected && root.interactive
        }
        // TUI: the cursor, a wash with 2 px of accent inside the row's left end; it glides in from the last row.
        Rectangle {
            visible: Theme.tui && opacity > 0
            // Lively and Playful: in whole rows, so it jumps through the rows between.
            y: Motion.tuiFull && root.height > 0 ? Math.round(root.cursorOffset / root.height) * root.height : root.cursorOffset
            width: parent.width
            height: parent.height
            radius: parent.radius
            opacity: root.cursor ? 1 : 0
            color: root.down ? Theme.tint(Theme.accent, 0.16) : Theme.lineSelected
            // Lively and Playful show it at once (the glide is the motion); Calm fades it.
            Behavior on opacity { NumberAnimation { duration: Motion.tuiFull ? 0 : Theme.fast } }
            Rectangle {
                width: root.landing ? Math.round(Theme.cell * 0.55) : 2
                height: parent.height
                radius: 1
                color: Theme.accent
            }
        }
    }
    contentItem: ColumnLayout {
        // Named: contentItem is created late, and a binding through it doesn't see later size changes.
        id: rowContent
        spacing: Theme.gapS
        opacity: root.enabled ? 1 : Theme.disabledOpacity
        RowLayout {
            Layout.fillWidth: true
            Layout.minimumHeight: root.tight ? Theme.lines(1.3) : 30
            spacing: Theme.tui ? Theme.cell : Theme.gapM
            GlyphTile {
                size: Theme.tui ? Theme.cells(2) : 30
                color: Theme.tui ? "transparent" : selected ? Theme.accent : Theme.keyTile
                glyphColor: Theme.tui ? (root.chosen || root.lit ? Theme.accentText : root.tight ? Theme.textDim : Theme.textSecondary) : selected ? Theme.accentInk : Theme.textSecondary
                visible: root.image === "" || root.tileImage
                glyph: tileIcon.visible ? "" : root.glyph
                selected: root.chosen && !Theme.tui
                positive: root.positive
                Image {
                    id: tileIcon
                    anchors.centerIn: parent
                    visible: root.tileImage && status === Image.Ready
                    source: root.tileImage ? root.image : ""
                    sourceSize.width: 20
                    sourceSize.height: 20
                    width: 20
                    height: 20
                    fillMode: Image.PreserveAspectFit
                }
            }
            Image {
                visible: root.image !== "" && !root.tileImage
                source: root.image
                sourceSize.width: 24
                sourceSize.height: 24
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                Layout.leftMargin: 4
                Layout.rightMargin: 4
                fillMode: Image.PreserveAspectFit
            }
            GridLayout {
                id: titles
                Layout.fillWidth: true
                columns: root.inline ? 2 : 1
                columnSpacing: Theme.gapS
                rowSpacing: 2
                Label {
                    text: root.text
                    color: root.titleColor
                    font.underline: Theme.tui && root.highlighted && !root.chosen
                    font.weight: root.inline || root.selected && root.interactive ? Font.DemiBold : Theme.tui ? Font.Normal : Font.Medium
                    Layout.fillWidth: !root.inline
                    // From the row's own width: bound to the grid's width, it laid the grid out again and again.
                    Layout.maximumWidth: root.inline ? root.availableWidth * 0.6 : Infinity
                }
                Label {
                    visible: root.subtitle !== ""
                    text: root.subtitle
                    color: root.subtitleColor
                    font.pixelSize: root.inline ? Theme.label : Theme.small
                    Layout.fillWidth: true
                }
            }
            Label {
                visible: Theme.tui && root.value !== ""
                text: root.value
                color: root.lit ? Theme.accentText : Theme.textDim
                font.pixelSize: Theme.label
                elide: Text.ElideNone
            }
            Icon {
                visible: root.checkmark
                name: "check"
                color: Theme.accentText
                Layout.rightMargin: trailingRow.visibleChildren.length ? 0 : 4
            }
            RowLayout {
                id: trailingRow
                visible: root.shows(trailingRow)
                spacing: Theme.gapXs
            }
            Label {
                visible: Theme.tui && root.chevron
                text: "›"
                color: root.cursor ? Theme.accentText : root.highlighted ? Theme.textDim : Theme.textFaint
                elide: Text.ElideNone
            }
        }
        ColumnLayout {
            id: detailColumn
            visible: root.shows(detailColumn)
            Layout.fillWidth: true
            spacing: Theme.gapS
        }
    }
}
