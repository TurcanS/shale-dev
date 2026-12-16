import QtQuick
import "../../core"

// TUI's blinking block caret, for a text field's cursorDelegate: one cell wide and a line tall, in the accent. It
// blinks while shown and holds steady when motion is reduced or effects are trimmed (Theme.blink 0).
Rectangle {
    id: root
    // The field's cursorVisible: the caret only shows, and only blinks, while the field has the cursor.
    property bool active: true
    property bool lit: true
    color: Theme.accent
    opacity: active && (lit || Theme.blink === 0) ? 0.8 : 0
    onActiveChanged: {
        lit = true;
        if (blink.running)
            blink.restart();
    }
    // Typing or moving the cursor brings it straight back on.
    onXChanged: {
        lit = true;
        if (blink.running)
            blink.restart();
    }
    Timer {
        id: blink
        interval: Math.max(1, Theme.blink)
        repeat: true
        running: root.active && Theme.blink > 0
        onTriggered: root.lit = !root.lit
    }
}
