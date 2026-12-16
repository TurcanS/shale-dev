import QtQuick
import "../core"

// A history drawn in braille dots, the way terminal monitors plot: every character cell holds a 2 × 4 grid of dots,
// so a cell-wide column is two samples and a line of text is four steps of height. Same inputs as Sparkline (values
// as [time, value] pairs, oldest first; null breaks the line; the last `span` seconds up to `end` fill the width; an
// optional second series in its own colour). The dots are painted, not typed, so they line up with the cell grid at
// any size and need no braille font. `filled` puts fainter dots under the line.
Canvas {
    id: root
    property var values: []
    property var secondary: []
    property real maximum: 100
    property real span: 60
    property real end: 0
    property int revision: 0
    property color color: Theme.accent
    property color secondaryColor: Theme.second
    property bool filled: true
    // The dot grid: two columns of dots per cell, four rows per line.
    readonly property int columns: Math.max(2, Math.floor(width / Theme.cell) * 2)
    readonly property int rows: Math.max(4, Math.floor(height / Theme.line) * 4)
    readonly property real stepX: width / columns
    readonly property real stepY: height / rows
    readonly property real dot: Math.max(1, Math.min(stepX, stepY) * 0.36)
    renderStrategy: Canvas.Cooperative
    onValuesChanged: requestPaint()
    onSecondaryChanged: requestPaint()
    onRevisionChanged: requestPaint()
    onEndChanged: requestPaint()
    onMaximumChanged: requestPaint()
    onSpanChanged: requestPaint()
    onFilledChanged: requestPaint()
    onSecondaryColorChanged: requestPaint()
    onColumnsChanged: requestPaint()
    onRowsChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()
    // One row index per dot column (0 at the top), null where nothing was sampled; gaps inside a run are filled in.
    function sample(series) {
        const result = new Array(columns).fill(undefined);
        if (!series || !series.length || span <= 0)
            return result;
        const start = end - span, top = Math.max(1e-9, maximum);
        for (let i = series.length - 1; i >= 0; i--) {
            const time = series[i][0], value = series[i][1];
            if (time > end)
                continue;
            // The newest sample lies on the right edge of the last cell.
            const column = Math.min(columns - 1, Math.floor((time - start) / span * columns));
            if (column >= 0 && column < columns && result[column] === undefined)
                result[column] = value === null || value === undefined ? null : Math.max(0, Math.min(1, value / top));
            if (time < start)
                break;
        }
        // Columns between two samples of the same run take the line between them.
        let last = -1;
        for (let c = 0; c < columns; c++) {
            if (result[c] === undefined || result[c] === null) {
                if (result[c] === null)
                    last = -1;
                continue;
            }
            if (last >= 0 && c - last > 1 && result[last] !== null) {
                for (let k = last + 1; k < c; k++)
                    result[k] = result[last] + (result[c] - result[last]) * (k - last) / (c - last);
            }
            last = c;
        }
        return result.map(level => typeof level === "number" ? Math.round((1 - level) * (rows - 1)) : null);
    }
    function plot(context, rowsAt, color, fill) {
        let previous = null;
        for (let c = 0; c < columns; c++) {
            const row = rowsAt[c];
            if (row === null || row === undefined) {
                previous = null;
                continue;
            }
            const x = (c + 0.5) * stepX;
            // Joined to the column before, so a steep change still reads as one line.
            let from = row, to = row;
            if (previous !== null && row > previous + 1)
                from = previous + 1;
            else if (previous !== null && row < previous - 1)
                to = previous - 1;
            context.fillStyle = color;
            for (let r = from; r <= to; r++)
                context.fillRect(Math.round(x - dot / 2), Math.round((r + 0.5) * stepY - dot / 2), Math.ceil(dot), Math.ceil(dot));
            if (fill) {
                context.fillStyle = Theme.tint(color, Theme.tui ? 0.22 : 0.32);
                for (let r = row + 1; r < rows; r++)
                    context.fillRect(Math.round(x - dot / 2), Math.round((r + 0.5) * stepY - dot / 2), Math.ceil(dot), Math.ceil(dot));
            }
            previous = row;
        }
    }
    onPaint: {
        const context = getContext("2d");
        context.reset();
        if (width <= 0 || height <= 0)
            return;
        plot(context, sample(values), color, filled);
        if (secondary && secondary.length)
            plot(context, sample(secondary), secondaryColor, false);
    }
}
