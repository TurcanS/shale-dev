import QtQuick
import "../core"

// TUI's text change: "C.Decode { id: title; text: source }", then a label shows title.shown. When the text changes in
// Lively or Playful TUI, the new text resolves left to right out of terminal noise (░▒▓█/\|<>…) in a few short steps,
// spaces and characters that didn't change kept, like a line being rewritten. Elsewhere (Rack, Calm, Reduce motion, power saver) shown is the text at
// once. The timer runs only while a change resolves.
Timer {
    id: root
    property string text: ""
    property string shown: text
    Component.onCompleted: old = text
    property int step: 0
    property string old: ""
    property string from: ""
    readonly property int steps: Motion.tuiPlayful ? 12 : 8
    readonly property string noise: "░▒▓█/\\|-_<>*+=#%"
    interval: 28
    repeat: true
    onTextChanged: {
        from = old;
        old = text;
        if (!Motion.tuiFull || text === "") {
            stop();
            shown = text;
            return;
        }
        step = 0;
        restart();
        tick();
    }
    onTriggered: tick()
    function tick() {
        step++;
        if (step >= steps) {
            stop();
            shown = text;
            return;
        }
        const done = Math.floor(text.length * step / steps);
        let line = text.substring(0, done);
        for (let i = done; i < text.length; i++)
            line += text[i] === " " || text[i] === from[i] ? text[i] : noise[Math.floor(Math.random() * noise.length)];
        shown = line;
    }
}
