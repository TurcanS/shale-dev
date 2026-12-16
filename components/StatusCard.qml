import QtQuick
import QtQuick.Layouts
import "../core"

// A module with a large glyph tile, a headline and an optional level meter (accent from soft to full, danger when low).
// TUI: no box, the glyph and headline on the case, the meter a thin cell bar.
Rectangle {
    id: root
    property string title: ""
    property string subtitle: ""
    property string glyph: "info"
    property real level: -1
    property bool positive: false
    implicitHeight: content.implicitHeight + (Theme.tui ? 0 : 2 * Theme.gapL)
    radius: Theme.radiusModule
    color: Theme.tui ? "transparent" : Theme.module
    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Theme.tui ? 0 : Theme.gapL
        spacing: Theme.tui ? Theme.lines(0.25) : Theme.gapM
        RowLayout {
            spacing: Theme.gapM
            GlyphTile {
                size: Theme.tui ? Theme.cells(3) : 44
                glyph: root.glyph
                positive: root.positive
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: Theme.gapXs
                Label {
                    text: root.title
                    font.pixelSize: root.level >= 0 ? Theme.heading + 6 : Theme.heading
                    font.weight: Theme.tui ? Font.Bold : Theme.titleWeight
                    font.features: {"tnum": 1}
                    Layout.fillWidth: true
                }
                Label {
                    visible: root.subtitle !== ""
                    text: root.subtitle
                    font.pixelSize: Theme.label
                    color: Theme.textDim
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }
        }
        CellBar {
            visible: Theme.tui && root.level >= 0
            Layout.fillWidth: true
            value: root.level
            color: root.level < 0.15 ? Theme.danger : Theme.accent
        }
        Rectangle {
            visible: !Theme.tui && root.level >= 0
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Theme.key
            Rectangle {
                id: levelFill
                readonly property bool low: root.level < 0.15
                width: Math.max(height, parent.width * Math.max(0, Math.min(1, root.level)))
                height: parent.height
                radius: 3
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: levelFill.low ? Theme.dangerSoft : Theme.accentSoft }
                    GradientStop { position: 1; color: levelFill.low ? Theme.danger : Theme.accent }
                }
                Behavior on width { NumberAnimation { duration: Theme.enter; easing.type: Easing.OutCubic } }
            }
        }
    }
}
