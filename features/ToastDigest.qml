import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../core"
import "../services"
import "../components" as C

// What came in during a focus session, grouped by app. Stays until dismissed.
PanelWindow {
    id: digestWindow
    // Whether this window's screen is the one toasts show on now.
    property bool target: false
    readonly property var digest: Focus.digest
    property var retained: null
    onDigestChanged: if (digest)
        retained = digest
    readonly property var groups: retained ? retained.groups : []
    property real reveal: digestWindow.target && !!digest && !ShellState.locked ? 1 : 0
    // TUI wipes in from the top edge line by line and back out (C.Wipe); a short fade under Calm.
    Behavior on reveal { NumberAnimation { duration: Motion.tui ? (digestWindow.digest ? Motion.tuiT.wipeIn : Motion.tuiT.wipeOut) : digestWindow.digest ? Theme.enter : Theme.leave; easing.type: Motion.tui ? Easing.Linear : Easing.OutCubic } }
    anchors {
        top: true
    }
    margins.top: ShellState.barBottomOn(digestWindow.screen ? digestWindow.screen.name : "") + 9
    implicitWidth: !screen ? 1 : Math.min(380, screen.width - 24)
    readonly property real inset: Theme.tui ? Theme.cells(1.25) : Theme.gapM
    implicitHeight: digestColumn.implicitHeight + 2 * inset
    visible: reveal > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "shale-digest"
    WlrLayershell.layer: WlrLayer.Overlay
    Rectangle {
        anchors.fill: parent
        // TUI: a small solid case that fades in without moving.
        radius: Theme.tui ? Theme.radiusCase : 18
        color: Theme.tui ? Theme.caseColor : Theme.module
        border.width: 1
        border.color: Theme.cardEdge
        opacity: Motion.tuiFull ? 1 : digestWindow.reveal
        transform: Translate { y: Theme.reduced || Theme.tui ? 0 : (1 - digestWindow.reveal) * -8 }
        C.Wipe {
            progress: digestWindow.reveal
            edge: "top"
        }
        ColumnLayout {
            id: digestColumn
            anchors.fill: parent
            anchors.margins: digestWindow.inset
            spacing: Theme.gapS
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gapM
                C.GlyphTile { glyph: "focus" }
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    C.Label {
                        text: digestWindow.retained ? "While you focused · " + digestWindow.retained.minutes + " min" : ""
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                    C.Caption {
                        readonly property int total: digestWindow.retained ? digestWindow.retained.total : 0
                        text: total + (total === 1 ? " notification" : " notifications") + " from " + digestWindow.groups.length + (digestWindow.groups.length === 1 ? " app" : " apps")
                        Layout.fillWidth: true
                    }
                }
                C.Button {
                    glyph: "close"
                    flat: true
                    implicitWidth: Theme.tui ? 24 : implicitHeight
                    implicitHeight: Theme.tui ? 22 : Theme.controlHeight
                    hint: "Dismiss"
                    onClicked: Focus.digest = null
                }
            }
            Repeater {
                model: digestWindow.groups.slice(0, 4)
                RowLayout {
                    id: digestRow
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.leftMargin: 2
                    spacing: Theme.gapM
                    Item {
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        Image {
                            id: digestIcon
                            anchors.centerIn: parent
                            visible: status === Image.Ready
                            source: digestRow.modelData.appIcon ? Quickshell.iconPath(digestRow.modelData.appIcon, "dialog-information") : ""
                            sourceSize.width: 24
                            sourceSize.height: 24
                            width: 24
                            height: 24
                        }
                        C.Icon {
                            anchors.centerIn: parent
                            visible: !digestIcon.visible
                            name: "bell"
                            size: 16
                            color: Theme.textMuted
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        C.Label {
                            text: digestRow.modelData.appName
                            font.weight: Font.Medium
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        C.Caption {
                            text: digestRow.modelData.latest
                            visible: text !== ""
                            elide: Text.ElideRight
                            maximumLineCount: 1
                            Layout.fillWidth: true
                        }
                    }
                    C.Label {
                        text: String(digestRow.modelData.count)
                        font.family: Theme.mono
                        font.pixelSize: Theme.small
                        color: Theme.textMuted
                    }
                }
            }
            C.Caption {
                visible: digestWindow.groups.length > 4
                text: "and " + (digestWindow.groups.length - 4) + " more"
                Layout.leftMargin: 42
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Theme.gapXs
                spacing: Theme.gapS
                Item { Layout.fillWidth: true }
                C.Button {
                    text: "Dismiss"
                    flat: true
                    implicitHeight: Theme.tui ? 24 : Theme.controlHeight
                    onClicked: Focus.digest = null
                }
                C.Button {
                    text: "Open notifications"
                    implicitHeight: Theme.tui ? 24 : Theme.controlHeight
                    onClicked: {
                        Focus.digest = null;
                        ShellState.open("notifications", digestWindow.screen?.name);
                    }
                }
            }
        }
    }
}
