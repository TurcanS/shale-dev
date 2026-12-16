import QtQuick
import QtQuick.Layouts
import "../core"
import "../components" as C

// TUI: plain text in the strip, the time bold in the text colour and the day (lower case) and weather dim.
BarKey {
    id: clockKey
    // The bar this item is on: its screen, layout, weather and helpers.
    required property var bar
    readonly property bool seconds: ShellState.setting("clockSeconds")
    readonly property string style: ShellState.setting("clockFormat")
    readonly property string time: Qt.formatDateTime(bar.now, ShellState.setting("clock24h") ? (seconds ? "HH:mm:ss" : "HH:mm") : (seconds ? "h:mm:ss AP" : "h:mm AP"))
    readonly property string day: style === "time" ? "" : Qt.formatDateTime(bar.now, style === "date-time" ? "ddd d MMM" : "ddd")
    readonly property string temperature: bar.weather && bar.weather.current && bar.weather.current.temperature !== null && bar.weather.current.temperature !== undefined ? bar.weather.current.temperature + "°" : ""
    // In the middle zone it gives up the weather, then the date, before crowding the sides.
    readonly property real room: bar.layout.center.includes("clock") ? bar.centerRoom : Infinity
    readonly property real timeWidth: Math.ceil(timeMetrics.advanceWidth) + leftPadding + rightPadding
    readonly property real dayWidth: day !== "" ? Math.ceil(dayMetrics.advanceWidth) + 10 : 0
    readonly property bool showDay: day !== "" && timeWidth + dayWidth <= room
    readonly property bool showWeather: temperature !== "" && (day === "" || showDay) && timeWidth + dayWidth + Math.ceil(weatherMetrics.advanceWidth) + 26 <= room
    // TUI: a new minute decodes into place (C.Decode); not with seconds, which would never settle.
    C.Decode {
        id: timeText
        active: clockKey.bar.onScreen && clockKey.visible && !clockKey.seconds
        text: clockKey.time
    }
    TextMetrics {
        id: timeMetrics
        text: clockKey.time
        font.family: Theme.font
        font.pixelSize: clockKey.timeSize
        font.weight: Theme.titleWeight
        font.features: ({"tnum": 1})
    }
    TextMetrics {
        id: dayMetrics
        text: clockKey.day
        font.family: Theme.font
        font.pixelSize: clockKey.smallSize
    }
    TextMetrics {
        id: weatherMetrics
        text: clockKey.temperature
        font.family: Theme.font
        font.pixelSize: clockKey.smallSize
        font.features: ({"tnum": 1})
    }
    // TUI: the time bold, the date and weather dim after it (accentInk on the key's accent fill while open).
    readonly property color quiet: !Theme.tui ? Theme.textMuted : selected ? Theme.accentInk : Theme.textDim
    readonly property int timeSize: Theme.tui ? Theme.label : 13
    readonly property int smallSize: Theme.tui ? Theme.label : 12
    leftPadding: Theme.tui ? Theme.cell : 12
    rightPadding: Theme.tui ? Theme.cell : 12
    selected: ShellState.panel === "calendar" && ShellState.screenName === bar.outputName
    hint: Qt.formatDateTime(bar.now, "dddd, d MMMM yyyy") + (temperature ? "\n" + bar.weather.current.label + " · " + temperature : "")
    tooltip: bar.tooltip
    Accessible.name: "Clock and sky, " + Qt.formatDateTime(bar.now, "dddd d MMMM") + ", " + time
    onClicked: ShellState.toggle("calendar", bar.outputName)
    // Labels without eliding, so their implicit widths stay the full text.
    contentItem: RowLayout {
        spacing: Theme.tui ? Theme.cell : 8
        C.Label {
            text: timeText.shown
            color: Theme.tui && clockKey.selected ? Theme.accentInk : Theme.text
            font.pixelSize: clockKey.timeSize
            font.weight: Theme.tui ? Font.Bold : Theme.titleWeight
            font.features: ({"tnum": 1})
            elide: Text.ElideNone
        }
        C.Label {
            visible: clockKey.showDay
            text: clockKey.day
            color: clockKey.quiet
            font.capitalization: Theme.tui ? Font.AllLowercase : Font.MixedCase
            font.pixelSize: clockKey.smallSize
            elide: Text.ElideNone
        }
        RowLayout {
            visible: clockKey.showWeather
            spacing: Theme.gapXs
            C.Icon {
                name: clockKey.bar.weather && clockKey.bar.weather.current ? clockKey.bar.weather.current.icon : "cloud"
                size: Theme.tui ? Theme.label : 13
                color: clockKey.quiet
            }
            C.Label {
                text: clockKey.temperature
                color: clockKey.quiet
                font.pixelSize: clockKey.smallSize
                font.features: ({"tnum": 1})
                elide: Text.ElideNone
            }
        }
    }
}
