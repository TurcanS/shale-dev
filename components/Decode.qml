import QtQuick
import "../core"

// Resolve changed characters from left to right. Interrupting the effect always restores the actual label.
Timer {
    id: root
    property string text: ""
    property bool active: true
    readonly property bool animate: active && Motion.tuiFull
    readonly property string shown: running && animate ? line : text
    property string line: ""
    property int step: 0
    property string old: ""
    property string from: ""
    readonly property int steps: Motion.tuiPlayful ? 12 : 8
    readonly property string noise: "░▒▓█/\\|-_<>*+=#%"
    interval: 28
    repeat: true
    onAnimateChanged: if (!animate) stop()
    onTextChanged: {
        from = old;
        old = text;
        // Long titles are elided in the bar. Avoid rebuilding arbitrary amounts of text on every tick.
        if (!animate || text === "" || text.length > 256) {
            stop();
            return;
        }
        step = 0;
        tick();
        restart();
    }
    onTriggered: tick()
    function tick() {
        if (++step >= steps) {
            stop();
            return;
        }
        const done = Math.floor(text.length * step / steps);
        let result = "";
        for (let i = 0; i < text.length; i++) {
            // Keep surrogate pairs intact even when the decoding edge crosses an emoji.
            const code = text.charCodeAt(i);
            const keep = i < done || text[i] === " " || text[i] === from[i] || (code >= 0xd800 && code <= 0xdfff);
            result += keep ? text[i] : noise[Math.floor(Math.random() * noise.length)];
        }
        line = result;
    }
}
