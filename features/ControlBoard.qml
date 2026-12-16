pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../core"
import "../services"
import "../components" as C
import "../core/format.js" as Format

// Control's main page in the TUI style: numbered blocks (C.Block) instead of tiles and cards. Connections (Wi-Fi,
// Bluetooth, AirDrop, VPN; each row opens its page) beside the plain on/off tiles as switches, then levels, the output
// with its devices and app levels, Scene beside Focus (Focus alone when there are no Scenes), and now playing. The
// tiles and sections follow Settings → Control center like the Rack page; the state and requests are Control's own
// (`control`). Number keys 1–9 move the keyboard into a block (focusBlock).
ColumnLayout {
    id: board
    // The Control page: its tiles, levels, devices and helpers.
    required property var control
    visible: Theme.tui && ShellState.detail === ""
    Layout.fillWidth: true
    spacing: Theme.lines(0.6)
    readonly property var connectionIds: control.shownTiles.filter(id => ["wifi", "bluetooth", "airdrop"].indexOf(id) >= 0)
    readonly property var toggleIds: control.shownTiles.filter(id => ["wifi", "bluetooth", "airdrop"].indexOf(id) < 0)
    readonly property bool vpnShown: (Network.vpn.connections || []).length > 0
    readonly property bool sceneShown: control.arrangement.sections.scenes && Scenes.list.length > 0
    // Every block in page order; the shown ones are numbered 1, 2, 3… in that order.
    readonly property var blocks: [connections, toggles, levels, output, scene, focusModule, playing]
    readonly property var shownBlocks: blocks.filter(block => block.visible)
    function numberOf(block) {
        return shownBlocks.indexOf(block) + 1;
    }
    function lower(text) {
        return String(text || "").toLowerCase();
    }
    function focusBlock(number) {
        const block = shownBlocks[number - 1];
        return !!block && block.enter();
    }
    // The page Scene opens to show every Scene, Save and Update: the block takes the whole width.
    property bool sceneOpen: false
    onVisibleChanged: if (!visible) sceneOpen = false

    // A Bluetooth row reads as the one device and its battery, a count, or on and off.
    readonly property var bluetoothConnected: Services.bluetoothDevices.filter(device => device.connected)
    readonly property var wifiCurrent: (Network.wifi.networks || []).find(network => network.connected) || null

    // An app's level: a neutral letter tag, the name, a slim level and the value.
    component AppRow: RowLayout {
        id: appRow
        required property var modelData
        required property int index
        readonly property string name: board.control.streamName(modelData)
        readonly property bool muted: !!modelData.audio && modelData.audio.muted
        Layout.fillWidth: true
        Layout.preferredHeight: Theme.lines(1.4)
        Layout.leftMargin: Math.round(Theme.cell * 0.75)
        Layout.rightMargin: Math.round(Theme.cell * 0.75)
        spacing: Theme.cell
        Rectangle {
            Layout.preferredWidth: Theme.icon
            Layout.preferredHeight: Theme.icon
            radius: Theme.radiusSegment
            color: Theme.raised
            C.Label {
                anchors.centerIn: parent
                text: appRow.name.charAt(0).toUpperCase()
                color: Theme.textSecondary
                font.pixelSize: Theme.caption
                font.weight: Font.Bold
                elide: Text.ElideNone
            }
        }
        C.Label {
            text: appRow.name.toLowerCase()
            color: Theme.textSecondary
            font.pixelSize: Theme.label
            Layout.preferredWidth: Theme.cells(8)
        }
        Slider {
            id: appSlider
            Layout.fillWidth: true
            implicitHeight: Theme.lines(1.4)
            padding: 0
            from: 0
            to: 1
            stepSize: 0.01
            value: board.control.level(appRow.modelData)
            wheelEnabled: true
            hoverEnabled: true
            enabled: !!appRow.modelData.audio
            Accessible.name: appRow.name + " volume"
            onMoved: board.control.setLevel(appRow.modelData, value, v => Services.setStreamVolume(appRow.modelData, v))
            background: C.CellBar {
                y: (appSlider.height - height) / 2
                width: appSlider.width
                value: appSlider.visualPosition
                color: appRow.muted ? Theme.textFaint : Theme.accent
                tracking: appSlider.pressed
            }
            handle: Rectangle {
                x: appSlider.visualPosition * (appSlider.availableWidth - width)
                y: (appSlider.height - height) / 2
                width: 10
                height: 10
                radius: 5
                visible: appSlider.hovered || appSlider.pressed || appSlider.visualFocus
                color: Theme.knob
                C.FocusRing {
                    visible: appSlider.visualFocus
                    inset: 4
                }
            }
        }
        C.Label {
            text: appRow.muted ? "muted" : String(Math.round(appSlider.value * 100)) + "%"
            color: appRow.muted ? Theme.textDim : Theme.textSecondary
            font.pixelSize: Theme.small
            font.features: {"tnum": 1}
            horizontalAlignment: Text.AlignRight
            Layout.preferredWidth: Theme.cells(5)
        }
    }

    // An update waiting, or what the last one brought: its page lists the changes.
    C.ListRow {
        visible: Updates.available || !!Updates.recent
        Layout.fillWidth: true
        compact: true
        chevron: true
        checkmark: false
        lit: Updates.available
        text: Updates.available ? "Update available" : "Updated to " + Updates.installed
        value: Updates.available ? Updates.installed + " → " + Updates.latest : "what changed"
        glyph: "update"
        hint: "What changed"
        onClicked: ShellState.detail = "update"
    }
    RowLayout {
        visible: board.connectionIds.length > 0 || board.vpnShown || board.toggleIds.length > 0
        Layout.fillWidth: true
        spacing: Theme.cells(1.2)
        C.Block {
            id: connections
            visible: board.connectionIds.length > 0 || board.vpnShown
            title: "connections"
            number: board.numberOf(connections)
            Layout.fillWidth: true
            Layout.preferredWidth: 115
            Layout.alignment: Qt.AlignTop
            Repeater {
                model: board.connectionIds
                C.ListRow {
                    id: connection
                    required property string modelData
                    readonly property var info: board.control.tile(modelData)
                    readonly property bool wifi: modelData === "wifi"
                    Layout.fillWidth: true
                    compact: true
                    chevron: true
                    checkmark: false
                    glyph: info.glyph
                    lit: info.selected
                    text: wifi ? (board.wifiCurrent ? board.wifiCurrent.name : "Wi-Fi")
                        : modelData === "bluetooth" ? (board.bluetoothConnected.length === 1 ? board.bluetoothConnected[0].name || "Bluetooth" : "Bluetooth")
                        : info.text
                    value: {
                        if (wifi)
                            return board.wifiCurrent ? "" : board.lower(info.subtitle);
                        if (modelData === "bluetooth") {
                            const one = board.bluetoothConnected.length === 1 ? board.bluetoothConnected[0] : null;
                            return one ? (one.batteryAvailable ? Math.round(one.battery * 100) + "%" : "on")
                                 : board.bluetoothConnected.length ? board.bluetoothConnected.length + " on" : board.lower(info.subtitle);
                        }
                        return board.lower(info.subtitle);
                    }
                    hint: info.detailHint
                    enabled: info.enabled || modelData !== "bluetooth"
                    Accessible.description: info.subtitle
                    onClicked: connection.info.detail === "airdrop" ? ShellState.open("airdrop") : ShellState.detail = connection.info.detail
                    trailing: C.SignalBars {
                        visible: connection.wifi && !!board.wifiCurrent
                        bars: board.wifiCurrent ? board.control.signalBars(board.wifiCurrent.signal) : 0
                        Layout.alignment: Qt.AlignVCenter
                    }
                }
            }
            // NetworkManager's VPN profiles live on the Wi-Fi page.
            C.ListRow {
                visible: board.vpnShown
                Layout.fillWidth: true
                compact: true
                chevron: true
                checkmark: false
                glyph: "shield"
                lit: !!Network.activeVpn
                text: Network.activeVpn ? Network.activeVpn.name : "VPN"
                value: Network.activeVpn ? "on" : "off"
                hint: "VPN profiles"
                onClicked: ShellState.detail = "wifi"
            }
        }
        // Every plain on/off tile, as a switch.
        C.Block {
            id: toggles
            visible: board.toggleIds.length > 0
            title: "toggles"
            number: board.numberOf(toggles)
            Layout.fillWidth: true
            Layout.preferredWidth: 100
            Layout.alignment: Qt.AlignTop
            Repeater {
                model: board.toggleIds
                C.Toggle {
                    id: toggle
                    required property string modelData
                    readonly property var info: board.control.tile(modelData)
                    Layout.fillWidth: true
                    switchFirst: true
                    flat: true
                    text: info.text
                    selected: info.selected
                    enabled: info.enabled
                    description: ""
                    onClicked: board.control.activateTile(toggle.modelData)
                }
            }
        }
    }
    // Volume (with its glow), microphone and brightness; each glyph mutes, the note opens the mixer.
    C.Block {
        id: levels
        visible: board.control.arrangement.sections.levels
        title: "levels"
        number: board.numberOf(levels)
        note: Services.audioAvailable ? "mixer ›" : ""
        noteHint: "Mixer"
        onNoteClicked: ShellState.detail = "audio"
        Layout.fillWidth: true
        C.SliderRow {
            Layout.fillWidth: true
            title: "Volume"
            shortTitle: "volume"
            glow: true
            muteable: true
            muted: Services.muted
            onIconClicked: Services.toggleMute()
            value: Services.volume
            maximum: ShellState.setting("amplification") ? 1.5 : 1
            enabled: Services.audioAvailable
            onMoved: value => Services.setVolume(value)
        }
        C.SliderRow {
            Layout.fillWidth: true
            visible: Services.audioAvailable && !!Services.input
            title: "Microphone"
            shortTitle: "mic"
            glyph: "mic"
            mutedGlyph: "mic-off"
            muteable: true
            muted: Services.micMuted
            onIconClicked: Services.toggleMicMute()
            value: Services.micVolume
            onMoved: value => Services.setMicVolume(value)
        }
        C.SliderRow {
            Layout.fillWidth: true
            title: "Brightness"
            shortTitle: "bright"
            glyph: "sun"
            // Desktops have no backlight; setting it needs brightnessctl.
            visible: ShellState.brightness >= 0 && Backend.has("brightnessctl", true)
            value: Math.max(0, ShellState.brightness)
            onMoved: value => board.control.setBrightness(value)
        }
    }
    // The real sinks side by side, the chosen one with a live meter; apps playing now follow it.
    C.Block {
        id: output
        visible: board.control.arrangement.sections.levels && Services.audioAvailable && Services.audioOutputs.length > 0
        title: "output"
        number: board.numberOf(output)
        note: "playing apps follow"
        Layout.fillWidth: true
        spacing: Theme.lines(0.2)
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Math.round(Theme.cell * 0.75)
            Layout.rightMargin: Math.round(Theme.cell * 0.75)
            Layout.bottomMargin: Theme.lines(0.1)
            spacing: Math.round(Theme.cell * 0.75)
            Accessible.role: Accessible.Grouping
            Accessible.name: "Sound output"
            Repeater {
                model: Services.audioOutputs.slice(0, 3)
                C.Button {
                    id: device
                    required property var modelData
                    readonly property string name: board.control.outputName(modelData)
                    selected: modelData === Services.output
                    implicitHeight: Theme.lines(1.4)
                    leftPadding: Theme.cell
                    rightPadding: Theme.cell
                    topPadding: 0
                    bottomPadding: 0
                    hint: modelData.description || name
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    Accessible.name: name
                    Accessible.role: Accessible.RadioButton
                    Accessible.checkable: true
                    Accessible.checked: selected
                    onClicked: Services.setOutput(modelData)
                    contentItem: RowLayout {
                        spacing: Math.round(Theme.cell * 0.9)
                        C.Icon {
                            name: board.control.outputGlyph(device.modelData.description || device.name)
                            color: device.selected ? Theme.accent : Theme.textDim
                        }
                        C.Label {
                            text: device.name
                            color: device.foreground
                            font.pixelSize: Theme.label
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                        }
                        ControlLevelBars {
                            visible: device.selected
                            live: NowPlaying.playing && !Services.muted
                        }
                    }
                }
            }
        }
        Repeater {
            model: Services.audioStreams
            AppRow {}
        }
    }
    // Scene beside Focus; Focus takes the row alone when there are no Scenes. Scene's note opens it across the
    // whole width with every Scene, Save and Update (Control's Scene module).
    GridLayout {
        visible: board.sceneShown || board.control.arrangement.sections.focus
        Layout.fillWidth: true
        columns: board.sceneOpen ? 1 : 2
        columnSpacing: Theme.cells(1.2)
        rowSpacing: Theme.lines(0.6)
        C.Block {
            id: scene
            visible: board.sceneShown
            title: "scene"
            number: board.numberOf(scene)
            note: board.sceneOpen ? "less ‹" : Scenes.busy ? "switching…" : Scenes.changed ? "changed ›" : "all ›"
            noteHint: board.sceneOpen ? "Fewer Scenes" : "All Scenes, Save and Update"
            spinning: Scenes.busy && !board.sceneOpen
            onNoteClicked: board.sceneOpen = !board.sceneOpen
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.alignment: Qt.AlignTop
            C.Segmented {
                visible: !board.sceneOpen
                Layout.fillWidth: true
                enabled: !Scenes.busy
                model: [{key: "", text: "none", hint: "Plain desktop"}].concat(Scenes.recent.map(s => ({key: s.id, text: s.name.toLowerCase(), hint: Scenes.summary(s)})))
                current: Scenes.recent.some(s => s.id === Scenes.current) || Scenes.current === "" ? Scenes.current : null
                onActivated: key => Scenes.switchTo(key)
            }
            ControlScene {
                visible: board.sceneOpen
                showAll: true
                Layout.fillWidth: true
            }
        }
        // A focus session: popups held, its time in the bar, then one digest of what came in. The note opens its page.
        C.Block {
            id: focusModule
            visible: board.control.arrangement.sections.focus
            title: "focus"
            number: board.numberOf(focusModule)
            note: Focus.paused ? "paused ›" : Focus.active ? Focus.minutesText(Focus.remainingSeconds) + " ›" : "idle ›"
            noteHint: "Focus page"
            onNoteClicked: ShellState.detail = "focus"
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.columnSpan: scene.visible ? 1 : 2
            Layout.alignment: Qt.AlignTop
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.cell
                C.Segmented {
                    Layout.fillWidth: true
                    model: [{key: 0, text: "off", hint: "Focus off"}, {key: 25, text: "25", hint: "Focus for 25 minutes"},
                            {key: 50, text: "50", hint: "Focus for 50 minutes"}, {key: 90, text: "90", hint: "Focus for 90 minutes"}]
                    current: Focus.active ? Focus.lastMinutes : 0
                    onActivated: key => key === 0 ? Focus.end(true) : Focus.start(key)
                }
                ControlSmallKey {
                    visible: Focus.active
                    text: "+5"
                    hint: "Five more minutes"
                    onClicked: Focus.extend(5)
                }
            }
        }
    }
    // The player: cover, title and artist (they open the Player), a small live spectrum, the transport keys with
    // play filled, then the track's progress.
    C.Block {
        id: playing
        readonly property var player: Services.player
        readonly property bool seekable: !!player && player.lengthSupported && player.positionSupported && player.length > 0
        visible: board.control.arrangement.sections.media
        title: "now playing"
        number: board.numberOf(playing)
        note: player ? board.lower(player.identity) : ""
        Layout.fillWidth: true
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Math.round(Theme.cell * 0.75)
            Layout.rightMargin: Math.round(Theme.cell * 0.75)
            spacing: Theme.cells(1.4)
            C.Button {
                id: track
                flat: true
                hint: "Player"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                implicitHeight: Theme.lines(2.6)
                padding: 0
                leftPadding: 0
                rightPadding: Math.round(Theme.cell / 2)
                Accessible.name: "Player, " + (playing.player ? playing.player.trackTitle || "Now playing" : "nothing playing")
                onClicked: ShellState.detail = "media"
                background: Rectangle {
                    radius: Theme.radiusKey
                    color: track.engaged ? Theme.keyWash(track.down) : "transparent"
                }
                contentItem: RowLayout {
                    spacing: Theme.cells(1.4)
                    C.CoverArt {
                        Layout.preferredWidth: Theme.lines(2.2)
                        Layout.preferredHeight: Theme.lines(2.2)
                        source: NowPlaying.artFile
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 2
                        C.Label {
                            text: playing.player ? playing.player.trackTitle || "Now playing" : "Nothing playing"
                            Layout.fillWidth: true
                        }
                        C.Label {
                            text: playing.player ? playing.player.trackArtist || playing.player.identity : "Player"
                            color: Theme.textDim
                            Layout.fillWidth: true
                        }
                    }
                }
            }
            C.Spectrum {
                active: playing.visible && NowPlaying.playing && ShellState.setting("visualizer") && !Theme.reduced && !Theme.lowPower
                visible: available && active
                bars: 7
                spacing: 2
                floor: 3
                Layout.preferredWidth: 7 * 3 + 6 * 2
                Layout.preferredHeight: Theme.lines(1.1)
            }
            RowLayout {
                spacing: 4
                C.Button {
                    glyph: "previous"
                    flat: true
                    hint: "Previous"
                    implicitWidth: 26
                    implicitHeight: 24
                    padding: 0
                    enabled: !!playing.player && playing.player.canGoPrevious
                    onClicked: playing.player.previous()
                }
                C.Button {
                    glyph: playing.player && playing.player.isPlaying ? "pause" : "play"
                    hint: playing.player && playing.player.isPlaying ? "Pause" : "Play"
                    accent: true
                    implicitWidth: 26
                    implicitHeight: 24
                    padding: 0
                    enabled: !!playing.player && playing.player.canTogglePlaying
                    onClicked: playing.player.togglePlaying()
                }
                C.Button {
                    glyph: "next"
                    flat: true
                    hint: "Next"
                    implicitWidth: 26
                    implicitHeight: 24
                    padding: 0
                    enabled: !!playing.player && playing.player.canGoNext
                    onClicked: playing.player.next()
                }
            }
        }
        RowLayout {
            visible: playing.seekable
            Layout.fillWidth: true
            Layout.leftMargin: Math.round(Theme.cell * 0.75)
            Layout.rightMargin: Math.round(Theme.cell * 0.75)
            Layout.topMargin: Theme.lines(0.3)
            spacing: Theme.cell
            C.Label {
                text: Format.clock(seek.value)
                color: Theme.textDim
                font.pixelSize: Theme.small
                font.features: {"tnum": 1}
                Layout.preferredWidth: Theme.cells(5)
            }
            Slider {
                id: seek
                Layout.fillWidth: true
                implicitHeight: Theme.lines(1.2)
                padding: 0
                enabled: !!playing.player && playing.player.canSeek
                from: 0
                to: playing.player ? Math.max(1, playing.player.length) : 1
                value: playing.player ? playing.player.position : 0
                stepSize: 5
                hoverEnabled: true
                Accessible.name: "Track position"
                // Seek once on release rather than on every drag step.
                onPressedChanged: if (!pressed && playing.player)
                    playing.player.position = value
                onMoved: if (!pressed && playing.player)
                    playing.player.position = value
                background: C.CellBar {
                    y: (seek.height - height) / 2
                    width: seek.width
                    value: seek.visualPosition
                    tracking: seek.pressed
                }
                handle: Rectangle {
                    x: seek.visualPosition * (seek.availableWidth - width)
                    y: (seek.height - height) / 2
                    width: seek.pressed ? 12 : 10
                    height: width
                    radius: width / 2
                    color: Theme.knob
                    C.FocusRing {
                        visible: seek.visualFocus
                        inset: 4
                    }
                }
            }
            C.Label {
                text: Format.clock(playing.player ? playing.player.length : 0)
                color: Theme.textDim
                font.pixelSize: Theme.small
                font.features: {"tnum": 1}
                horizontalAlignment: Text.AlignRight
                Layout.preferredWidth: Theme.cells(5)
            }
        }
        // The position moves on its own while playing; the player only says so when asked.
        Timer {
            interval: 1000
            repeat: true
            running: playing.visible && playing.seekable && !!playing.player?.isPlaying && !seek.pressed
            onTriggered: playing.player?.positionChanged()
        }
    }
}
