pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// The panel case. The page decides its size and header: title, headerCount (a round count beside the title, when
// above 0), headerChip ({text, on}: a status chip beside the title, accent when on), headerNote (a short status beside
// the title; a page with noteClicked() makes it a button), headerGauge (TUI: 0…1 drawn as a ten-cell gauge before the
// note, as Control's battery; below 0 none), titleSize, panelWidth, panelHeight, showHeader, chromeless,
// canGoBack/back() and headerTools (a Component shown beside the close button). In TUI the case is the see-through
// near-neutral panel (Theme.panelFill) with a 1 px quiet frame, radius 12 and a light line along the inside of its
// top edge; the header is "❯ title" in bold, the
// note after it, and the tools and close as small keys that light up under the pointer.
Rectangle {
    id: root
    property string panel: "launcher"
    property bool active: true
    // True while the host itself brings the case in; the page then skips its own entrance.
    property bool entering: false
    // The host draws the case's fill and edge itself, so they can take the entrance's shape.
    property bool bare: false
    // The panel window's shared hint popup; icon-only Buttons in the page find it through their parents.
    property var panelTooltip: null
    // TUI: a page switched in an open case prints in (C.Print), 0…1.
    property real pagePrint: 1
    // Printed in: a block cursor after the title blinks twice and goes, like a prompt coming ready.
    function promptBlink() {
        if (framed && Motion.tuiFull)
            blinkOnce.restart();
    }
    readonly property var pageItem: loader.item
    function page(name, fallback) {
        return pageItem && pageItem[name] !== undefined && pageItem[name] !== null ? pageItem[name] : fallback;
    }
    readonly property bool chromeless: page("chromeless", false)
    readonly property bool canGoBack: page("canGoBack", false)
    objectName: "panel-" + panel
    readonly property int preferredWidth: page("panelWidth", 580)
    readonly property int preferredHeight: page("panelHeight", 520)
    readonly property bool headerShown: !chromeless && page("showHeader", true)
    readonly property bool framed: Theme.tui && !chromeless
    // Where the case's fill starts and its edge runs, in the case's own coordinates (the host draws them there).
    readonly property real edgeInset: 0
    readonly property real edgeTop: 0
    readonly property real edgeBottom: height - 1
    color: chromeless || bare ? "transparent" : Theme.tui ? Theme.panelFill : Theme.caseColor
    radius: Theme.radiusCase
    // A hairline edge keeps the case apart from dark wallpapers; TUI's is the accent-tinted frame.
    border.width: chromeless || bare ? 0 : 1
    border.color: Theme.tui ? Theme.frameColor : Theme.hairline
    // TUI: the light line along the inside of the top edge.
    Rectangle {
        visible: root.framed
        x: root.radius
        y: 1
        width: Math.max(0, root.width - 2 * root.radius)
        height: 1
        color: Theme.caseSheen
    }
    clip: true
    // Consume pointer presses inside the surface instead of dismissing its backdrop.
    MouseArea {
        anchors.fill: parent
    }
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: root.chromeless ? 0 : Theme.casePadding
        // TUI: a little tighter than Rack: 12 px over the header, 14 px at the sides, 10 px under the page.
        anchors.topMargin: root.framed ? 12 : root.chromeless ? 0 : Theme.casePadding
        anchors.leftMargin: root.framed ? 14 : root.chromeless ? 0 : Theme.casePadding
        anchors.rightMargin: root.framed ? 14 : root.chromeless ? 0 : Theme.casePadding
        anchors.bottomMargin: root.framed ? 10 : root.chromeless ? 0 : Theme.casePadding
        spacing: root.framed ? 12 : 10
        // Title 17/650, a short status in textDim, then the page's tools and close. TUI: "❯ title" 600 in the lead
        // size, the gauge and note in grey, the tools and close as 24×22 keys.
        RowLayout {
            id: header
            visible: root.headerShown
            Layout.fillWidth: true
            Layout.preferredHeight: root.framed ? 24 : 32
            Layout.leftMargin: root.framed ? 2 : 0
            Layout.rightMargin: root.framed ? 2 : 0
            spacing: root.framed ? Theme.cell : 10
            C.Button {
                visible: root.canGoBack
                glyph: "back"
                flat: true
                hint: "Back"
                implicitWidth: root.framed ? 24 : 32
                implicitHeight: root.framed ? 22 : 32
                onClicked: root.pageItem.back()
            }
            C.Icon {
                id: prompt
                visible: root.framed && !root.canGoBack
                name: "terminal"
                color: Theme.accent
                Layout.rightMargin: -Math.round(Theme.cell * 0.25)
            }
            C.Label {
                id: titleLabel
                text: root.page("title", "Shale")
                font.pixelSize: root.framed ? Theme.lead : root.page("titleSize", Theme.title)
                font.weight: root.framed ? Font.Bold : Theme.titleWeight
                font.capitalization: root.framed ? Font.AllLowercase : Font.MixedCase
                elide: Text.ElideNone
                Layout.leftMargin: root.framed ? 0 : root.canGoBack ? -2 : 2
                Layout.preferredHeight: root.framed ? 24 : 32
                // TUI: the block cursor (▌) that blinks after the title once the case has printed in. It sits in the
                // header's spacing, so nothing moves.
                Rectangle {
                    id: caret
                    visible: false
                    x: Math.ceil(titleLabel.contentWidth) + Math.round(Theme.cell * 0.2)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(Theme.cell * 0.55)
                    height: Math.round(titleLabel.font.pixelSize * 1.2)
                    color: Theme.accent
                }
                SequentialAnimation {
                    id: blinkOnce
                    PropertyAction { target: caret; property: "visible"; value: true }
                    PauseAnimation { duration: 220 }
                    PropertyAction { target: caret; property: "visible"; value: false }
                    PauseAnimation { duration: 160 }
                    PropertyAction { target: caret; property: "visible"; value: true }
                    PauseAnimation { duration: 220 }
                    PropertyAction { target: caret; property: "visible"; value: false }
                }
            }
            C.Count {
                count: root.page("headerCount", 0)
                Layout.leftMargin: root.framed ? 0 : -2
            }
            Rectangle {
                id: headerChip
                readonly property var chip: root.page("headerChip", null)
                readonly property bool on: !!chip && chip.on
                visible: !!chip
                implicitWidth: chipRow.implicitWidth + (Theme.tui ? 14 : 18)
                // TUI: a small rounded key, the accent wash while on.
                implicitHeight: Theme.tui ? 20 : 24
                radius: Theme.tui ? Theme.radiusKey : Theme.round(24)
                color: Theme.tui ? (headerChip.on ? Theme.accentSoft : "transparent") : chip && chip.on ? Theme.raisedOnKey : Theme.key
                border.width: Theme.tui && !headerChip.on ? 1 : 0
                border.color: Theme.frameColor
                Layout.leftMargin: root.framed ? 0 : -2
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                    }
                }
                C.Raise {
                    shown: !!headerChip.chip && headerChip.chip.on
                }
                RowLayout {
                    id: chipRow
                    anchors.centerIn: parent
                    spacing: 6
                    Rectangle {
                        implicitWidth: 6
                        implicitHeight: 6
                        radius: 3
                        color: headerChip.chip && headerChip.chip.on ? Theme.accent : chipText.color
                    }
                    C.Label {
                        id: chipText
                        text: headerChip.chip ? headerChip.chip.text : ""
                        color: headerChip.chip && headerChip.chip.on ? Theme.text : Theme.textMuted
                        font.pixelSize: Theme.small
                        font.weight: Font.DemiBold
                        elide: Text.ElideNone
                    }
                }
            }
            // TUI: the page's gauge (Control's battery) in ten cells before the note.
            Row {
                id: gaugeRow
                readonly property real gauge: root.page("headerGauge", -1)
                // A new reading fills or empties cell by cell (TUI Lively and Playful).
                property real ticked: Math.max(0, gauge)
                C.Tick on ticked {}
                visible: root.framed && gauge >= 0
                spacing: 2
                Layout.alignment: Qt.AlignVCenter
                Repeater {
                    model: gaugeRow.visible ? 10 : 0
                    Rectangle {
                        required property int index
                        width: 5
                        height: 9
                        radius: 1
                        color: index < Math.round(gaugeRow.ticked * 10) ? Theme.accent : Theme.trackColor
                    }
                }
            }
            C.Label {
                readonly property string note: root.page("headerNote", "")
                visible: note !== "" && typeof root.page("noteClicked", null) !== "function"
                text: note
                color: root.framed ? Theme.textSecondary : Theme.textDim
                font.pixelSize: Theme.label
                Layout.fillWidth: true
                Layout.minimumWidth: 0
            }
            C.Button {
                id: noteButton
                visible: root.page("headerNote", "") !== "" && typeof root.page("noteClicked", null) === "function"
                text: root.page("headerNote", "")
                hint: root.page("noteHint", "")
                flat: true
                labelSize: Theme.label
                foreground: root.framed ? (hovered || visualFocus ? Theme.text : Theme.textSecondary) : hovered || visualFocus ? Theme.textSecondary : Theme.textDim
                implicitHeight: root.framed ? 22 : 28
                leftPadding: 6
                rightPadding: 6
                Layout.leftMargin: -6
                Layout.minimumWidth: 0
                onClicked: root.pageItem.noteClicked()
            }
            Item {
                visible: root.page("headerNote", "") === "" || noteButton.visible
                Layout.fillWidth: true
            }
            Loader {
                sourceComponent: root.page("headerTools", null)
                visible: !!item
            }
            C.Button {
                glyph: "close"
                implicitWidth: root.framed ? 24 : 32
                implicitHeight: root.framed ? 22 : 32
                flat: true
                padding: root.framed ? 0 : 8
                hint: "Close · Escape"
                Layout.leftMargin: root.framed ? -Math.round(Theme.cell * 0.5) : 0
                onClicked: ShellState.close()
            }
        }
        Loader {
            id: loader
            property real entrance: 1
            // Lively and Playful TUI print the page in instead of fading it.
            opacity: Motion.tuiFull ? 1 : entrance
            layer.enabled: root.pagePrint < 1
            layer.effect: C.Print {
                progress: root.pagePrint
                keepShape: false
            }
            // Switching pages in an open case: the new page rises and fades in like the case itself.
            transform: Translate {
                y: (1 - loader.entrance) * Theme.panelRise
            }
            NumberAnimation {
                id: pageEntrance
                target: loader
                property: "entrance"
                from: 0
                to: 1
                duration: Theme.panelEnter
                easing.type: Easing.BezierSpline
                easing.bezierCurve: Theme.easeOut
            }
            NumberAnimation {
                id: pagePrintIn
                target: root
                property: "pagePrint"
                from: 0
                to: 1
                duration: Math.round(Motion.tuiT.open * 0.8)
            }
            Layout.fillWidth: true
            Layout.fillHeight: true
            active: root.active
            source: ({
                    launcher: "Launcher.qml",
                    clipboard: "Clipboard.qml",
                    control: "ControlCenter.qml",
                    notifications: "Notifications.qml",
                    calendar: "Calendar.qml",
                    overview: "Overview.qml",
                    capture: "Capture.qml",
                    settings: "Settings.qml",
                    power: "Power.qml",
                    wallpaper: "Wallpaper.qml",
                    activity: "Activity.qml",
                    system: "System.qml",
                    airdrop: "AirDropPanel.qml"
                })[root.panel] || "Launcher.qml"
            onLoaded: {
                if (root.entering) {
                    pageEntrance.stop();
                    entrance = 1;
                } else {
                    pageEntrance.restart();
                    // Only for a page switched in an open case: a case that is opening prints itself in.
                    if (Motion.tuiFull)
                        Qt.callLater(() => {
                            if (!root.entering)
                                pagePrintIn.restart();
                        });
                }
                const loaded = item as Item;
                if (loaded)
                    loaded.forceActiveFocus();
            }
            visible: status !== Loader.Error
        }
        // A page that can't be loaded (a damaged install, a half-finished update) says so instead of an empty case.
        C.EmptyState {
            visible: loader.status === Loader.Error
            title: "This panel couldn't be opened"
            description: "Run `shale logs` to see why, or update Shale."
            glyph: "info"
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.alignment: Qt.AlignCenter
        }
    }
    Keys.onEscapePressed: {
        if (canGoBack)
            pageItem.back();
        else
            ShellState.close();
    }
}
