import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../core"
import "../components" as C

// Shell messages (a saved setting, an error, Undo) in a small card above the bottom edge, one at a time.
PanelWindow {
    id: messageWindow
    // Whether this window's screen is the one toasts show on now.
    property bool target: false
    property string retainedText: ""
    property string retainedKind: "info"
    property var retainedAction: null
    readonly property bool showing: messageWindow.target && ShellState.toast !== "" && !ShellState.locked
    property real reveal: showing ? 1 : 0
    Connections {
        target: ShellState
        function onToastChanged() {
            if (ShellState.toast === "")
                return;
            messageWindow.retainedText = ShellState.toast;
            messageWindow.retainedKind = ShellState.toastKind;
            messageWindow.retainedAction = ShellState.toastAction;
        }
    }
    // Lively and Playful: it rises out of the bottom edge like a tray and seats. Calm keeps the short fade. TUI wipes
    // in from the bottom edge line by line and back out (C.Wipe); a short fade under Calm.
    Behavior on reveal {
        NumberAnimation {
            duration: Motion.tui ? (messageWindow.showing ? Motion.tuiT.wipeIn : Motion.tuiT.wipeOut) : Motion.calm || !messageWindow.showing ? Theme.fast : Motion.ms(320)
            easing.type: Motion.tui ? Easing.Linear : Motion.calm || !messageWindow.showing ? Easing.OutCubic : Easing.BezierSpline
            easing.bezierCurve: Motion.seatCurve(Motion.ov(0.8))
        }
    }
    anchors {
        bottom: true
    }
    margins.bottom: 18
    TextMetrics {
        id: messageMetrics
        font.family: Theme.font
        font.pixelSize: Theme.body
        text: messageWindow.retainedText
    }
    implicitWidth: !screen ? 1 : Math.min(560, screen.width - 40, Math.max(240, messageMetrics.advanceWidth + 100 + (retainedAction ? actionMetrics.advanceWidth + 36 : 0)))
    TextMetrics {
        id: actionMetrics
        font.family: Theme.font
        font.pixelSize: Theme.body
        text: messageWindow.retainedAction ? messageWindow.retainedAction.label : ""
    }
    implicitHeight: Math.max(60, messageLabel.implicitHeight + 24)
    visible: messageWindow.target && !ShellState.locked && reveal > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "shale-message"
    WlrLayershell.layer: WlrLayer.Overlay
    // The same surface as the notification toasts: a tile says what kind of message it is. TUI: a small solid case
    // with the kind's glyph bare (danger for an error, accent for done); it fades without rising.
    Rectangle {
        anchors.fill: parent
        color: Theme.tui ? Theme.caseColor : Theme.module
        opacity: Theme.tui ? wipe.shown : Math.min(1, messageWindow.reveal * (Motion.calm ? 1 : 2))
        transform: Translate { y: Theme.reduced || Theme.tui ? 0 : (1 - messageWindow.reveal) * (Motion.calm ? 6 : 44 * Motion.travel) }
        C.Wipe {
            id: wipe
            progress: messageWindow.reveal
            bottomUp: true
        }
        radius: Theme.tui ? Theme.radiusCase : 14
        border.width: 1
        border.color: messageWindow.retainedKind === "error" ? Theme.dangerLine : Theme.cardEdge
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.tui ? Theme.cells(1.25) : 12
            anchors.rightMargin: Theme.tui ? Math.round(Theme.cell / 2) : 8
            spacing: Theme.tui ? Theme.cell : Theme.gapM
            Rectangle {
                Layout.preferredWidth: Theme.tui ? Theme.cells(2) : 30
                Layout.preferredHeight: 30
                radius: 9
                color: Theme.tui ? "transparent" : messageWindow.retainedKind === "error" ? Theme.dangerSoft : messageWindow.retainedKind === "success" ? Theme.raisedOnKey : Theme.key
                C.Icon {
                    anchors.centerIn: parent
                    name: messageWindow.retainedKind === "error" ? "alert" : messageWindow.retainedKind === "success" ? "check" : "info"
                    color: messageWindow.retainedKind === "error" ? (Theme.tui ? Theme.danger : Theme.dangerText) : messageWindow.retainedKind === "success" ? Theme.accentText : Theme.textSecondary
                }
            }
            C.Label {
                id: messageLabel
                text: messageWindow.retainedText
                Layout.fillWidth: true
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                color: messageWindow.retainedKind === "error" ? Theme.dangerText : Theme.text
            }
            C.Button {
                visible: !!messageWindow.retainedAction
                text: messageWindow.retainedAction ? messageWindow.retainedAction.label : ""
                implicitHeight: Theme.tui ? 24 : 30
                cornerRadius: Theme.tui ? Theme.radiusKey : 8
                labelSize: Theme.tui ? Theme.small : 12
                onClicked: {
                    const action = messageWindow.retainedAction;
                    ShellState.toast = "";
                    if (action)
                        action.run();
                }
            }
            C.Button {
                glyph: "close"
                flat: true
                implicitWidth: Theme.tui ? 24 : 28
                implicitHeight: Theme.tui ? 22 : 28
                foreground: hovered || visualFocus ? Theme.text : Theme.textDim
                hint: "Dismiss message"
                onClicked: ShellState.toast = ""
            }
        }
    }
}
