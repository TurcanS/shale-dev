import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// The unlock group both styles show at the bottom centre: your picture, a greeting, the password field and the
// status line under it. A wrong password shakes the field; reduced motion keeps only its red edge and the message.
// TUI: the greeting at the prompt, "❯ welcome back", in bold lower case.
ColumnLayout {
    id: root
    required property var context
    // Any key reaching the field, for styles that wake on activity.
    signal keyPressed()
    function focusField() {
        field.focusField();
    }
    width: 340
    spacing: 12
    LockAvatar {
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 64
        Layout.preferredHeight: 64
    }
    RowLayout {
        spacing: Theme.cell
        Layout.alignment: Qt.AlignHCenter
        C.Icon {
            visible: Theme.tui
            name: "terminal"
            color: Theme.accent
        }
        C.Label {
            text: "Welcome back"
            font.pixelSize: 16
            font.weight: Theme.tui ? Font.Bold : Font.DemiBold
            font.capitalization: Theme.tui ? Font.AllLowercase : Font.MixedCase
            elide: Text.ElideNone
        }
    }
    LockField {
        id: field
        context: root.context
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 340
        Layout.preferredHeight: 48
        onKeyPressed: root.keyPressed()
        transform: Translate { id: shakeOffset }
        SequentialAnimation {
            id: shake
            // Calm: an even shake. Lively and Playful: harder at first, dying away like a struck panel. TUI: the even
            // shake, quicker and in straight lines, like a cursor bumping the end of a line.
            NumberAnimation { target: shakeOffset; property: "x"; to: Motion.calm ? -6 : -9 * Motion.travel; duration: Theme.tui ? 40 : 60; easing.type: Theme.tui ? Easing.Linear : Easing.InOutSine }
            NumberAnimation { target: shakeOffset; property: "x"; to: Motion.calm ? 6 : 7 * Motion.travel; duration: Theme.tui ? 40 : 60; easing.type: Theme.tui ? Easing.Linear : Easing.InOutSine }
            NumberAnimation { target: shakeOffset; property: "x"; to: Motion.calm ? -6 : -4.5 * Motion.travel; duration: Theme.tui ? 40 : 60; easing.type: Theme.tui ? Easing.Linear : Easing.InOutSine }
            NumberAnimation { target: shakeOffset; property: "x"; to: Motion.calm ? 6 : 2.5 * Motion.travel; duration: Theme.tui ? 40 : 60; easing.type: Theme.tui ? Easing.Linear : Easing.InOutSine }
            NumberAnimation { target: shakeOffset; property: "x"; to: Motion.calm ? 0 : -1 * Motion.travel; duration: Theme.tui ? 40 : 60; easing.type: Theme.tui ? Easing.Linear : Easing.InOutSine }
            NumberAnimation { target: shakeOffset; property: "x"; to: 0; duration: Motion.calm ? 0 : 70; easing.type: Easing.OutSine }
        }
        Connections {
            target: root.context
            function onFailed() {
                if (!Theme.reduced && !Theme.lowPower)
                    shake.restart();
            }
        }
    }
    LockNote {
        context: root.context
        Layout.fillWidth: true
        Layout.preferredHeight: Math.max(implicitHeight, 18)
    }
}
