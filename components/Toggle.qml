pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"

Button {
    id: root
    // Optional second line explaining what the switch does or its current state.
    property string description: ""
    // With a glyph the row becomes a header-style toggle (Wi-Fi, Bluetooth); positive adds a status dot.
    property bool positive: false
    // The setting this switch changes, for the reset key beside its name while it differs from how Shale comes.
    property string settingKey: ""
    // TUI: the switch first and the name after it, on one short line ("● Night light"), as Control's toggles block
    // lists them. Rack ignores it.
    property bool switchFirst: false
    readonly property bool compact: Theme.tui && switchFirst
    // TUI rows on a Group's block: the same side margin and heights as a SettingRow there.
    readonly property bool tuiRow: Theme.tui && !switchFirst
    // Flat inside a Group: no card of its own, only a hover highlight.
    implicitHeight: compact ? Math.max(Theme.lines(1.3), toggleContent.implicitHeight + topPadding + bottomPadding)
                  : tuiRow ? Math.max(glyph !== "" || description !== "" ? Theme.lines(2.6) : Theme.lines(1.9), toggleContent.implicitHeight + topPadding + bottomPadding)
                  : Math.max(glyph !== "" ? 60 : description !== "" ? 58 : Theme.controlLarge + 4, toggleContent.implicitHeight + topPadding + bottomPadding)
    padding: compact ? Math.round(Theme.cell * 0.75) : tuiRow ? Theme.cells(1.25) : Theme.gapL
    leftPadding: compact ? Math.round(Theme.cell * 0.75) : tuiRow ? Theme.cells(1.25) : glyph !== "" ? Theme.gapM : Theme.gapL
    topPadding: compact ? 0 : tuiRow ? Theme.lines(0.35) : Theme.gapS + 2
    bottomPadding: compact ? 0 : tuiRow ? Theme.lines(0.35) : Theme.gapS + 2
    Accessible.role: Accessible.CheckBox
    Accessible.checkable: true
    Accessible.checked: selected
    Accessible.description: description
    // A whole row only gives a little under the pointer.
    scale: down && !Theme.reduced ? Theme.rowPressScale : 1
    pressDepth: 0
    background: Rectangle {
        radius: Theme.tui && (root.compact || root.flat) ? Theme.radiusKey : root.flat ? Theme.radiusTile : Theme.radiusCard
        // TUI: flat or not, a row on its block that washes under the pointer.
        color: root.flat ? (root.hovered || root.visualFocus || root.down ? Theme.rowWash(root.down) : "transparent")
             : Theme.tui ? (root.hovered || root.visualFocus || root.down ? Theme.rowWash(root.down) : "transparent")
             : root.hovered || root.visualFocus || root.down ? Theme.mix(Theme.module, Theme.text, 0.05) : Theme.module
        Behavior on color { ColorAnimation { duration: Theme.fast } }
    }
    contentItem: RowLayout {
        // Named: contentItem is created late, and a binding through it doesn't see later size changes.
        id: toggleContent
        spacing: root.compact ? Theme.cell : Theme.tui ? Theme.cells(2) : Theme.gapL
        Loader {
            active: root.compact
            visible: active
            Layout.preferredWidth: 26
            Layout.preferredHeight: 14
            sourceComponent: SwitchTrack {
                on: root.selected
                hot: root.hovered || root.visualFocus || root.down
                opacity: root.enabled ? 1 : Theme.disabledOpacity
            }
        }
        GlyphTile {
            visible: root.glyph !== ""
            size: Theme.tui ? Theme.cells(2) : 36
            glyph: root.glyph
            positive: root.positive
            selected: root.selected
            opacity: root.enabled ? 1 : Theme.disabledOpacity
            Layout.rightMargin: -Theme.gapXs
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            // The name wraps when the line is too short; the reset key sits right after it while the setting is changed.
            Item {
                Layout.fillWidth: true
                implicitHeight: caption.implicitHeight
                Label {
                    id: caption
                    width: Math.min(implicitWidth, parent.width - (rowReset.visible ? rowReset.width + Theme.gapXs : 0))
                    text: root.text
                    wrapMode: root.compact ? Text.NoWrap : Text.WordWrap
                    font.weight: root.glyph !== "" ? Font.DemiBold : Font.Normal
                    // TUI: the name is grey while off and lights up while on.
                    color: !root.enabled ? Theme.textFaint : Theme.tui && !root.selected && !root.hovered && !root.visualFocus ? Theme.textSecondary : Theme.text
                }
                RowReset {
                    id: rowReset
                    x: caption.width + Theme.gapXs
                    y: Math.round((Math.min(caption.implicitHeight, caption.font.pixelSize * 1.4) - height) / 2)
                    key: root.settingKey
                    name: root.text
                }
            }
            Label {
                visible: root.description !== ""
                text: root.description
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                // Header rows (with a glyph) keep status to one line; setting explanations may wrap.
                maximumLineCount: root.glyph !== "" ? 1 : 3
                elide: Text.ElideRight
                color: Theme.textDim
                font.pixelSize: Theme.small
            }
        }
        SwitchTrack {
            visible: !root.compact
            on: root.selected
            hot: root.hovered || root.visualFocus || root.down
            opacity: root.enabled ? 1 : Theme.disabledOpacity
            Layout.preferredWidth: Theme.tui ? 30 : 40
            Layout.preferredHeight: 22
        }
    }
}
