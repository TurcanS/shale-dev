#version 440
// TUI's print: the item comes up cell by cell in reading order, each cell with ink in it (text, lines) first as a solid block, then
// through the shade glyphs (dense, half, light) to what it really shows; run backwards it goes out the same way.
// progress 0 is nothing shown, 1 the item as it is. Build: qsb --qt6 -o print.frag.qsb print.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    // 0 from the top, 1 from the bottom, 2 from the left, 3 from the right, 4 scattered.
    float edge;
    // 1: blocks keep to the item's own shape (a card); 0: a cell with ink fills whole (text on a clear page).
    float clipShape;
    // The item's size, the size the print order is laid out over (the full case while it is still growing) and
    // one character cell, all in pixels.
    vec2 area;
    vec2 span;
    vec2 cell;
    // The blocks' colour, premultiplied.
    vec4 tint;
};
layout(binding = 1) uniform sampler2D source;

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void main() {
    vec4 src = texture(source, qt_TexCoord0);
    vec2 px = qt_TexCoord0 * area;
    vec2 c = floor(px / cell);
    vec2 n = max(vec2(1.0), ceil(max(span, area) / cell));
    float h = hash(c);
    // Reading order: line after line, each line left to right (columns for a side edge), a little uneven.
    float order;
    float lines;
    if (edge < 1.5) {
        float row = edge < 0.5 ? c.y : n.y - 1.0 - c.y;
        order = (row + 0.85 * c.x / n.x) / n.y;
        lines = n.y;
    } else if (edge < 3.5) {
        float col = edge < 2.5 ? c.x : n.x - 1.0 - c.x;
        order = (col + 0.85 * c.y / n.y) / n.x;
        lines = n.x;
    } else {
        order = h;
        lines = 4.0;
    }
    order = clamp(order * 0.94 + h * 0.06, 0.0, 1.0);
    // About a line and a half on its way in at once, so each line types across behind a short run of blocks.
    float band = clamp(1.5 / lines, 0.06, 0.5);
    float local = (progress * (1.0 + band) - order) / band;
    if (local <= 0.0) {
        fragColor = vec4(0.0);
        return;
    }
    if (local >= 1.0) {
        fragColor = src * qt_Opacity;
        return;
    }
    // Does this cell have ink in it (text, a line, a glyph)? A few samples across it, against each other: a cell of
    // plain fill has none and just shows when its turn comes.
    vec2 c0 = c * cell;
    vec4 lo = vec4(1.0);
    vec4 hi = vec4(0.0);
    for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 4; j++) {
            vec2 at = (c0 + cell * vec2(0.25 + 0.25 * float(i), 0.15 + 0.233 * float(j))) / area;
            vec4 v = texture(source, clamp(at, vec2(0.0), vec2(1.0)));
            lo = min(lo, v);
            hi = max(hi, v);
        }
    }
    vec4 spread = hi - lo;
    if (max(max(spread.r, spread.g), max(spread.b, spread.a)) < 0.18) {
        fragColor = src * qt_Opacity;
        return;
    }
    float cover = clipShape > 0.5 ? step(0.02, src.a) : 1.0;
    vec2 p = mod(floor(px), 2.0);
    float s = local * 4.0;
    float on;
    if (s < 1.0)
        on = 1.0;                                            // full block
    else if (s < 2.0)
        on = (p.x < 0.5 && p.y < 0.5) ? 0.0 : 1.0;           // dense shade
    else if (s < 3.0)
        on = mod(p.x + p.y, 2.0) < 0.5 ? 1.0 : 0.0;          // half shade
    else
        on = (p.x < 0.5 && p.y < 0.5) ? 1.0 : 0.0;           // light shade
    vec4 col = on > 0.5 ? tint * cover : src;
    fragColor = col * qt_Opacity;
}
