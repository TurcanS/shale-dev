import QtQuick
import "../core"
import "../components" as C

// Something live or on (listening, recording, a focus session): a round raised key with an accent glyph. TUI: accent
// text and glyph on the strip, no key.
BarKey {
    id: chip
    // Coming on, it warms up like an indicator lamp.
    function flash() {
        lamp.flash();
    }
    onShownChanged: if (shown) lamp.flash()
    implicitHeight: 24
    cornerRadius: 12
    rest: Theme.raised
    raisedKey: true
    leftPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    rightPadding: Theme.tui ? Math.round(Theme.cell / 2) : 10
    // Live texts in the chips set their size from here.
    readonly property int textSize: Theme.tui ? Theme.label : 11
    foreground: Theme.tui ? (enabled ? Theme.accentText : Theme.textFaint) : Theme.text
    glyphColor: Theme.accentText
    C.WarmUp {
        id: lamp
        anchors.fill: parent
        radius: chip.cornerRadius
        color: Theme.accent
        peak: 0.35
    }
}
