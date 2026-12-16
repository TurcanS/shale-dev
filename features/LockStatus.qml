import QtQuick
import QtQuick.Layouts
import "../core"
import "../services"
import "../components" as C
import "../core/format.js" as Format

// The glance chips under the clock: today's weather, the battery and how many notifications wait. Only counts are
// shown for notifications; their contents stay private. Nothing here can be pressed. TUI: small rounded tags
// outlined in the frame colour.
RowLayout {
    id: root
    spacing: 8
    visible: items.length > 0

    // The forecast Clock and sky shows, as the bar reads it (the backend keeps it for 30 minutes). Nothing is
    // requested until a city is chosen there.
    readonly property var weather: Weather.forecast
    // A title or body update should not recreate the chips. Transient popups never count toward history.
    readonly property int waiting: Services.notifications.reduce((total, n) => total + (n.transient ? 0 : 1), 0)

    readonly property var items: {
        const list = [];
        const current = weather && weather.current;
        if (current && current.temperature !== null && current.temperature !== undefined) {
            const label = String(current.label || "");
            list.push({glyph: current.icon || "cloud", text: current.temperature + "°" + (label ? " " + label.charAt(0).toLowerCase() + label.slice(1) : "")});
        }
        if (Services.batteryAvailable) {
            const seconds = Services.batterySeconds;
            const span = Format.shortSpan(seconds);
            list.push({glyph: Services.batteryCharging ? "bolt" : "battery",
                       text: Math.round(Services.batteryPercent) + "%" + (Services.batteryCharging ? (span ? " · full in " + span : " · charging") : span ? " · " + span + " left" : ""),
                       tone: !Services.batteryCharging && Services.batteryPercent <= 15 ? "danger" : ""});
        }
        const count = waiting;
        if (count > 0)
            list.push({glyph: "bell", text: (count > 99 ? "99+" : String(count)) + (count === 1 ? " notification" : " notifications")});
        return list;
    }

    Repeater {
        model: root.items
        delegate: Rectangle {
            id: chip
            required property var modelData
            implicitWidth: chipRow.implicitWidth + (Theme.tui ? Theme.cells(2) : 28)
            implicitHeight: Theme.tui ? 28 : 36
            radius: Theme.tui ? Theme.radiusKey + 1 : height / 2
            color: Theme.tint(Theme.caseColor, 0.55)
            border.width: 1
            border.color: Theme.tui ? Theme.frameColor : Theme.edge
            Accessible.role: Accessible.StaticText
            Accessible.name: chip.modelData.text
            RowLayout {
                id: chipRow
                anchors.centerIn: parent
                spacing: Theme.tui ? Theme.cell : 8
                C.Icon {
                    name: chip.modelData.glyph
                    size: 15
                    color: chip.modelData.tone === "danger" ? Theme.dangerText : Theme.textSecondary
                }
                C.Label {
                    text: chip.modelData.text
                    font.pixelSize: 14
                    font.features: {"tnum": 1}
                    elide: Text.ElideNone
                    color: chip.modelData.tone === "danger" ? Theme.dangerText : Theme.text
                }
            }
        }
    }
}
