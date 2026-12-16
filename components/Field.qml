pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import "../core"
import "." as C
import "tui" as T

// A text field on a module-coloured key; focus lights its edge with the accent. An optional glyph sits inside at the
// left (a search row's "search"). TUI: a rounded well (radius 5) a step above the case with a frame-colour edge that
// turns to the focused block's accent while typing, the glyph dim, and a blinking block caret.
TextField {
    id: root
    property string glyph: ""
    color: enabled ? Theme.text : Theme.textFaint
    placeholderTextColor: Theme.textFaint
    font.family: Theme.font
    font.pixelSize: Theme.body
    selectionColor: Theme.accentLine
    selectedTextColor: Theme.text
    implicitHeight: Theme.tui ? Theme.controlHeight : Theme.controlLarge
    leftPadding: Theme.tui ? (glyph !== "" ? Theme.cell + Theme.icon + Theme.cell : Theme.cell) : glyph !== "" ? Theme.gapM + Theme.icon + Theme.gapS : Theme.gapM
    rightPadding: Theme.tui ? Theme.cell : Theme.gapM
    selectByMouse: true
    verticalAlignment: TextInput.AlignVCenter
    Accessible.name: placeholderText
    // A wrong entry (a password, a name in use): the field shakes and dies away. Callers say when.
    function shake() {
        shaker.start();
    }
    transform: C.Shake {
        id: shaker
    }
    // Taking focus, the accent edge warms up like a lamp before settling.
    onActiveFocusChanged: if (activeFocus && !Motion.calm) edgeGlow.restart()
    readonly property FontMetrics caretMetrics: FontMetrics {
        font: root.font
    }
    cursorDelegate: Theme.tui ? blockCaret : null
    Component {
        id: blockCaret
        T.Caret {
            width: root.caretMetrics.height > 0 ? Math.max(2, root.caretMetrics.advanceWidth("0")) : Theme.cell
            active: root.cursorVisible
        }
    }
    // A module-coloured key; focus lights its edge with the accent.
    background: Rectangle {
        radius: Theme.radiusKey
        color: Theme.tui ? Theme.well : root.hovered && !root.activeFocus ? Theme.mix(Theme.module, Theme.text, 0.04) : Theme.module
        border.width: 1
        border.color: Theme.tui ? (root.activeFocus ? Theme.frameFocused : root.hovered ? Theme.tint(Theme.text, 0.18) : Theme.frameColor)
                    : root.activeFocus ? Theme.accentLine : "transparent"
        Behavior on color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
        Behavior on border.color {
            ColorAnimation {
                duration: Theme.fast
            }
        }
    }
    Rectangle {
        id: edge
        anchors.fill: parent
        radius: Theme.radiusKey
        color: "transparent"
        border.width: 1.5
        border.color: Theme.accent
        opacity: 0
        visible: opacity > 0
        SequentialAnimation {
            id: edgeGlow
            NumberAnimation { target: edge; property: "opacity"; from: 0; to: 0.9; duration: Motion.ms(80); easing.type: Easing.OutQuad }
            NumberAnimation { target: edge; property: "opacity"; to: 0; duration: Motion.ms(320); easing.type: Easing.InOutQuad }
        }
    }
    C.Icon {
        visible: root.glyph !== ""
        anchors.left: parent.left
        anchors.leftMargin: Theme.tui ? Theme.cell : Theme.gapM
        anchors.verticalCenter: parent.verticalCenter
        name: root.glyph
        color: Theme.tui && root.activeFocus ? Theme.accentText : Theme.textDim
    }
    // Reached with Tab: the same 2 px ring as every other control (search fields that open focused keep their edge).
    // TUI: the lit edge already shows it.
    C.FocusRing {
        visible: !Theme.tui && root.activeFocus && (root.focusReason === Qt.TabFocusReason || root.focusReason === Qt.BacktabFocusReason)
        radius: Theme.radiusKey
    }
}
