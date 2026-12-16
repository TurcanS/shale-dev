pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../core"
import "../components" as C

// The classic lock screen: the date and a large clock near the top with the glance chips under them, the unlock
// group at the bottom centre, what's playing and the keyboard layout bottom left, the power keys bottom right. TUI (it
// always uses this layout): the date lower case in grey, the clock bold and evenly spaced, nothing rises. Lively and
// Playful TUI print the screen in (C.Print) instead of fading it, and un-print it when it unlocks.
Item {
    id: root
    required property var context
    property string screenName: ""
    property real reveal: 0
    readonly property Translate rise: Translate { y: Theme.reduced || Theme.tui ? 0 : (1 - root.reveal) * 14 }
    readonly property bool canPrint: Motion.tuiFull && GraphicsInfo.api !== GraphicsInfo.Software
    Component.onCompleted: {
        reveal = 1;
        if (canPrint) {
            printed = 0;
            printing.start();
        }
    }
    opacity: canPrint ? 1 : context.unlocking ? 0 : reveal
    property real printed: 1
    onCanPrintChanged: if (!canPrint) {
        printing.stop();
        printed = 1;
    }
    layer.enabled: canPrint && printed < 1
    layer.effect: C.Print {
        progress: root.printed
        keepShape: false
    }
    NumberAnimation {
        id: printing
        target: root
        property: "printed"
        to: root.context.unlocking ? 0 : 1
        duration: root.context.unlocking ? Motion.tuiUnlock : Motion.tuiT.lockIn * 2
    }
    Connections {
        target: root.context
        function onUnlockingChanged() {
            if (!root.context.unlocking) {
                printing.stop();
                root.printed = 1;
            } else if (root.canPrint) {
                printing.restart();
            }
        }
    }
    Behavior on opacity {
        NumberAnimation {
            duration: Theme.tui ? Motion.tuiUnlock : Theme.enter
            easing.type: Easing.OutCubic
        }
    }
    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    LockBackdrop {
        anchors.fill: parent
        screenName: root.screenName
    }

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: Math.round(root.height * 0.145)
        spacing: 6
        transform: root.rise
        C.Label {
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
            color: Theme.tui ? Theme.textSecondary : Theme.tint(Theme.text, 0.85)
            font.pixelSize: 22
            font.weight: Font.Medium
            font.capitalization: Theme.tui ? Font.AllLowercase : Font.MixedCase
            elide: Text.ElideNone
            Layout.alignment: Qt.AlignHCenter
        }
        // A 168 px box with the digits centred in it, as the design's line-height 1. Tabular figures keep the
        // clock from shifting as the minutes change.
        Item {
            implicitWidth: time.implicitWidth
            implicitHeight: 168
            Layout.alignment: Qt.AlignHCenter
            FontMetrics {
                id: timeMetrics
                font: time.font
            }
            C.Label {
                id: time
                // Read through the metrics' font, so it is measured again once the bundled font has loaded.
                readonly property rect digits: timeMetrics.font.family !== "" ? timeMetrics.tightBoundingRect("0123456789") : Qt.rect(0, 0, 0, 0)
                anchors.horizontalCenter: parent.horizontalCenter
                y: Math.round(parent.height / 2 + digits.height / 2 - baselineOffset)
                text: Qt.formatDateTime(clock.date, ShellState.setting("clock24h") ? "HH:mm" : "h:mm")
                font.pixelSize: 168
                font.weight: Theme.tui ? Font.Bold : Font.DemiBold
                font.letterSpacing: Theme.tui ? 0 : -6.7
                font.features: {"tnum": 1}
                elide: Text.ElideNone
            }
        }
        LockStatus {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 12
        }
    }

    LockPrompt {
        id: prompt
        context: root.context
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Math.max(48, Math.round(root.height * 0.133))
        transform: root.rise
    }

    // Bottom left: what's playing (with play/pause and next) and the keyboard layout.
    RowLayout {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: 32
        anchors.bottomMargin: 28
        spacing: 8
        LockMedia {
            maxWidth: Math.max(160, Math.min(360, root.width - 420))
        }
        LockKeyboard {}
    }
    // Top right: AirDrop requests, answered without unlocking.
    LockAirDrop {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.rightMargin: 32
        anchors.topMargin: 28
    }
    LockPower {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 32
        anchors.bottomMargin: 28
        context: root.context
        onReleased: prompt.focusField()
    }
}
