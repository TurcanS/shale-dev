pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// The panel case. The page decides its size and header: title, headerCount (a round count beside the title, when
// above 0), headerChip ({text, on}: a status chip beside the title, accent when on), headerNote (a short status beside
// the title; a page with noteClicked() makes it a button), titleSize,
// panelWidth, panelHeight, showHeader, chromeless, canGoBack/back() and headerTools (a Component shown beside the
// close button). In TUI the case is a frame: a quiet 1 px line round its edges, the header set into the top line
// ("┌─ Title ─────── note ─ tools [×]─┐") over a patch of the case's fill, square corners and no shadow. The fill
// starts at the top line, so nothing of the case shows above it but the header's own words.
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
    // TUI: where the frame's lines run, in the case's own coordinates: the case's own edges, the top one through the
    // middle of the header. The sides and bottom are drawn here, the top line by the header around its own items (or
    // straight across when there is no header). The host fills the case from edgeTop down.
    readonly property bool framed: Theme.tui && !chromeless
    readonly property real edgeInset: 0
    readonly property real edgeTop: headerShown ? Math.round(header.y + header.height / 2) : 0
    readonly property real edgeBottom: height - 1
    color: chromeless || bare || framed ? "transparent" : Theme.caseColor
    radius: Theme.radiusCase
    // A hairline edge keeps the case apart from dark wallpapers.
    border.width: chromeless || bare || Theme.tui ? 0 : 1
    border.color: Theme.hairline
    // TUI without the host's fill (previews): the case from the top line down.
    Rectangle {
        visible: root.framed && !root.bare
        y: root.edgeTop
        width: root.width
        height: Math.max(0, root.height - root.edgeTop)
        color: Theme.caseColor
    }
    // The header's words above the top line: a patch of the case's fill behind each group, so the line stops at
    // them and the desktop shows round them.
    component HeaderPatch: Rectangle {
        required property real from
        required property real to
        visible: root.framed && root.headerShown && to > from
        x: column.x + header.x + from
        y: root.edgeTop - Math.ceil(Theme.line * 0.75)
        width: to - from
        height: root.edgeTop - y + 1
        color: Theme.caseColor
    }
    HeaderPatch {
        from: leadEdge.x + leadEdge.width
        to: runEdge.x
    }
    HeaderPatch {
        from: runEdge.x + runEdge.width
        to: tailEdge.x
    }
    Rectangle {
        visible: root.framed
        x: root.edgeInset
        y: root.edgeTop
        width: 1
        height: Math.max(0, root.edgeBottom - root.edgeTop + 1)
        color: Theme.frameColor
    }
    Rectangle {
        visible: root.framed
        x: root.width - root.edgeInset - 1
        y: root.edgeTop
        width: 1
        height: Math.max(0, root.edgeBottom - root.edgeTop + 1)
        color: Theme.frameColor
    }
    Rectangle {
        visible: root.framed
        x: root.edgeInset
        y: root.edgeBottom
        width: Math.max(0, root.width - 2 * root.edgeInset)
        height: 1
        color: Theme.frameColor
    }
    Rectangle {
        visible: root.framed && !root.headerShown
        x: root.edgeInset
        y: root.edgeTop
        width: Math.max(0, root.width - 2 * root.edgeInset)
        height: 1
        color: Theme.frameColor
    }
    clip: true
    // Consume pointer presses inside the surface instead of dismissing its backdrop.
    MouseArea {
        anchors.fill: parent
    }
    // A piece of the TUI frame's top line, filling its item; the gaps between items are the spaces around the title.
    component EdgeLine: Item {
        visible: root.framed
        implicitHeight: 1
        Layout.alignment: Qt.AlignVCenter
        Rectangle {
            width: parent.width
            height: 1
            color: Theme.frameColor
        }
    }
    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: root.chromeless ? 0 : Theme.casePadding
        // TUI: the header sits on the top line; the page keeps two cells from the side lines and a blank line above
        // the bottom one.
        anchors.topMargin: root.framed ? (root.headerShown ? 0 : Theme.line) : root.chromeless ? 0 : Theme.casePadding
        anchors.leftMargin: root.framed ? Math.round(Theme.cell * 2) : root.chromeless ? 0 : Theme.casePadding
        anchors.rightMargin: root.framed ? Math.round(Theme.cell * 2) : root.chromeless ? 0 : Theme.casePadding
        anchors.bottomMargin: root.framed ? Theme.line : root.chromeless ? 0 : Theme.casePadding
        spacing: 10
        // Title 17/650, a short status in textDim, then the page's tools and close.
        RowLayout {
            id: header
            visible: root.headerShown
            Layout.fillWidth: true
            Layout.preferredHeight: 32
            // TUI: from the left line to the right one, so its line pieces meet the corners.
            Layout.leftMargin: root.framed ? root.edgeInset - Math.round(Theme.cell * 2) : 0
            Layout.rightMargin: root.framed ? root.edgeInset - Math.round(Theme.cell * 2) : 0
            spacing: root.framed ? Theme.cell : 10
            EdgeLine {
                id: leadEdge
                implicitWidth: Theme.cell
            }
            C.Button {
                visible: root.canGoBack
                glyph: "back"
                flat: true
                hint: "Back"
                implicitWidth: root.framed ? Math.ceil(implicitContentWidth) : 32
                implicitHeight: 32
                onClicked: root.pageItem.back()
            }
            C.Label {
                text: root.page("title", "Shale")
                font.pixelSize: root.page("titleSize", Theme.title)
                font.weight: Theme.titleWeight
                elide: Text.ElideNone
                Layout.leftMargin: root.framed ? 0 : root.canGoBack ? -2 : 2
                Layout.preferredHeight: 32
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
                implicitWidth: chipRow.implicitWidth + (Theme.tui ? 0 : 18)
                // TUI: "[live]" in accent text while on, never a filled block.
                implicitHeight: 24
                radius: Theme.round(24)
                color: Theme.tui ? "transparent" : chip && chip.on ? Theme.raisedOnKey : Theme.key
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
                    spacing: Theme.tui ? 0 : 6
                    C.Label {
                        visible: Theme.tui
                        text: "["
                        color: chipText.color
                        font.pixelSize: Theme.small
                    }
                    Rectangle {
                        visible: !Theme.tui
                        implicitWidth: 6
                        implicitHeight: 6
                        radius: 3
                        color: headerChip.chip && headerChip.chip.on ? Theme.accent : chipText.color
                    }
                    C.Label {
                        id: chipText
                        text: headerChip.chip ? headerChip.chip.text : ""
                        color: Theme.tui ? (headerChip.on ? Theme.accentText : Theme.textMuted) : headerChip.chip && headerChip.chip.on ? Theme.text : Theme.textMuted
                        font.pixelSize: Theme.small
                        font.weight: Font.DemiBold
                        elide: Text.ElideNone
                    }
                    C.Label {
                        visible: Theme.tui
                        text: "]"
                        color: chipText.color
                        font.pixelSize: Theme.small
                    }
                }
            }
            // TUI: the line runs on between the title and the note, which sits at the right end.
            EdgeLine {
                id: runEdge
                Layout.fillWidth: true
            }
            C.Label {
                readonly property string note: root.page("headerNote", "")
                visible: note !== "" && typeof root.page("noteClicked", null) !== "function"
                text: note
                color: Theme.textDim
                font.pixelSize: Theme.label
                Layout.fillWidth: !root.framed
                Layout.minimumWidth: 0
            }
            C.Button {
                id: noteButton
                visible: root.page("headerNote", "") !== "" && typeof root.page("noteClicked", null) === "function"
                text: root.page("headerNote", "")
                hint: root.page("noteHint", "")
                flat: true
                labelSize: Theme.label
                foreground: hovered || visualFocus ? Theme.textSecondary : Theme.textDim
                implicitHeight: 28
                leftPadding: 6
                rightPadding: 6
                Layout.leftMargin: -6
                Layout.minimumWidth: 0
                onClicked: root.pageItem.noteClicked()
            }
            Item {
                visible: !root.framed && (root.page("headerNote", "") === "" || noteButton.visible)
                Layout.fillWidth: true
            }
            EdgeLine {
                visible: root.framed && root.page("headerNote", "") !== ""
                implicitWidth: Theme.cell
            }
            Loader {
                sourceComponent: root.page("headerTools", null)
                visible: !!item
            }
            C.Button {
                glyph: "close"
                // TUI: "[×]" at its own width, one cell of line from the corner: "[×]─┐".
                implicitWidth: root.framed ? Math.ceil(implicitContentWidth) : 32
                implicitHeight: 32
                flat: true
                bracketed: true
                bracketPad: ""
                padding: root.framed ? 0 : 8
                hint: "Close · Escape"
                Layout.rightMargin: root.framed ? -Theme.cell : 0
                onClicked: ShellState.close()
            }
            EdgeLine {
                id: tailEdge
                implicitWidth: Theme.cell
            }
        }
        Loader {
            id: loader
            property real entrance: 1
            opacity: entrance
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
