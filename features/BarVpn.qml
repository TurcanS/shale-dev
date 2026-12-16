import QtQuick
import "../core"

BarStatusPart {
    // The bar this item is on: its screen, layout, weather and helpers.
    required property var bar
    shown: !!Network.activeVpn
    glyph: "shield"
    on: true
    foreground: Theme.tui && selected ? Theme.accentInk : Theme.accentText
    hint: Network.activeVpn ? "VPN · " + Network.activeVpn.name : ""
    tooltip: bar.tooltip
    selected: bar.controlActive("wifi")
    onClicked: bar.toggleControl("wifi")
}
