pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "../core"
import "../services"
import "../components" as C

// TUI: the page numbers as plain text a cell apart, no pill and no well: the current page in accent text, pages with
// windows in grey, empty ones faint, urgent ones in the warning colour. Dots style draws "•" for each.
Rectangle {
    id: pages
    // The bar this item is on: its screen, layout, weather and helpers.
    required property var bar
    readonly property bool shown: true
    readonly property bool dots: ShellState.setting("workspaceStyle") === "dots"
    // Each page's slot includes the 5 px gap after it; the current page stretches. syncWorkspaces() always lists the
    // active page, so the stretch follows activeId: the list's currentIndex moves while it applies inserts, and
    // reading it here made a binding loop.
    readonly property int slotWidth: Theme.tui ? Math.max(20, Theme.cells(2)) + 2 : dots ? 13 : 23
    readonly property int stretch: Theme.tui ? 0 : dots ? 18 : 8
    readonly property real naturalWidth: workspaceModel.count * slotWidth + (strip.activeId > 0 ? stretch : 0)
    implicitWidth: Math.min(naturalWidth, Math.max(60, Math.min(bar.width / 2 - 260, 300))) + (Theme.tui ? 0 : 15)
    implicitHeight: 28
    radius: Theme.radiusKey
    color: Theme.tui ? "transparent" : Theme.module
    // The start-up self-test: the pill runs across every page, then clicks back to the current one.
    property int testAt: -1
    Connections {
        target: pages.bar
        function onBootStarted() {
            if (workspaceModel.count > 1) {
                pages.testAt = 0;
                tester.restart();
            }
        }
    }
    Timer {
        id: tester
        interval: Motion.ms(70)
        repeat: true
        onTriggered: {
            pages.testAt++;
            if (pages.testAt >= workspaceModel.count) {
                pages.testAt = -1;
                stop();
            }
        }
    }
    ListView {
        id: strip
        // Empty pages 1…N shown as well, unless they belong to another screen.
        readonly property int slots: ShellState.setting("workspaceSlots")
        readonly property int activeId: pages.bar.monitor ? pages.bar.monitor.id : (Services.focusedWorkspace ? Services.focusedWorkspace.id : 1)
        readonly property var occupied: Services.workspaces.filter(w => w.id > 0 && w.monitor && w.monitor.name === pages.bar.outputName && (w.id === activeId || Services.windows.some(win => win.workspace && win.workspace.id === w.id))).sort((a, b) => a.id - b.id)
        function syncWorkspaces() {
            if (!workspaceModel || !occupied)
                return;
            const entries = occupied.map(w => ({ workspaceId: w.id, workspaceName: w.name || String(w.id), urgent: !!w.urgent, empty: false }));
            if (!entries.some(w => w.workspaceId === activeId) && activeId > 0)
                entries.push({ workspaceId: activeId, workspaceName: String(activeId), urgent: false, empty: false });
            for (let id = 1; id <= slots; ++id)
                if (!entries.some(w => w.workspaceId === id) && !Services.workspaces.some(w => w.id === id && w.monitor && w.monitor.name !== pages.bar.outputName))
                    entries.push({ workspaceId: id, workspaceName: String(id), urgent: false, empty: true });
            entries.sort((a, b) => a.workspaceId - b.workspaceId);
            for (let i = workspaceModel.count - 1; i >= 0; --i)
                if (!entries.some(w => w.workspaceId === workspaceModel.get(i).workspaceId))
                    workspaceModel.remove(i);
            for (let i = 0; i < entries.length; ++i) {
                if (i >= workspaceModel.count || workspaceModel.get(i).workspaceId !== entries[i].workspaceId)
                    workspaceModel.insert(i, entries[i]);
                else
                    workspaceModel.set(i, entries[i]);
            }
            currentIndex = entries.findIndex(w => w.workspaceId === activeId);
        }
        onOccupiedChanged: syncWorkspaces()
        onActiveIdChanged: syncWorkspaces()
        onSlotsChanged: syncWorkspaces()
        onCurrentIndexChanged: if (currentIndex >= 0 && interactive)
            positionViewAtIndex(currentIndex, ListView.Contain)
        Component.onCompleted: syncWorkspaces()
        anchors.fill: parent
        anchors.leftMargin: Theme.tui ? 0 : 8
        anchors.rightMargin: Theme.tui ? 0 : 7
        clip: true
        orientation: ListView.Horizontal
        boundsBehavior: Flickable.StopAtBounds
        interactive: pages.naturalWidth > width + 1
        // TUI: one accent marker that steps between the numbers (the list's highlight); a number shows inverse while
        // the marker is over it. The start-up self-test keeps lighting the pages themselves.
        readonly property bool marking: Theme.tui && pages.testAt < 0
        readonly property int markedIndex: marking && currentIndex >= 0 && highlightItem
                                           ? Math.round(highlightItem.x / pages.slotWidth) : currentIndex
        highlight: Theme.tui ? marker : null
        highlightMoveDuration: Theme.tui ? Motion.tuiT.slide : -1
        highlightMoveVelocity: Theme.tui ? -1 : 400
        Component {
            id: marker
            Item {
                visible: strip.marking && strip.currentIndex >= 0
                Rectangle {
                    x: strip.markedIndex * pages.slotWidth - parent.x + 1
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 2
                    height: Theme.line + 2
                    radius: Theme.radiusSegment
                    color: Theme.accent
                }
            }
        }
        model: ListModel { id: workspaceModel }
        delegate: C.Button {
            id: page
            required property int workspaceId
            required property string workspaceName
            required property bool urgent
            required property bool empty
            required property int index
            readonly property bool current: strip.activeId === workspaceId
            // The page the pill sits on: the current one, or the one the self-test has reached.
            readonly property bool lit: pages.testAt >= 0 ? index === pages.testAt : current
            // TUI: the marker is over this page (while it steps across, the pages it passes).
            readonly property bool under: strip.marking && strip.markedIndex === index
            // TUI: the current page's number in accentInk on an accent fill, pages with windows dim, empty ones faint.
            readonly property color tint: Theme.tui ? ((strip.marking ? under : lit) ? Theme.accentInk : urgent ? Theme.warning : page.hovered ? Theme.text : empty ? pages.bar.emptyPage : Theme.textDim)
                                        : lit ? Theme.accent : urgent ? Theme.warning : page.hovered ? Theme.textSecondary : empty ? pages.bar.emptyPage : Theme.textDim
            // The current page stretches into a lit pill.
            property real markWidth: Theme.tui ? pages.slotWidth : pages.dots ? (lit ? 22 : 7) : (lit ? 22 : 16)
            width: markWidth + (Theme.tui ? 0 : 5)
            height: strip.height
            padding: 0
            hint: "Page " + workspaceName
            Accessible.name: "Page " + workspaceName + (current ? ", current" : empty ? ", empty" : ", has windows")
            // A selector with a detent: the pill holds, then snaps over with a click (a plain slide under Calm).
            Behavior on markWidth {
                enabled: !Theme.tui
                NumberAnimation {
                    duration: Theme.reduced ? 0 : Motion.calm ? (Theme.lowPower ? 140 : 220) : Motion.ms(pages.testAt >= 0 ? 120 : 280)
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Motion.calm ? Theme.easeOut : Motion.detentCurve(Motion.ov(1))
                }
            }
            background: Item {}
            contentItem: Item {
                // The glow costs a blur pass; power saver goes without it.
                Loader {
                    anchors.fill: mark
                    active: page.lit && !Theme.lowPower && !Theme.tui
                    sourceComponent: RectangularShadow {
                        radius: mark.radius
                        blur: 10
                        color: Theme.tint(Theme.accent, 0.55)
                    }
                }
                Rectangle {
                    id: mark
                    x: Theme.tui ? 1 : 2
                    anchors.verticalCenter: parent.verticalCenter
                    width: page.markWidth - (Theme.tui ? 2 : 0)
                    height: Theme.tui ? Theme.line + 2 : pages.dots ? 7 : 16
                    radius: Theme.tui ? Theme.radiusSegment : pages.dots ? 4 : 6
                    color: Theme.tui ? (page.lit && !strip.marking ? Theme.accent : page.hovered && !page.under ? Theme.keyWash(page.down) : "transparent")
                         : pages.dots || page.lit ? page.tint : "transparent"
                    Behavior on color {
                        ColorAnimation {
                            duration: Theme.fast
                        }
                    }
                    C.Label {
                        visible: !pages.dots || Theme.tui
                        anchors.centerIn: parent
                        text: pages.dots ? "•" : page.workspaceName
                        color: page.lit && !Theme.tui ? Theme.accentInk : page.tint
                        font.family: Theme.mono
                        font.pixelSize: Theme.tui ? Theme.label : 10
                        font.weight: page.lit ? (Theme.tui ? Font.Bold : Font.DemiBold) : Font.Normal
                        font.underline: Theme.tui && page.visualFocus
                        elide: Text.ElideNone
                    }
                }
            }
            onClicked: Services.workspace(workspaceId)
        }
        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.fast }
        }
        remove: Transition {
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.fast }
        }
        // At start-up the list changes several times within a few milliseconds while the pages arrive, and the current
        // page is shifted aside while it fades in. Qt then leaves it at the opacity it had when its fade was cut
        // off, often 0: an invisible page. Finishing the fade here keeps it.
        displaced: Transition {
            NumberAnimation { property: "x"; duration: Theme.tui || Theme.reduced ? 0 : Theme.lowPower ? 120 : 200; easing.type: Easing.OutCubic }
            NumberAnimation { property: "opacity"; to: 1; duration: Theme.fast }
        }
    }
    WheelHandler {
        // A touchpad sends many small movements: one notch of a wheel (120) is one step.
        property real travelled: 0
        onWheel: event => {
            travelled += event.angleDelta.y;
            const steps = Math.trunc(travelled / 120);
            if (!workspaceModel.count || !steps)
                return;
            travelled -= steps * 120;
            const next = (strip.currentIndex + (steps < 0 ? 1 : -1) + workspaceModel.count) % workspaceModel.count;
            Services.workspace(workspaceModel.get(next).workspaceId);
        }
    }
}
