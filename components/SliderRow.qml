pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import QtQuick.Layouts
import "../core"
import "." as C

// One level on one line: a 32 px icon key (a mute button when muteable), the name, a 6 px track with a light knob,
// and the value. The fill is the accent; glow draws the volume fill as an accent gradient with a soft glow. TUI draws
// one 26 px line, "♪ volume ━━━━━━━━●─────── 40%": the glyph as a key (a muted one in danger red), the name in eight
// cells, a 4 px track with a second → accent gradient fill and a soft accent glow, a round light knob (always on a
// glow row, else under the pointer or keyboard), the value right-aligned in five cells; muted is a grey fill and
// "muted". Drag, wheel and keys work the same.
RowLayout {
    id: root
    property string title: ""
    property string glyph: "volume"
    property real value: 0
    property real maximum: 1
    // A muteable row turns its icon into a mute toggle; muted keeps the real level visible.
    property bool muteable: false
    property bool muted: false
    property string mutedGlyph: "mute"
    // With a hint, a trailing chevron opens this level's detail page.
    property string detailHint: ""
    // Keeps a chevron's room without one, so values line up under a row that has it.
    property bool alignDetail: false
    // The name beside the track; rows a glyph already names (volume, brightness) can hide it.
    property bool showTitle: title !== ""
    // TUI: a shorter, lower-case name for the column ("bright" for Brightness); the title stays the accessible name.
    property string shortTitle: ""
    property bool glow: false
    signal moved(real value)
    signal iconClicked()
    signal detailRequested()
    spacing: Theme.tui ? Theme.cell : Theme.gapM
    opacity: enabled ? 1 : Theme.disabledOpacity
    Accessible.name: root.title
    Rectangle {
        visible: !root.muteable
        implicitWidth: Theme.tui ? Theme.cells(2) : 32
        implicitHeight: Theme.tui ? Theme.controlSmall : 32
        radius: Theme.radiusKey
        color: Theme.tui ? "transparent" : Theme.key
        C.Icon {
            anchors.centerIn: parent
            name: root.glyph
            color: Theme.tui ? Theme.textDim : Theme.text
        }
    }
    C.Button {
        id: muteButton
        visible: root.muteable
        glyph: root.muted ? root.mutedGlyph : root.glyph
        implicitWidth: Theme.tui ? Theme.cells(2) : 32
        implicitHeight: Theme.tui ? Theme.controlSmall : 32
        padding: Theme.tui ? 0 : 8
        // Muted reads as a soft danger key, whichever glyph it shows; TUI's glyph key lights up under the pointer.
        foreground: root.muted ? (Theme.tui ? Theme.danger : Theme.dangerText) : Theme.tui && !muteButton.engaged ? Theme.textDim : Theme.text
        background: Rectangle {
            radius: Theme.radiusKey
            color: Theme.tui ? (muteButton.engaged ? Theme.keyWash(muteButton.down) : "transparent") : root.muted ? (muteButton.hovered ? Theme.tint(Theme.danger, 0.24) : Theme.dangerSoft) : muteButton.hovered || muteButton.down ? Theme.keyHover : Theme.key
            Behavior on color { ColorAnimation { duration: Theme.fast } }
        }
        hint: (root.muted ? "Unmute " : "Mute ") + root.title.toLowerCase()
        Accessible.role: Accessible.CheckBox
        Accessible.checkable: true
        Accessible.checked: root.muted
        onClicked: root.iconClicked()
    }
    C.Label {
        visible: root.showTitle
        text: Theme.tui && root.shortTitle !== "" ? root.shortTitle : root.title
        color: root.muted ? Theme.textDim : Theme.textSecondary
        font.pixelSize: Theme.label
        // One width for every row, so stacked tracks line up; eight cells in TUI.
        Layout.preferredWidth: Theme.tui ? Theme.cells(8) : 84
    }
    Slider {
        id: slider
        Layout.fillWidth: true
        from: 0
        to: root.maximum
        value: root.value
        stepSize: 0.05
        wheelEnabled: true
        implicitHeight: Theme.tui ? Theme.lines(1.4) : 32
        hoverEnabled: true
        padding: 0
        leftPadding: 0
        rightPadding: 0
        Accessible.name: root.title
        onMoved: root.moved(value)
        // Where the fill and knob are drawn. Dragged, they follow the pointer exactly; a level changed elsewhere (keys,
        // the OSD, another app) swings there like a VU needle and stops at the ends.
        property real shown: visualPosition
        C.Ballistic on shown {
            enabled: !slider.pressed && !Motion.reduced && !Theme.tui
        }
        // TUI: no needle; a level changed elsewhere ticks over (C.Tick), its fill and knob moving in whole cells and
        // its number counting, and lands exact.
        property real ticked: visualPosition
        C.Tick on ticked {
            enabled: Motion.tuiFull && !slider.pressed
        }
        readonly property real tuiDrawn: {
            if (slider.pressed || Math.abs(ticked - visualPosition) < 0.001)
                return visualPosition;
            const cells = Math.max(1, availableWidth / Theme.cell);
            return Math.round(ticked * cells) / cells;
        }
        readonly property real drawn: Math.max(0, Math.min(1, Theme.tui ? tuiDrawn : shown))
        background: Item {
            x: slider.leftPadding
            width: slider.availableWidth
            height: slider.height
            // TUI: a 4 px track, the fill a second → accent gradient with a soft accent glow (grey and plain while
            // muted; no glow when effects are trimmed).
            Rectangle {
                visible: Theme.tui
                y: (parent.height - height) / 2
                width: parent.width
                height: 4
                radius: 2
                color: Theme.trackColor
                RectangularShadow {
                    anchors.fill: tuiFill
                    visible: tuiFill.visible && !root.muted && Theme.glows
                    radius: 2
                    blur: 8
                    color: Theme.tint(Theme.accent, 0.45)
                }
                Rectangle {
                    id: tuiFill
                    visible: slider.drawn > 0.002
                    width: Math.max(height, slider.drawn * parent.width)
                    height: parent.height
                    radius: 2
                    color: root.muted ? Theme.textFaint : Theme.accent
                }
            }
            Rectangle {
                visible: !Theme.tui
                y: (parent.height - height) / 2
                width: parent.width
                height: 6
                radius: 3
                color: Theme.key
                Rectangle {
                    id: fillBar
                    readonly property bool lit: root.glow && !root.muted
                    width: Math.max(height, slider.drawn * parent.width)
                    height: parent.height
                    radius: 3
                    visible: slider.drawn > 0.002
                    color: root.muted ? Theme.textFaint : Theme.accent
                    gradient: lit ? volumeGradient : null
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.fast
                        }
                    }
                    Gradient {
                        id: volumeGradient
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: Theme.accentSoft }
                        GradientStop { position: 1; color: Theme.accent }
                    }
                    // The glow costs a blur pass; power saver goes without it.
                    layer.enabled: lit && !Theme.lowPower && !Theme.tui
                    layer.effect: MultiEffect {
                        shadowEnabled: true
                        shadowColor: Theme.accentGlow
                        shadowBlur: 1
                        blurMax: 12
                        shadowHorizontalOffset: 0
                        shadowVerticalOffset: 0
                    }
                }
            }
        }
        handle: Item {
            x: slider.leftPadding + slider.drawn * (slider.availableWidth - width)
            y: (slider.height - height) / 2
            width: 18
            height: 18
            // TUI: a round light knob with a soft shadow, always on a glow row, else while the level is handled.
            Loader {
                anchors.fill: tuiKnob
                active: tuiKnob.visible
                sourceComponent: RectangularShadow {
                    offset.y: 1
                    radius: tuiKnob.radius
                    blur: 4
                    color: Theme.shade(0.6)
                }
            }
            Rectangle {
                id: tuiKnob
                visible: Theme.tui && !root.muted && (root.glow || slider.hovered || slider.pressed || slider.visualFocus)
                anchors.centerIn: parent
                width: slider.pressed ? 12 : 10
                height: width
                radius: width / 2
                color: Theme.knob
            }
            // A soft shadow under the knob, drawn as a darker disc a pixel lower.
            Rectangle {
                visible: !Theme.tui
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1
                width: knob.width + 2
                height: width
                radius: width / 2
                color: Qt.rgba(0, 0, 0, 0.35)
            }
            C.FocusRing {
                visible: slider.visualFocus
                inset: 3
            }
            Rectangle {
                id: knob
                visible: !Theme.tui
                anchors.centerIn: parent
                width: slider.pressed ? 18 : 16
                height: width
                radius: width / 2
                color: Theme.knob
                Behavior on width {
                    NumberAnimation {
                        duration: Theme.fast
                    }
                }
            }
        }
    }
    C.Label {
        text: root.muted ? (Theme.tui ? "muted" : "Off") : String(Math.round((slider.pressed ? slider.value : Theme.tui ? slider.ticked * root.maximum : root.value) * 100)) + (Theme.tui ? "%" : "")
        color: root.muted ? Theme.textDim : Theme.textSecondary
        font.family: Theme.mono
        font.pixelSize: Theme.small
        font.features: {"tnum": 1}
        horizontalAlignment: Text.AlignRight
        Layout.preferredWidth: Theme.tui ? Theme.cells(5) : 34
    }
    C.Button {
        visible: root.detailHint !== ""
        glyph: "chevron"
        flat: true
        hint: root.detailHint
        implicitWidth: Theme.controlSmall
        implicitHeight: Theme.controlSmall
        Layout.leftMargin: -Theme.gapXs
        Layout.rightMargin: -4
        onClicked: root.detailRequested()
    }
    Item {
        visible: root.alignDetail && root.detailHint === ""
        implicitWidth: Theme.controlSmall
        implicitHeight: Theme.controlSmall
        Layout.leftMargin: -Theme.gapXs
        Layout.rightMargin: -4
    }
}
