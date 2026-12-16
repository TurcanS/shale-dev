pragma Singleton
import QtQuick
import "palette.js" as Palette

QtObject {
    // Rack surfaces per tone. Charcoal is the design's own set; midnight and warm keep its steps with a tint.
    readonly property var surfaceTones: ({
        charcoal: {backdrop: "#0e0f11", caseColor: "#121316", module: "#1c1e22", moduleAlt: "#17191c", group: "#1f2125", well: "#141518",
                   key: "#2a2d33", keyTile: "#24272c", keySelected: "#2c2f35", keyHover: "#34373d",
                   text: "#efece6", textSecondary: "#c9c6bf", textMuted: "#a7a9ad", textDim: "#8e9196", textFaint: "#6b6f76"},
        midnight: {backdrop: "#0b0e13", caseColor: "#0f131a", module: "#182029", moduleAlt: "#131921", group: "#1b232e", well: "#11161d",
                   key: "#263140", keyTile: "#212b38", keySelected: "#2a3545", keyHover: "#2e3a4a",
                   text: "#edf1f5", textSecondary: "#c5cdd6", textMuted: "#a3aebb", textDim: "#8893a0", textFaint: "#66717f"},
        warm: {backdrop: "#100e0c", caseColor: "#151210", module: "#201c18", moduleAlt: "#1a1714", group: "#231f1b", well: "#171411",
               key: "#302a25", keyTile: "#2a2520", keySelected: "#342e28", keyHover: "#3b342e",
               text: "#f1ede6", textSecondary: "#ccc5bb", textMuted: "#aea69c", textDim: "#968e84", textFaint: "#716a61"}
    })
    // Settings → Appearance → Style: Rack (the default) or TUI, the shell drawn like a terminal program. Every token
    // below keeps its Rack value unless tui; in TUI it returns the terminal look (see docs/design/TUI.md).
    readonly property bool tui: ShellState.setting("uiStyle") === "tui"
    // TUI: near-monochrome. Each tone gives a dark base and five neutral greys with only a trace (2 %, OKLab, as CSS
    // color-mix) of the accent, so surfaces and text lean toward the wallpaper without turning its colour; frames, rules
    // and washes are the text at low opacity. The accent itself is kept for what is on, live or chosen. Only the danger
    // red and accentInk on a filled accent are fixed. See docs/design/TUI.md.
    readonly property var tuiTones: ({
        charcoal: {base: "#121116", backdrop: "#0d0c10", legend: "#17161c", greys: ["#ebe9ef", "#b4b1bd", "#a29fa9", "#8a8893", "#4a4852"]},
        midnight: {base: "#0f1219", backdrop: "#0b0d12", legend: "#151922", greys: ["#e8ecf2", "#b0b7c2", "#9da4af", "#828994", "#474d57"]},
        warm: {base: "#15120f", backdrop: "#0f0d0b", legend: "#1b1714", greys: ["#efebe6", "#bbb4ab", "#a8a198", "#8d867e", "#4e4842"]}
    })
    readonly property var rackSurfaces: surfaceTones[ShellState.setting("surfaceTone")] || surfaceTones.charcoal
    readonly property var tuiTone: tuiTones[ShellState.setting("surfaceTone")] || tuiTones.charcoal
    function tuiMix(color, fraction) {
        return Palette.mixOklab(Qt.color(color), accent, fraction);
    }
    readonly property real tuiTint: 0.02
    readonly property color tuiBase: tui ? tuiMix(tuiTone.base, tuiTint) : rackSurfaces.caseColor
    readonly property color tuiText: tui ? tuiMix(tuiTone.greys[0], tuiTint) : rackSurfaces.text
    readonly property var surfaces: tui ? ({
        backdrop: tuiMix(tuiTone.backdrop, tuiTint), caseColor: tuiBase, module: tuiBase, moduleAlt: tuiBase, group: tuiBase,
        well: mix(tuiBase, tuiText, 0.05), key: mix(tuiBase, tuiText, 0.05), keyTile: tuiBase,
        keySelected: mix(tuiBase, tuiText, 0.09), keyHover: mix(tuiBase, tuiText, 0.09), text: tuiText,
        textSecondary: tuiMix(tuiTone.greys[1], tuiTint), textMuted: tuiMix(tuiTone.greys[2], tuiTint),
        textDim: tuiMix(tuiTone.greys[3], tuiTint), textFaint: tuiMix(tuiTone.greys[4], tuiTint)
    }) : rackSurfaces
    // Behind panels and lock dimming; the panel box ("case" is reserved in QML); cards and groups inside a panel;
    // strips, stat tiles and zebra rows; grouped settings rows; slider, graph and field backgrounds.
    readonly property color backdrop: surfaces.backdrop
    readonly property color caseColor: surfaces.caseColor
    readonly property color module: surfaces.module
    readonly property color moduleAlt: surfaces.moduleAlt
    readonly property color group: surfaces.group
    readonly property color well: surfaces.well
    // Secondary buttons, empty tracks and icon tiles at rest (list tiles a step darker); the chosen segment.
    readonly property color key: surfaces.key
    readonly property color keyTile: surfaces.keyTile
    readonly property color keySelected: surfaces.keySelected
    readonly property color keyHover: surfaces.keyHover
    // Case edge (drawn as a 1 px inset line), separators, and the edge of chips.
    // In TUI they are the box lines: rules and inner frames in ruleColor, the case and floating cards in frameColor.
    readonly property color hairline: tui ? ruleColor : Qt.rgba(1, 1, 1, 0.06)
    readonly property color separator: tui ? ruleColor : Qt.rgba(1, 1, 1, 0.05)
    readonly property color edge: tui ? ruleColor : Qt.rgba(1, 1, 1, 0.08)
    // The edge of cards that float on their own: toasts, the OSD, popup notifications and desktop widgets.
    readonly property color cardEdge: tui ? frameColor : Qt.rgba(1, 1, 1, 0.07)
    // Box lines: the outer frame of a case or a floating card, and the lighter line of inner frames and rules. Rack
    // never draws frames on its own; Frame and Rule use these in either style. TUI keeps them quiet, a step or two
    // above the case: the text carries the panel, the lines only hold it together.
    readonly property color frameColor: tui ? tint(text, 0.11) : Qt.rgba(1, 1, 1, 0.06)
    readonly property color ruleColor: tui ? tint(text, 0.07) : Qt.rgba(1, 1, 1, 0.05)
    // TUI: the selected row's accent wash (with a 2 px accent edge on its left), and the empty part of tracks,
    // switches and meters.
    readonly property color lineSelected: tui ? tint(text, 0.07) : raised
    readonly property color trackColor: tui ? tint(text, 0.08) : key
    // TUI only (Rack never draws these): the panel case and bar fill, see-through over the compositor's blur (solid
    // when effects are trimmed); a block's fill, its frame and fill while it holds the keyboard, and the patch its
    // title sits on; a switch's track while on; the dark inset track of tabs; the light knob of sliders and switches;
    // the light line along the inside of a case's top edge.
    readonly property color panelFill: tui && !lowPower ? tint(caseColor, 0.88) : caseColor
    readonly property color blockFill: tui ? tint(text, 0.025) : "transparent"
    readonly property color blockFocusFill: tint(text, 0.035)
    readonly property color frameFocused: tui ? tint(accent, 0.45) : focusColor
    readonly property color legendColor: tui ? tuiMix(tuiTone.legend, tuiTint) : caseColor
    readonly property color switchOn: tint(accent, 0.30)
    readonly property color insetColor: tui ? tint(backdrop, 0.7) : well
    readonly property color caseSheen: tint(text, 0.05)
    // A dark shade from the backdrop for shadows under knobs, covers and the case.
    function shade(opacity) {
        return tint(mix(backdrop, Qt.rgba(0, 0, 0, 1), 0.6), opacity);
    }
    // TUI uses plain fills. Live meters run independently of glows.
    readonly property bool glows: !tui && !reduced && !lowPower
    // Per-app tags and other small series: the accent and its partner hue in turn.
    function seriesColor(index) {
        return index % 2 ? second : accent;
    }
    readonly property color textSecondary: surfaces.textSecondary
    readonly property color textMuted: surfaces.textMuted
    readonly property color textDim: surfaces.textDim
    readonly property color textFaint: surfaces.textFaint
    // Slider and switch thumbs; text and icons on a filled accent (onAccent in the design; QML reads "on…" as a handler).
    readonly property color knob: tui ? mix(text, Qt.rgba(1, 1, 1, 1), 0.35) : "#f4f2ee"
    readonly property color accentInk: "#17181a"
    readonly property string defaultAccent: "#9ad6c6"
    // Shape: case, module (a TUI block), inner card or row group, key / button / field, segment option, icon tile.
    // TUI is a little tighter: case 12, block 8, keys and rows 5, tab options 4.
    readonly property int radiusCase: tui ? 12 : 22
    readonly property int radiusModule: tui ? 8 : 16
    readonly property int radiusCard: tui ? 8 : 12
    readonly property int radiusKey: tui ? 5 : 10
    readonly property int radiusSegment: tui ? 4 : 7
    // Quick tiles, setting groups and other large rounded keys.
    readonly property int radiusTile: tui ? 8 : 14
    // The floating bar's strip.
    readonly property int radiusBar: tui ? 9 : 12
    // Fully round things (chips, switches, dots, the OSD pill). For a radius of half a height.
    function round(height) {
        return height / 2;
    }
    readonly property int casePadding: 14
    readonly property int modulePadding: 12
    // The case's drop shadow under its hairline edge.
    readonly property var caseShadow: tui ? ({x: 0, y: 24, blur: 60, color: shade(0.5)}) : ({x: 0, y: 30, blur: 60, color: Qt.rgba(0, 0, 0, 0.35)})
    // Spacing steps; everything between controls and sections uses one of these.
    readonly property int gapXs: 4
    readonly property int gapS: 8
    readonly property int gapM: 12
    readonly property int gapL: 16
    readonly property int gapXl: 24
    // Control heights: compact (inline and header buttons), standard, and large (fields, list rows).
    readonly property int controlSmall: 28
    readonly property int controlLarge: 44
    readonly property int icon: 16
    readonly property int iconLarge: 20
    readonly property real disabledOpacity: 0.45
    // The keyboard focus ring, drawn the same everywhere: by Button and by FocusRing for everything else.
    readonly property int focusWidth: tui ? 1 : 2
    readonly property color focusColor: text
    readonly property real focusOpacity: 0.85
    // How large panels are drawn (Settings → Appearance → Panel size); PanelHost scales each panel by it.
    readonly property real panelScale: ShellState.setting("panelSize") / 100
    property color accent: ShellState.setting("accentColor")
    // Accent changes (for example from a new wallpaper) cross-fade instead of snapping.
    Behavior on accent {
        ColorAnimation {
            duration: Theme.tui ? Theme.fast : Theme.reduced || Theme.lowPower ? 0 : 450
            easing.type: Easing.InOutQuad
        }
    }
    readonly property real accentHue: accent.hslHue < 0 ? 0 : accent.hslHue
    readonly property real selectionSaturation: accent.hslSaturation < 0.05 ? 0 : Math.max(0.25, Math.min(0.38, accent.hslSaturation * 0.72))
    readonly property color selection: Qt.hsla(accentHue, selectionSaturation, 0.23, 1)
    readonly property color selectionHover: Qt.hsla(accentHue, selectionSaturation, 0.29, 1)
    readonly property int controlHeight: 36
    readonly property color text: surfaces.text
    readonly property color accentHover: Qt.hsla(accentHue, accent.hslSaturation, Math.min(1, accent.hslLightness + 0.08), 1)
    readonly property color accentText: contrast(accent, selection) >= 4.5 ? accent : text
    // Keys sit up a little off their panel: a faint 1 px dark lip below and a fainter light line on top (drawn by
    // components/Raise.qml). Keys at rest get the lighter pair; "on" and chosen things are a raised neutral key,
    // keySelected (keyHover where the thing already rests on a key), with the accent kept to the icon. Kept quiet on
    // purpose: it should read as a finish, not as a shadow.
    // TUI has no raise: "on" is inverse video (accent fill, accentInk text) drawn by the components; a view that
    // fills with raised gets the accent-tinted selection line instead, which keeps its text readable.
    readonly property color raised: tui ? mix(tuiBase, tuiText, 0.10) : keySelected
    readonly property color raisedOnKey: tui ? mix(tuiBase, tuiText, 0.13) : keyHover
    readonly property color raisedLip: tui ? "transparent" : Qt.rgba(0, 0, 0, 0.26)
    readonly property color raisedSheen: tui ? "transparent" : Qt.rgba(1, 1, 1, 0.05)
    readonly property color restLip: tui ? "transparent" : Qt.rgba(0, 0, 0, 0.16)
    readonly property color restSheen: tui ? "transparent" : Qt.rgba(1, 1, 1, 0.03)
    // Drop targets, progress and meter fills; the 1 px edge for focus and attention; the glow on live meters and the
    // volume fill. Not for "on" states any more (see raised).
    readonly property color accentSoft: tint(accent, 0.14)
    readonly property color accentLine: tint(accent, 0.40)
    readonly property color accentGlow: tint(accent, 0.45)
    // Only ever a second chart line: a quiet partner hue across the wheel from the accent, grey for a grey accent.
    readonly property color second: accent.hslSaturation < 0.05 ? textSecondary : Palette.inGamut(0.75, 0.06, Palette.oklch(accent).h + 2.6)
    // Power off and destructive actions: the colour, its text, a muted icon's chip, a danger button's fill, its edge.
    readonly property color danger: "#ff6b5b"
    readonly property color dangerText: "#ffb4a8"
    readonly property color dangerSoft: tint(danger, 0.16)
    readonly property color dangerWash: tint(danger, 0.07)
    readonly property color dangerLine: tint(danger, 0.45)
    readonly property color success: "#a2c6ac"
    readonly property color warning: "#d6ba86"
    // TUI: a terminal's 16 colours, tuned to the accent. The normal eight share the accent's lightness and a calm
    // chroma at the usual ANSI hues, the bright eight are lighter; black and white come from the surfaces. For charts
    // and states in TUI (the accent stays the highlight). Read by name: Theme.ansi.green, Theme.ansi.brightBlue.
    readonly property var ansi: {
        if (!tui)
            return {};
        const base = Palette.oklch(accent);
        const grey = accent.hslSaturation < 0.05;
        const l = Math.max(0.68, Math.min(0.78, base.l)), c = grey ? 0.09 : Math.max(0.09, Math.min(0.14, base.c));
        const hue = degrees => degrees * Math.PI / 180;
        const pick = (degrees, light) => Palette.inGamut(light ? Math.min(0.9, l + 0.1) : l, light ? c * 0.8 : c, hue(degrees));
        const names = {red: 25, yellow: 95, green: 145, cyan: 200, blue: 255, magenta: 330};
        const set = {black: caseColor, white: textSecondary, brightBlack: textFaint, brightWhite: text, accent: accent};
        for (const name in names) {
            set[name] = pick(names[name], false);
            set["bright" + name.charAt(0).toUpperCase() + name.slice(1)] = pick(names[name], true);
        }
        return set;
    }
    // Hanken Grotesk for everything, Martian Mono for rates, signal, hex values and commands; JetBrains Mono for
    // everything in TUI. One static file per weight: Qt reads weights from separate files, not from a variable font's
    // instances. When a file is missing, Adwaita when installed, otherwise fontconfig's own sans and monospace (keeps
    // clock digits fixed-width).
    readonly property list<FontLoader> fontFiles: [
        FontLoader { id: sansFile; source: "../assets/fonts/HankenGrotesk/HankenGrotesk-Regular.ttf" },
        FontLoader { source: "../assets/fonts/HankenGrotesk/HankenGrotesk-ExtraLight.ttf" },
        FontLoader { source: "../assets/fonts/HankenGrotesk/HankenGrotesk-Light.ttf" },
        FontLoader { source: "../assets/fonts/HankenGrotesk/HankenGrotesk-Medium.ttf" },
        FontLoader { source: "../assets/fonts/HankenGrotesk/HankenGrotesk-SemiBold.ttf" },
        FontLoader { source: "../assets/fonts/HankenGrotesk/HankenGrotesk-Bold.ttf" },
        FontLoader { id: monoFile; source: "../assets/fonts/MartianMono/MartianMono-Regular.ttf" },
        FontLoader { source: "../assets/fonts/MartianMono/MartianMono-Medium.ttf" },
        FontLoader { source: "../assets/fonts/MartianMono/MartianMono-SemiBold.ttf" },
        FontLoader { source: "../assets/fonts/MartianMono/MartianMono-Bold.ttf" }
    ]
    readonly property var installedFonts: Qt.fontFamilies()
    readonly property Loader terminalFiles: Loader {
        active: Theme.tui
        sourceComponent: FontLoader {
            source: "../assets/fonts/JetBrainsMono/JetBrainsMono-Regular.ttf"
            readonly property list<FontLoader> weights: [
                FontLoader { source: "../assets/fonts/JetBrainsMono/JetBrainsMono-Medium.ttf" },
                FontLoader { source: "../assets/fonts/JetBrainsMono/JetBrainsMono-SemiBold.ttf" },
                FontLoader { source: "../assets/fonts/JetBrainsMono/JetBrainsMono-Bold.ttf" }
            ]
        }
    }
    readonly property FontLoader termFile: terminalFiles.item as FontLoader
    readonly property string terminal: termFile && termFile.status === FontLoader.Ready ? termFile.name
                                       : installedFonts.indexOf("Adwaita Mono") >= 0 ? "Adwaita Mono" : "monospace"
    readonly property string font: tui ? terminal : sansFile.status === FontLoader.Ready ? sansFile.name
                                   : installedFonts.indexOf("Adwaita Sans") >= 0 ? "Adwaita Sans" : "sans-serif"
    readonly property string mono: tui ? terminal : monoFile.status === FontLoader.Ready ? monoFile.name
                                   : installedFonts.indexOf("Adwaita Mono") >= 0 ? "Adwaita Mono" : "monospace"
    // Titles and headline numbers: 650 in Rack; TUI keeps to the two terminal weights, 400 and 600.
    readonly property int titleWeight: tui ? 600 : 650
    readonly property int body: ShellState.setting("fontSize")
    // Secondary sizes follow the chosen text size so large text scales everywhere. Descriptions and subtitles never
    // go under 12 px, captions under 11, so small text sizes stay readable.
    readonly property int label: Math.max(12, body - 1)
    readonly property int small: Math.max(12, body - 2)
    readonly property int caption: Math.max(11, body - 3)
    // Emphasised rows and module titles; panel titles; in-page titles; headline numbers and the larger page titles.
    readonly property int lead: Math.max(15, body + 1)
    readonly property int title: Math.max(17, body + 3)
    readonly property int heading: Math.max(20, body + 6)
    readonly property int headline: Math.max(22, body + 8)
    // The TUI grid: the width of one JetBrains Mono glyph at the body size and its line height. Paddings and gaps in
    // TUI are whole cells and lines where practical; meters and bars are counted in cells.
    readonly property FontMetrics cellMetrics: FontMetrics {
        font.family: Theme.terminal
        font.pixelSize: Theme.body
    }
    // Read through height: advanceWidth() is a call, and a binding only follows the font through a property.
    readonly property real cell: cellMetrics.height > 0 ? Math.max(1, cellMetrics.advanceWidth("0")) : 8
    readonly property int line: Math.ceil(cellMetrics.height)
    // Whole cells across and whole lines down, rounded to pixels: TUI spacing ("spacing: Theme.cells(2)").
    function cells(n) {
        return Math.round(cell * n);
    }
    function lines(n) {
        return Math.round(line * n);
    }
    readonly property bool reduced: ShellState.setting("reducedMotion")
    // Power saver always trims effects; the setting keeps them trimmed in every mode.
    readonly property bool lowPower: PowerModes.powerSaver || ShellState.setting("batterySaving")
    // TUI timings are a terminal's and follow the motion setting (Motion.tuiT): hover and state changes are short,
    // nothing rises or scales; 0 when effects are trimmed. The panel case's own draw-in is PanelHost's (tuiT.open).
    readonly property int fast: reduced ? 0 : tui ? Motion.tuiT.fast : (lowPower ? 90 : 120)
    readonly property int enter: reduced ? 0 : tui ? Motion.tuiT.enter : (lowPower ? 160 : 220)
    readonly property int leave: reduced ? 0 : tui ? Motion.tuiT.leave : (lowPower ? 100 : 160)
    // Rack motion: panels rise this far while fading in and leave quicker; switch knobs slide; presses scale down.
    readonly property int panelRise: reduced || tui ? 0 : 8
    readonly property int panelEnter: reduced ? 0 : tui ? Motion.tuiT.enter : (lowPower ? 120 : 180)
    readonly property int panelLeave: reduced ? 0 : tui ? Motion.tuiT.leave : (lowPower ? 90 : 130)
    readonly property int slide: reduced ? 0 : tui ? Motion.tuiT.slide : (lowPower ? 100 : 160)
    readonly property int press: reduced || lowPower || tui ? 0 : 80
    readonly property real pressScale: tui ? 1 : 0.97
    // A whole row (a setting, a list entry) gives only a little under the pointer; a key gives more.
    readonly property real rowPressScale: tui ? 1 : 0.99
    // TUI's blinking block caret: on and off this long each; steady when motion is reduced or effects trimmed.
    readonly property int blink: reduced || lowPower ? 0 : 530
    // Hover and press tints for keys and rows without a fill of their own, translucent so they work on any surface.
    // Keys take the stronger one; whole rows the lighter, so a long list doesn't flash. TUI keeps both faint: its
    // hover is brighter, underlined text.
    function keyWash(down) {
        return tui ? tint(text, down ? 0.1 : 0.06) : Qt.rgba(1, 1, 1, down ? 0.1 : 0.06);
    }
    function rowWash(down) {
        return tui ? tint(text, down ? 0.06 : 0.035) : Qt.rgba(1, 1, 1, down ? 0.06 : 0.035);
    }
    // cubic-bezier(.2, .8, .2, 1) for Easing.BezierSpline.
    readonly property var easeOut: [0.2, 0.8, 0.2, 1, 1, 1]
    function luminance(color) {
        const channel = value => value <= 0.04045 ? value / 12.92 : Math.pow((value + 0.055) / 1.055, 2.4);
        return 0.2126 * channel(color.r) + 0.7152 * channel(color.g) + 0.0722 * channel(color.b);
    }
    function contrast(first, second) {
        const a = luminance(first), b = luminance(second);
        return (Math.max(a, b) + 0.05) / (Math.min(a, b) + 0.05);
    }
    // A colour at the given opacity, for washes, edges and see-through surfaces drawn from a token.
    function tint(color, opacity) {
        return Qt.rgba(color.r, color.g, color.b, opacity);
    }
    function mix(first, second, fraction) {
        return Qt.rgba(first.r * (1 - fraction) + second.r * fraction,
                       first.g * (1 - fraction) + second.g * fraction,
                       first.b * (1 - fraction) + second.b * fraction, 1);
    }
}
