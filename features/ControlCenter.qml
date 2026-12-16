pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import "../core"
import "../core/controlItems.js" as ControlItems
import "../services"
import "../components" as C
import "../core/format.js" as Format
import "../core/power.js" as PowerNames

FocusScope {
    id: root
    readonly property string title: ({wifi: "Network", bluetooth: "Network", audio: "Sound", power: "Battery & power", media: "Player", tray: "System tray", update: "Update", focus: "Focus"})[ShellState.detail] || "Control"
    // Beside the title on the main page: the battery, or the power mode; it opens Battery & power.
    readonly property string headerNote: {
        if (ShellState.detail !== "")
            return "";
        const mode = PowerNames.modeName(PowerModes.profiles.active);
        if (!Services.batteryAvailable)
            return mode || "Power modes";
        const seconds = Services.batterySeconds;
        const span = Format.shortSpan(seconds);
        // TUI: the gauge before it says what it is: "79% · 3h 12m".
        if (Theme.tui)
            return Math.round(Services.batteryPercent) + "%" + (Services.batteryCharging ? (span ? " · full in " + span : " · charging") : span ? " · " + span : "");
        return "Battery " + Math.round(Services.batteryPercent) + "%" + (Services.batteryCharging ? (span ? " · full in " + span : " · charging") : span ? " · " + span + " left" : "");
    }
    // TUI: the battery as a ten-cell gauge before the note.
    readonly property real headerGauge: Theme.tui && ShellState.detail === "" && Services.batteryAvailable ? Services.batteryPercent / 100 : -1
    readonly property string noteHint: "Battery and power modes"
    function noteClicked() {
        ShellState.detail = "power";
    }
    readonly property bool canGoBack: ShellState.detail !== ""
    // Settings → Control center orders the tiles and buttons and turns parts off.
    readonly property var arrangement: ControlItems.layout(ShellState.setting("controlLayout"))
    readonly property var shownTiles: arrangement.tiles.filter(tile => tile.shown && (tile.id !== "wifi" || Network.wifiAvailable)
                                                                        && (tile.id !== "lid" || Backend.capabilities.lid !== false)
                                                                        && (tile.id !== "airdrop" || AirDrop.available)).map(tile => tile.id)
    // What a tile shows. Wi-Fi and Bluetooth also open their page; the others are plain switches.
    function tile(id) {
        if (id === "wifi") {
            const current = (Network.wifi.networks || []).find(n => n.connected);
            return {text: "Wi-Fi", glyph: Network.wifi.powered ? "wifi" : "wifi-off", selected: Network.wifi.state === "connected",
                    subtitle: root.pendingMethod === "wifi.power" ? "Updating…" : current ? current.name : Network.wifi.powered ? "Not connected" : "Off",
                    hint: Network.wifi.powered ? "Turn Wi-Fi off" : "Turn Wi-Fi on", detail: "wifi", detailHint: "Wi-Fi networks", enabled: !root.acting};
        }
        if (id === "bluetooth") {
            const connected = Services.bluetoothDevices.filter(d => d.connected);
            const count = connected.length;
            // One device reads as its name and battery; more as a count.
            const one = count === 1 ? (connected[0].name || "1 connected") + (connected[0].batteryAvailable ? " · " + Math.round(connected[0].battery * 100) + "%" : "") : "";
            return {text: "Bluetooth", glyph: "bluetooth", selected: Services.bluetoothEnabled,
                    subtitle: !Services.bluetoothAvailable ? "Unavailable" : one || (count ? count + " connected" : Services.bluetoothEnabled ? "On" : "Off"),
                    hint: Services.bluetoothEnabled ? "Turn Bluetooth off" : "Turn Bluetooth on", detail: "bluetooth", detailHint: "Bluetooth devices",
                    enabled: Services.bluetoothAvailable};
        }
        // Visible to devices nearby for ten minutes; the arrow opens the AirDrop panel.
        if (id === "airdrop") {
            const visible = AirDrop.mode === "visible";
            return {text: "AirDrop", glyph: "airdrop", selected: visible,
                    subtitle: AirDrop.countPending > 0 ? "Request waiting" : AirDrop.progress >= 0 ? Math.round(AirDrop.progress * 100) + "%"
                            : AirDrop.error ? "Needs attention"
                            : visible ? "Visible · " + Math.ceil(AirDrop.visibleLeft / 60) + " min" : AirDrop.mode === "background" ? "Background" : "Off",
                    hint: visible ? "Stop being visible" : "Be visible for 10 minutes", detail: "airdrop", detailHint: "AirDrop", enabled: true};
        }
        const toggle = ({
                dnd: {text: "Do not disturb", glyph: "bell-off", on: ShellState.setting("dnd"), subtitle: "Popups hidden", busy: false},
                awake: {text: "Stay awake", glyph: "moon", on: ShellState.presentation, subtitle: "Screen stays on", busy: false},
                grayscale: {text: "Greyscale", glyph: "palette", on: ShellState.grayscale, subtitle: "Colours off", busy: ShellState.grayscaleBusy},
                night: {text: "Night light", glyph: "cloud-moon", on: ShellState.nightLight, subtitle: "Warmer colours", busy: ShellState.grayscaleBusy},
                lid: {text: "Lid closed", glyph: "laptop", on: ShellState.lidAwake, subtitle: "Stays awake", busy: ShellState.lidBusy}
            })[id];
        return {text: toggle.text, glyph: toggle.glyph, selected: toggle.on, subtitle: toggle.on ? toggle.subtitle : "Off", hint: "",
                detail: "", detailHint: "", enabled: !toggle.busy, switch: true};
    }
    function activateTile(id) {
        if (id === "wifi")
            root.perform("wifi.power", {powered: !Network.wifi.powered}, () => Network.refresh());
        else if (id === "bluetooth")
            Services.bluetoothPower(!Services.bluetoothEnabled);
        else if (id === "airdrop")
            AirDrop.toggleVisible();
        else if (id === "dnd")
            ShellState.setSetting("dnd", !ShellState.setting("dnd"));
        else if (id === "awake")
            ShellState.presentation = !ShellState.presentation;
        else if (id === "grayscale")
            ShellState.toggleGrayscale();
        else if (id === "night")
            ShellState.toggleNightLight();
        else if (id === "lid")
            ShellState.toggleLidAwake();
    }
    function back() {
        ShellState.detail = "";
    }
    // The backlight follows the slider at once; the helper is asked once the slider rests a moment.
    function setBrightness(value) {
        ShellState.brightness = value;
        brightnessDebounce.restart();
    }
    // The Player is laid out wider, at its own 460 px, and Focus at 440. TUI: the blocks take 480 throughout.
    readonly property int panelWidth: Theme.tui ? 480 : ShellState.detail === "media" ? 460 : ShellState.detail === "focus" ? 440 : 420
    readonly property var headerChip: ShellState.detail === "focus" ? focusView.chip : null
    // Fits the page, header and padding included, within an 820 px ceiling (the host keeps it on the screen).
    readonly property int panelHeight: preferredContentHeight > 0 ? Math.max(200, Math.min(820, preferredContentHeight + 70)) : 620
    readonly property Component headerTools: ShellState.detail === "" ? settingsTool : ["wifi", "power", "update"].indexOf(ShellState.detail) >= 0 ? refreshTool : null
    // Settings → Control center is one of Settings' pages; this is the way there.
    Component {
        id: settingsTool
        C.Button {
            id: settingsKey
            glyph: "sliders"
            hint: "Settings"
            implicitWidth: Theme.tui ? 24 : 32
            implicitHeight: Theme.tui ? 22 : 32
            flat: Theme.tui
            padding: Theme.tui ? 0 : 8
            // TUI: a small header key that lights under the pointer.
            background: Rectangle {
                radius: Theme.radiusKey
                color: Theme.tui ? (settingsKey.engaged ? Theme.keyWash(settingsKey.down) : "transparent") : settingsKey.hovered || settingsKey.down || settingsKey.visualFocus ? Theme.mix(Theme.module, Theme.text, 0.05) : Theme.module
                Behavior on color {
                    ColorAnimation {
                        duration: Theme.fast
                    }
                }
                C.Raise {
                    resting: true
                    sunk: settingsKey.sunk
                }
            }
            onClicked: ShellState.open("settings")
        }
    }
    Component {
        id: refreshTool
        C.Button {
            glyph: "refresh"
            flat: true
            hint: "Refresh"
            implicitWidth: Theme.tui ? 24 : 32
            implicitHeight: Theme.tui ? 22 : 32
            padding: Theme.tui ? 0 : 8
            enabled: !root.busy && !Updates.checking
            spinning: ShellState.detail === "update" ? Updates.checking
                    : ["wifi.list", "wifi.power", "wifi.forget", "power.profiles"].indexOf(root.pendingMethod) >= 0
            onClicked: root.refresh(true)
        }
    }
    readonly property int preferredContentHeight: Math.ceil(controlContent.implicitHeight + (errorLabel.visible ? errorLabel.implicitHeight + 10 : 0) + (actionFooter.visible ? actionFooter.implicitHeight + 10 : 0) + (keyFooter.visible ? keyFooter.implicitHeight + 10 : 0))
    property string error: ""
    // The output's live level, which the Sound view's strips read.
    readonly property alias outputMeter: outputLevel
    // A request is running exactly while pendingMethod names it.
    readonly property bool busy: pendingMethod !== ""
    // Busy with something the user asked for; background list refreshes don't dim the page.
    readonly property bool acting: busy && ["wifi.list", "power.profiles"].indexOf(pendingMethod) < 0
    // The VPN profile being connected or disconnected, while that request runs.
    property string pendingVpn: ""
    property string pendingMethod: ""
    property string joiningPath: ""
    property int requestGeneration: 0
    property var selectedNetwork: null
    // Kept outside the network rows: refreshes recreate them while you type.
    property string passwordDraft: ""
    // Scan's short wait for results, read by the Wi-Fi view.
    readonly property Timer scanTimer: scanWait
    // The form for a network that doesn't announce its name.
    property bool hiddenOpen: false
    // The DNS form under the network in use: the access point it was opened for (none when closed), the choice and
    // the servers typed for Custom.
    property string dnsPath: ""
    property string dnsMode: "auto"
    property string dnsDraft: ""
    function openDns(network) {
        const dns = network.dns || {mode: "auto", servers: []};
        forgetPath = "";
        dnsMode = dns.mode;
        dnsDraft = dns.mode === "custom" ? dns.servers.join(" ") : "";
        dnsPath = network.path;
    }
    function saveDns() {
        if (busy || !dnsPath || (dnsMode === "custom" && dnsDraft.trim() === ""))
            return;
        perform("wifi.dns", {path: dnsPath, mode: dnsMode, servers: dnsDraft}, () => {
            dnsPath = "";
            refresh();
        });
    }
    TrayMenu {
        id: trayMenu
    }
    property bool passwordVisible: false
    // The mixer's device list under its header: "out", "in" or none.
    property string deviceChooser: ""
    // Connected first, then paired, then nearby; nameless discoveries stay folded away.
    property bool showAllDevices: false
    function unnamed(device) {
        const name = device.name || "";
        return !name || /^([0-9a-f]{2}[-:]){5}[0-9a-f]{2}$/i.test(name);
    }
    readonly property var sortedDevices: {
        const rank = device => device.connected ? 0 : device.paired ? 1 : unnamed(device) ? 3 : 2;
        return Services.bluetoothDevices.slice().sort((a, b) => rank(a) - rank(b) || (a.name || "").localeCompare(b.name || ""));
    }
    readonly property int hiddenDevices: sortedDevices.filter(device => !device.paired && !device.connected && unnamed(device)).length
    readonly property var shownDevices: showAllDevices ? sortedDevices : sortedDevices.filter(device => device.paired || device.connected || !unnamed(device))
    readonly property var pairedDevices: sortedDevices.filter(device => device.paired)
    readonly property var nearbyDevices: shownDevices.filter(device => !device.paired)
    readonly property var autoConnectList: ShellState.setting("bluetoothAutoConnect")
    property var pairing: null
    // The Wi-Fi network waiting for a confirmation to be forgotten.
    property string forgetPath: ""
    // The device whose options are open, and the connects and disconnects the shell has under way.
    property string expandedDevice: ""
    property var bluetoothWork: ({})
    function setWork(path, kind) {
        const next = Object.assign({}, bluetoothWork);
        if (kind)
            next[path] = kind;
        else
            delete next[path];
        bluetoothWork = next;
    }
    // Tapping a device: connect or disconnect it through the helper (so auto-connect knows), or pair a new one.
    function bluetoothActivate(device) {
        const path = device.dbusPath;
        if (bluetoothWork[path] || !Services.bluetoothEnabled)
            return;
        if (!device.paired) {
            Services.bluetoothScan(false);
            perform("bluetooth.pair", {path: path}, () => {});
            return;
        }
        const kind = device.connected ? "disconnect" : "connect";
        setWork(path, kind);
        error = "";
        Backend.request("bluetooth." + kind, {path: path}, (r, e) => {
            root.setWork(path, "");
            if (e && e.code !== "cancelled")
                root.error = e.message;
        }, {owner: root});
    }
    function toggleAutoConnect(device) {
        const address = String(device.address).toUpperCase();
        const list = autoConnectList.slice();
        const at = list.indexOf(address);
        if (at >= 0)
            list.splice(at, 1);
        else
            list.push(address);
        ShellState.setSetting("bluetoothAutoConnect", list);
    }
    // Mixer: the app stream played alone, and the mute states it covered, to give back when solo ends.
    property var soloTarget: null
    property var soloSaved: ({})
    function toggleSolo(node) {
        const target = soloTarget;
        restoreSolo();
        if (target === node || !node)
            return;
        const saved = {};
        for (const stream of Services.audioStreams) {
            if (!stream.audio)
                continue;
            saved[stream.id] = stream.audio.muted;
            stream.audio.muted = stream !== node;
        }
        soloSaved = saved;
        soloTarget = node;
    }
    function restoreSolo() {
        if (!soloTarget)
            return;
        for (const stream of Services.audioStreams)
            if (stream.audio && soloSaved[stream.id] !== undefined)
                stream.audio.muted = soloSaved[stream.id];
        soloTarget = null;
        soloSaved = {};
    }
    // Pan of a stereo node from its two channel volumes: -1 (left) … 1 (right). Mono nodes stay centred.
    function balance(node) {
        const levels = node && node.audio ? node.audio.volumes || [] : [];
        if (levels.length !== 2)
            return 0;
        const loudest = Math.max(levels[0], levels[1]);
        return loudest > 0 ? (levels[1] - levels[0]) / loudest : 0;
    }
    // A panned node's level is its louder channel; moving the fader keeps the pan.
    function level(node) {
        if (!node || !node.audio)
            return 0;
        const levels = node.audio.volumes || [];
        return Math.abs(balance(node)) > 0.01 ? Math.max(levels[0], levels[1]) : node.audio.volume;
    }
    function setPanned(node, value, pan) {
        node.audio.volumes = [value * Math.min(1, 1 - pan), value * Math.min(1, 1 + pan)];
    }
    function setLevel(node, value, setter) {
        const pan = balance(node);
        if (Math.abs(pan) > 0.01 && node && node.audio)
            setPanned(node, Math.max(0, Math.min(node === Services.output && ShellState.setting("amplification") ? 1.5 : 1, value)), pan);
        else
            setter(value);
    }
    function setBalance(node, pan) {
        if (!node || !node.audio || (node.audio.volumes || []).length !== 2)
            return;
        setPanned(node, level(node), Math.abs(pan) < 0.05 ? 0 : Math.max(-1, Math.min(1, pan)));
    }
    // The power row: Restart asks for a second press; a session action closes the panel first.
    property bool restartArmed: false
    // The power row's keys in Settings → Control center's order.
    readonly property var footerKeys: arrangement.footer.filter(item => item.shown).reduce((keys, item) => keys.concat(({
            capture: ["capture"],
            lock: ["lock"],
            session: ["sleep", "restart", "poweroff"]
        })[item.id] || []), [])
    // What a power-row key does; Restart asks for a second press first.
    function footerAction(key) {
        if (key === "capture") {
            ShellState.open("capture");
        } else if (leaving) {
            return;
        } else if (key === "lock") {
            ShellState.action("lock");
        } else if (key === "sleep") {
            ShellState.action("suspend");
        } else if (key === "restart") {
            if (restartArmed) {
                endSession("reboot");
            } else {
                restartArmed = true;
                restartDisarm.restart();
            }
        }
    }
    // TUI, on the main page: 1–9 move into that block, and the footer's letters press its keys. Keys a control
    // takes itself (typing a Scene's name) never get here.
    Keys.onPressed: event => {
        if (!Theme.tui || ShellState.detail !== "" || event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))
            return;
        if (event.key >= Qt.Key_1 && event.key <= Qt.Key_9) {
            const board = boardLoader.item as ControlBoard;
            event.accepted = !!board && board.focusBlock(event.key - Qt.Key_0);
            return;
        }
        const key = ({[Qt.Key_C]: "capture", [Qt.Key_L]: "lock", [Qt.Key_S]: "sleep", [Qt.Key_R]: "restart"})[event.key];
        if (key && footerKeys.indexOf(key) >= 0) {
            if (!event.isAutoRepeat)
                footerAction(key);
            event.accepted = true;
        }
    }
    // TUI: a footer key as a keycap and its word; Restart, armed, asks "restart?" in the accent.
    component FooterKey: C.Button {
        id: footerKey
        required property string modelData
        readonly property bool armed: modelData === "restart" && root.restartArmed
        flat: true
        selected: armed
        implicitHeight: 24
        leftPadding: 3
        rightPadding: Math.round(Theme.cell / 2)
        topPadding: 0
        bottomPadding: 0
        enabled: modelData === "capture" || !root.leaving
        hint: ({capture: "Capture", lock: "Lock", sleep: "Sleep · locks first", restart: armed ? "Press again to restart" : "Restart"})[modelData]
        Accessible.name: hint
        onClicked: root.footerAction(modelData)
        contentItem: C.KeyHint {
            text: ({capture: "C capture", lock: "L lock", sleep: "S sleep", restart: footerKey.armed ? "R restart?" : "R restart"})[footerKey.modelData]
            textColor: footerKey.armed ? Theme.accentText : footerKey.engaged ? Theme.textSecondary : Theme.textDim
        }
    }
    property bool leaving: false
    function endSession(action) {
        if (leaving)
            return;
        leaving = true;
        ShellState.close();
        ShellState.sessionAction(action);
    }
    property real pageProgress: 1
    NumberAnimation {
        id: pageEntrance
        target: root
        property: "pageProgress"
        from: 0
        to: 1
        duration: Motion.tuiFull ? Math.round(Motion.tuiT.open * 0.8) : Theme.tui ? Theme.fast : Theme.enter
        easing.type: Motion.tuiFull ? Easing.Linear : Easing.OutCubic
    }
    function perform(method, params, callback) {
        const generation = ++requestGeneration;
        const page = ShellState.detail;
        if (Theme.tui)
            joiningPath = method === "wifi.connect" ? params.path : "";
        pendingMethod = method;
        error = "";
        Backend.request(method, params, (r, e) => {
            if (generation !== root.requestGeneration || page !== ShellState.detail)
                return;
            pendingMethod = "";
            if (e) {
                if (method !== "power.profiles")
                    error = method === "wifi.list" ? "Wi-Fi service unavailable" : e.message;
            }
            else if (callback)
                callback(r);
        }, {owner: root});
    }
    function connectSelected() {
        if (busy || !selectedNetwork)
            return;
        const network = selectedNetwork;
        const secret = passwordDraft;
        passwordDraft = "";
        perform("wifi.connect", {
            path: network.path,
            password: secret
        }, () => {
            selectedNetwork = null;
            refresh();
        });
    }
    function cancelPassword() {
        passwordDraft = "";
        passwordVisible = false;
        selectedNetwork = null;
        if (busy && pendingMethod === "wifi.connect")
            perform("wifi.disconnect", {}, () => refresh());
    }
    // `manual`: the header's refresh button, which may also ask GitHub again (opening the Update page doesn't).
    function refresh(manual) {
        if (busy)
            return;
        if (ShellState.detail === "wifi") {
            perform("wifi.list", {}, r => {
                // Rows are rebuilt only when something changed, so hover and focus survive the refresh.
                if (JSON.stringify(r) !== JSON.stringify(Network.wifi))
                    Network.wifi = r;
            });
            Network.refreshVpn();
        }
        if (ShellState.detail === "power")
            perform("power.profiles", {}, r => PowerModes.profiles = r);
        if (ShellState.detail === "update")
            Updates.refresh(manual === true);
    }
    Component.onCompleted: {
        refresh();
        ShellState.run("display.lid.get", {}, r => ShellState.lidAwake = r.enabled);
        ShellState.refreshScreenTint();
        if (ShellState.detail !== "wifi")
            Network.refresh();
        ShellState.run("brightness.get", {}, r => ShellState.brightness = r.available ? r.value : -1);
    }
    Component.onDestruction: {
        restoreSolo();
        requestGeneration++;
        Services.bluetoothScan(false);
        Backend.request("bluetooth.reply", {
            accept: false
        });
    }
    Connections {
        target: ShellState
        function onDetailChanged() {
            pageEntrance.restart();
            root.requestGeneration++;
            root.pendingMethod = "";
            root.error = "";
            root.selectedNetwork = null;
            root.forgetPath = "";
            root.dnsPath = "";
            root.expandedDevice = "";
            root.passwordDraft = "";
            root.passwordVisible = false;
            root.showAllDevices = false;
            root.restartArmed = false;
            root.deviceChooser = "";
            root.restoreSolo();
            scanWait.stop();
            if (root.pairing && ShellState.detail !== "bluetooth") {
                Backend.request("bluetooth.reply", { accept: false });
                root.pairing = null;
                bluetoothView.clearPin();
            }
            root.refresh();
            if (ShellState.detail !== "bluetooth")
                Services.bluetoothScan(false);
        }
    }
    Connections {
        target: Backend
        function onReadyChanged() {
            if (Backend.ready) root.refresh();
        }
        function onEventReceived(name, data) {
            if (name === "bluetooth.prompt") {
                if (ShellState.detail === "bluetooth")
                    root.pairing = data;
                else
                    Backend.request("bluetooth.reply", { accept: false });
            }
        }
    }
    Timer {
        interval: 5000
        running: ShellState.detail === "wifi" && !root.busy && !root.selectedNetwork && !root.dnsPath
        repeat: true
        onTriggered: root.refresh()
    }
    // Sink names read as their kind of device: HDMI and DisplayPort, headphones, otherwise speakers.
    function outputGlyph(name) {
        return /hdmi|displayport/i.test(name) ? "hdmi" : /head(phone|set)|earbud|earphone|airpods|buds/i.test(name) ? "headphones" : "speaker";
    }
    // A built-in sound card (a PCI node) is named by what it drives: Speakers, HDMI (HDMI 2 … for the extra ports)
    // or Microphone; Bluetooth and USB devices keep their own names. The full name stays in the key's hint.
    function outputName(node) {
        const name = node.description || node.nickname || node.name || "";
        const id = node.name || "";
        if (/^alsa_(output|input)\.pci-/.test(id)) {
            if (id.startsWith("alsa_input."))
                return "Microphone";
            if (/hdmi|displayport/i.test(id + " " + name)) {
                const extra = /-extra(\d+)/.exec(id);
                return extra ? "HDMI " + (Number(extra[1]) + 1) : "HDMI";
            }
            return "Speakers";
        }
        return name.replace(/\s+(analog|digital) (stereo|surround|mono).*$/i, "").replace(/^built-in audio$/i, "Speakers") || name;
    }
    function streamName(node) {
        return node.properties && node.properties["application.name"] || node.description || node.name;
    }
    // Wi-Fi strength as lit arcs: 1 (the dot only) to 4.
    function signalBars(signal) {
        return signal >= 67 ? 4 : signal >= 45 ? 3 : signal >= 25 ? 2 : 1;
    }
    // The whole output's loudness from the shared cava levels while the mixer shows (0 … 1). Apps have no level of
    // their own, so their meters show the output level scaled by their volume; the microphone has none.
    C.Spectrum {
        id: outputLevel
        visible: false
        bars: 1
        active: ShellState.detail === "audio" && Services.audioAvailable && ShellState.setting("visualizer") && !Theme.reduced && !Theme.lowPower
        readonly property real level: Services.muted ? 0 : Math.min(1, (outputLevel.levels[0] || 0) / 1000)
    }

    // One output device: icon, name, and the live bars when it is the one playing.
    component OutputKey: C.Button {
        id: outputKey
        required property var modelData
        readonly property string name: root.outputName(modelData)
        selected: modelData === Services.output
        implicitHeight: 36
        leftPadding: 10
        rightPadding: 10
        cornerRadius: Theme.radiusCard
        hint: modelData.description || name
        // TUI: the chosen output is a highlighted line with its name in accent text.
        foreground: Theme.tui ? outputLine.ink : selected ? Theme.text : Theme.textSecondary
        glyphColor: selected ? Theme.accentText : foreground
        Layout.fillWidth: true
        Layout.preferredWidth: 1
        Accessible.name: name
        Accessible.role: Accessible.RadioButton
        Accessible.checkable: true
        Accessible.checked: selected
        onClicked: Services.setOutput(modelData)
        background: Rectangle {
            radius: outputKey.cornerRadius
            color: Theme.tui ? "transparent" : outputKey.selected ? Theme.raised : outputKey.hovered || outputKey.down || outputKey.visualFocus ? Theme.mix(Theme.well, Theme.text, 0.05) : Theme.well
            Behavior on color {
                ColorAnimation {
                    duration: Theme.fast
                }
            }
            C.Raise {
                shown: outputKey.selected
            }
            C.Highlight {
                id: outputLine
                chosen: outputKey.selected
                hovered: outputKey.hovered || outputKey.visualFocus
                down: outputKey.down
                text: Theme.textSecondary
            }
        }
        contentItem: RowLayout {
            spacing: Theme.gapS
            C.Icon {
                name: root.outputGlyph(outputKey.modelData.description || outputKey.name)
                size: Theme.tui ? Theme.icon : 17
                color: outputKey.glyphColor
            }
            C.Label {
                text: outputKey.name
                color: outputKey.foreground
                font.pixelSize: Theme.label
                font.weight: Theme.tui && !outputKey.selected ? Font.Normal : Font.DemiBold
                Layout.fillWidth: true
                Layout.minimumWidth: 0
            }
            ControlLevelBars {
                visible: outputKey.selected
                live: NowPlaying.playing && !Services.muted
            }
        }
    }
    // An app's level on the main page: name, a slim track, the value.
    component AppLevel: RowLayout {
        id: appLevel
        required property var modelData
        Layout.fillWidth: true
        Layout.preferredHeight: Theme.tui ? Theme.controlSmall : 26
        spacing: Theme.tui ? Theme.cell : 10
        C.Label {
            text: root.streamName(appLevel.modelData)
            color: Theme.textSecondary
            font.pixelSize: Theme.label
            // TUI: as wide as the level rows' glyph and name, so the bars line up with theirs.
            Layout.preferredWidth: Theme.tui ? Theme.cells(10) : 74
        }
        Slider {
            id: appSlider
            Layout.fillWidth: true
            implicitHeight: 26
            padding: 0
            from: 0
            to: 1
            stepSize: 0.01
            value: root.level(appLevel.modelData)
            wheelEnabled: true
            enabled: !!appLevel.modelData.audio
            Accessible.name: root.streamName(appLevel.modelData) + " volume"
            onMoved: root.setLevel(appLevel.modelData, value, v => Services.setStreamVolume(appLevel.modelData, v))
            // TUI: the same thin cell bar as the level rows, in a quieter colour, without a knob.
            background: Rectangle {
                y: (appSlider.height - height) / 2
                width: appSlider.width
                height: Theme.tui ? appSlider.height : 4
                radius: 2
                color: Theme.tui ? "transparent" : Theme.key
                C.CellBar {
                    visible: Theme.tui
                    anchors.fill: parent
                    value: appSlider.visualPosition
                    color: Theme.textSecondary
                }
                Rectangle {
                    visible: !Theme.tui
                    width: appSlider.visualPosition * parent.width
                    height: parent.height
                    radius: 2
                    color: Theme.textDim
                }
            }
            handle: Rectangle {
                x: appSlider.visualPosition * (appSlider.availableWidth - width)
                y: (appSlider.height - height) / 2
                width: appSlider.pressed ? 14 : 12
                height: width
                radius: width / 2
                color: Theme.tui ? "transparent" : Theme.textSecondary
                C.FocusRing {
                    visible: appSlider.visualFocus
                    inset: 4
                }
            }
        }
        C.Label {
            text: appLevel.modelData.audio && appLevel.modelData.audio.muted ? (Theme.tui ? "off" : "Off") : String(Math.round(appSlider.value * 100)) + (Theme.tui ? "%" : "")
            color: Theme.textDim
            font.family: Theme.mono
            font.pixelSize: Theme.small
            font.features: {"tnum": 1}
            horizontalAlignment: Text.AlignRight
            Layout.preferredWidth: Theme.tui ? Theme.cells(4) : 34
        }
    }
    ColumnLayout {
        anchors.fill: parent
        spacing: 10
        C.Label {
            id: errorLabel
            visible: root.error !== ""
            text: root.error
            color: Theme.dangerText
            font.pixelSize: Theme.small
            wrapMode: Text.WordWrap
            Layout.fillWidth: true
        }
        // The page scrolls under the power row; a fade at its foot says more lies below.
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: 0
            ScrollView {
                id: controlScroll
                ScrollBar.vertical: C.ScrollBar {
                    parent: controlScroll
                    x: controlScroll.width - width
                    y: controlScroll.topPadding
                    height: controlScroll.availableHeight
                }
                opacity: pageWipe.shown
                // Keep the effect out of ScrollView.contentChildren so it measures the page alone.
                readonly property C.Wipe pageWipe: C.Wipe {
                    parent: controlScroll
                    progress: root.pageProgress
                    keepShape: false
                }
                transform: Translate {
                    x: Theme.reduced || Theme.tui ? 0 : (1 - root.pageProgress) * 6
                }
                anchors.fill: parent
                contentWidth: availableWidth
                clip: true
                ColumnLayout {
                    id: controlContent
                    width: controlScroll.availableWidth
                    spacing: Theme.tui ? Theme.lines(0.5) : Theme.gapS
                    C.FocusScroller {
                        flickable: controlScroll.contentItem
                        content: controlContent
                        Layout.preferredHeight: 0
                        Layout.preferredWidth: 0
                    }
                    // TUI: the numbered blocks (ControlBoard) instead.
                    ColumnLayout {
                        visible: ShellState.detail === "" && !Theme.tui
                        Layout.fillWidth: true
                        spacing: Theme.tui ? Theme.lines(0.5) : Theme.gapS
                        // A newer Shale, or what the last update brought: the page behind the arrow lists the changes.
                        C.ListRow {
                            visible: Updates.available || !!Updates.recent
                            Layout.fillWidth: true
                            text: Updates.available ? "Update available" : "Updated to " + Updates.installed
                            subtitle: Updates.available ? Updates.installed + " → " + Updates.latest + " · " + Updates.changes(Updates.count) : "See what changed"
                            glyph: "update"
                            positive: true
                            checkmark: false
                            hint: "What changed"
                            onClicked: ShellState.detail = "update"
                            // What an update brought can be put away here, as Got it does on its page.
                            trailing: [
                                C.Button {
                                    visible: !Updates.available && !!Updates.recent
                                    glyph: "close"
                                    flat: true
                                    hint: "Got it"
                                    implicitWidth: Theme.controlSmall
                                    implicitHeight: Theme.controlSmall
                                    onClicked: Updates.seen()
                                },
                                C.Icon { name: "chevron"; color: Theme.textDim; Layout.rightMargin: 4 }
                            ]
                        }
                        // Every tile here is an on/off switch; Wi-Fi and Bluetooth open their page from the arrow.
                        GridLayout {
                            Layout.fillWidth: true
                            columns: 2
                            rowSpacing: Theme.tui ? 0 : Theme.gapS
                            columnSpacing: Theme.tui ? Theme.cell : Theme.gapS
                            Repeater {
                                model: root.shownTiles
                                C.QuickTile {
                                    id: quickTile
                                    required property string modelData
                                    required property int index
                                    readonly property var info: root.tile(modelData)
                                    // Opening Control, the tiles seat in their rails one after another.
                                    opacity: seat.shown
                                    transform: [
                                        Translate {
                                            y: quickTile.sunk
                                        },
                                        C.Cascade {
                                            id: seat
                                            panel: "control"
                                            order: quickTile.index
                                            dy: -14
                                        }
                                    ]
                                    Layout.fillWidth: true
                                    Layout.fillHeight: true
                                    Layout.preferredWidth: 1
                                    // An odd tile at the end takes the whole row rather than leave half of it empty.
                                    Layout.columnSpan: quickTile.index === root.shownTiles.length - 1 && quickTile.index % 2 === 0 ? 2 : 1
                                    Layout.preferredHeight: Theme.tui ? Theme.lines(2.5) : Math.max(60, Theme.body * 4.2)
                                    text: info.text
                                    glyph: info.glyph
                                    selected: info.selected
                                    subtitle: info.subtitle
                                    hint: info.hint
                                    detailHint: info.detailHint
                                    enabled: info.enabled
                                    Accessible.role: info.switch ? Accessible.CheckBox : Accessible.Button
                                    Accessible.checkable: !!info.switch
                                    Accessible.checked: !!info.switch && selected
                                    onClicked: root.activateTile(modelData)
                                    onDetailRequested: quickTile.info.detail === "airdrop" ? ShellState.open("airdrop") : ShellState.detail = quickTile.info.detail
                                }
                            }
                        }
                        // Volume (with its glow), microphone and brightness; each icon mutes, the arrow opens the mixer.
                        C.Card {
                            visible: root.arrangement.sections.levels
                            Layout.fillWidth: true
                            implicitHeight: levelRows.implicitHeight + (Theme.tui ? 0 : 20)
                            ColumnLayout {
                                id: levelRows
                                anchors.fill: parent
                                anchors.leftMargin: Theme.tui ? 0 : 12
                                anchors.rightMargin: Theme.tui ? 0 : 12
                                anchors.topMargin: Theme.tui ? 0 : 10
                                anchors.bottomMargin: Theme.tui ? 0 : 10
                                spacing: Theme.tui ? 0 : 6
                                C.SliderRow {
                                    Layout.fillWidth: true
                                    title: "Volume"
                                    showTitle: false
                                    glow: true
                                    muteable: true
                                    muted: Services.muted
                                    onIconClicked: Services.toggleMute()
                                    value: Services.volume
                                    maximum: ShellState.setting("amplification") ? 1.5 : 1
                                    enabled: Services.audioAvailable
                                    detailHint: "Mixer"
                                    onDetailRequested: ShellState.detail = "audio"
                                    onMoved: value => Services.setVolume(value)
                                }
                                C.SliderRow {
                                    Layout.fillWidth: true
                                    visible: Services.audioAvailable && !!Services.input
                                    title: "Microphone"
                                    showTitle: false
                                    glyph: "mic"
                                    mutedGlyph: "mic-off"
                                    alignDetail: true
                                    muteable: true
                                    muted: Services.micMuted
                                    onIconClicked: Services.toggleMicMute()
                                    value: Services.micVolume
                                    onMoved: value => Services.setMicVolume(value)
                                }
                                C.SliderRow {
                                    Layout.fillWidth: true
                                    title: "Brightness"
                                    showTitle: false
                                    glyph: "sun"
                                    alignDetail: true
                                    // Desktops have no backlight; setting it needs brightnessctl.
                                    visible: ShellState.brightness >= 0 && Backend.has("brightnessctl", true)
                                    value: Math.max(0, ShellState.brightness)
                                    onMoved: value => root.setBrightness(value)
                                }
                            }
                        }
                        // The real sinks; the chosen one shows live bars. Apps playing now follow it and have their own levels.
                        C.Card {
                            visible: root.arrangement.sections.levels && Services.audioAvailable && Services.audioOutputs.length > 0
                            Layout.fillWidth: true
                            implicitHeight: outputModule.implicitHeight + (Theme.tui ? 0 : 20)
                            ColumnLayout {
                                id: outputModule
                                anchors.fill: parent
                                anchors.leftMargin: Theme.tui ? 0 : 12
                                anchors.rightMargin: Theme.tui ? 0 : 12
                                anchors.topMargin: Theme.tui ? 0 : 10
                                anchors.bottomMargin: Theme.tui ? 0 : 10
                                spacing: Theme.tui ? 0 : 10
                                ControlModuleHeader {
                                    title: "Output"
                                    // With one device there is nothing to choose: its name sits in the note instead.
                                    note: Services.audioOutputs.length === 1 ? root.outputName(Services.audioOutputs[0]) + " · playing apps follow" : "playing apps follow"
                                    Layout.minimumHeight: 0
                                }
                                GridLayout {
                                    visible: Services.audioOutputs.length > 1
                                    Layout.fillWidth: true
                                    columns: Math.max(1, Math.min(3, Services.audioOutputs.length))
                                    rowSpacing: Theme.tui ? 0 : 6
                                    columnSpacing: Theme.tui ? Theme.cell : 6
                                    Accessible.role: Accessible.Grouping
                                    Accessible.name: "Sound output"
                                    Repeater {
                                        model: Services.audioOutputs
                                        OutputKey {}
                                    }
                                }
                                Repeater {
                                    model: Services.audioStreams
                                    AppLevel {}
                                }
                            }
                        }
                        ControlScene {
                            visible: root.arrangement.sections.scenes
                            Layout.fillWidth: true
                        }
                        // A focus session: popups held, a ring in the bar, then one digest of what came in.
                        C.Card {
                            visible: root.arrangement.sections.focus
                            Layout.fillWidth: true
                            implicitHeight: focusModule.implicitHeight + (Theme.tui ? 0 : 20)
                            // Title and state on the left, the lengths on the right, in one line.
                            RowLayout {
                                id: focusModule
                                anchors.fill: parent
                                anchors.leftMargin: Theme.tui ? 0 : 12
                                anchors.rightMargin: Theme.tui ? 0 : 12
                                anchors.topMargin: Theme.tui ? 0 : 10
                                anchors.bottomMargin: Theme.tui ? 0 : 10
                                spacing: Theme.gapS
                                // The name and state open the Focus page: its ring, Pause, and what came in.
                                C.Button {
                                    id: focusOpen
                                    flat: true
                                    hint: "Focus page"
                                    Accessible.name: "Focus, " + focusState.text
                                    Layout.fillWidth: true
                                    Layout.leftMargin: Theme.tui ? 0 : -6
                                    implicitHeight: 40
                                    leftPadding: Theme.tui ? 0 : 6
                                    rightPadding: Theme.tui ? 0 : 6
                                    onClicked: ShellState.detail = "focus"
                                    contentItem: RowLayout {
                                        spacing: 6
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 0
                                            C.Label {
                                                text: "Focus"
                                                // TUI: a dim title like the other groups', underlined under the pointer.
                                                color: Theme.tui ? (focusOpen.engaged ? Theme.text : Theme.textDim) : Theme.text
                                                font.pixelSize: Theme.tui ? Theme.label : Theme.body
                                                font.weight: Font.DemiBold
                                                font.underline: Theme.tui && focusOpen.engaged
                                                Layout.fillWidth: true
                                            }
                                            C.Label {
                                                id: focusState
                                                text: Focus.paused ? "paused · " + Focus.minutesText(Focus.remainingSeconds) + " left" : Focus.active ? Focus.minutesText(Focus.remainingSeconds) + " left · held" : "not running"
                                                color: Theme.textDim
                                                font.pixelSize: Theme.small
                                                Layout.fillWidth: true
                                            }
                                        }
                                        C.Icon {
                                            name: "chevron"
                                            size: 14
                                            color: focusOpen.hovered || focusOpen.visualFocus ? Theme.textSecondary : Theme.textDim
                                        }
                                    }
                                }
                                ControlSmallKey {
                                    visible: Focus.active
                                    text: "+5"
                                    hint: "Five more minutes"
                                    onClicked: Focus.extend(5)
                                }
                                C.Segmented {
                                    fill: false
                                    trackColor: Theme.well
                                    segmentHeight: 32
                                    model: [{key: 0, text: "Off", hint: "Focus off"}, {key: 25, text: "25", hint: "Focus for 25 minutes"},
                                            {key: 50, text: "50", hint: "Focus for 50 minutes"}, {key: 90, text: "90", hint: "Focus for 90 minutes"}]
                                    current: Focus.active ? Focus.lastMinutes : 0
                                    onActivated: key => key === 0 ? Focus.end(true) : Focus.start(key)
                                }
                            }
                        }
                        C.ListRow {
                            visible: root.arrangement.sections.media
                            Layout.fillWidth: true
                            text: Services.player ? (Services.player.trackTitle || "Now playing") : "Nothing playing"
                            subtitle: Services.player ? (Services.player.trackArtist || Services.player.identity) : "Player"
                            glyph: "music"
                            hint: "Player"
                            onClicked: ShellState.detail = "media"
                            trailing: C.Button {
                                implicitWidth: Theme.tui ? Theme.cells(3) : 36
                                implicitHeight: 36
                                glyph: Services.player && Services.player.isPlaying ? "pause" : "play"
                                hint: Services.player && Services.player.isPlaying ? "Pause" : "Play"
                                accent: true
                                enabled: !!Services.player && Services.player.canTogglePlaying
                                onClicked: Services.player.togglePlaying()
                            }
                        }
                    }
                    Loader {
                        id: boardLoader
                        active: Theme.tui
                        visible: active && ShellState.detail === ""
                        Layout.fillWidth: true
                        sourceComponent: ControlBoard { control: root }
                    }
                    // The mixer: channel strips for the output, each app and the microphone (scrolling sideways when
                    // there are many), then the equalizer.
                    ControlSound {
                        id: soundView
                        control: root
                    }
                    // Network · Wi-Fi: the switch, the current network as an "on" card, then the others by strength.
                    ControlWifi {
                        id: wifiView
                        control: root
                    }
                    // Network · Bluetooth: the switch and Scan, a pairing prompt, then paired devices and nearby ones.
                    ControlBluetooth {
                        id: bluetoothView
                        control: root
                    }
                    ControlPower {
                        id: powerView
                        control: root
                    }
                    UpdatePage {
                        visible: ShellState.detail === "update"
                        Layout.fillWidth: true
                    }
                    Media {
                        visible: ShellState.detail === "media"
                        Layout.fillWidth: true
                        active: visible
                    }
                    FocusView {
                        id: focusView
                        visible: ShellState.detail === "focus"
                        Layout.fillWidth: true
                    }
                    ColumnLayout {
                        visible: ShellState.detail === "tray"
                        Layout.fillWidth: true
                        spacing: Theme.gapS
                        C.EmptyState {
                            visible: Services.trayItems.length === 0
                            Layout.fillWidth: true
                            Layout.topMargin: Theme.gapXl
                            glyph: "grid"
                            title: "No background apps"
                            description: "App indicators appear here"
                        }
                        Repeater {
                            model: Services.trayItems
                            C.ListRow {
                                id: trayRow
                                required property var modelData
                                Layout.fillWidth: true
                                image: modelData.icon
                                text: modelData.tooltipTitle || modelData.title || modelData.id
                                hint: "Open " + text
                                onClicked: modelData.onlyMenu ? trayMenuButton.openMenu() : modelData.activate()
                                trailing: C.Button {
                                    id: trayMenuButton
                                    glyph: "more"
                                    flat: true
                                    hint: "Menu for " + (trayRow.modelData.title || trayRow.modelData.id)
                                    implicitWidth: 32
                                    implicitHeight: 32
                                    selected: trayMenu.shown && trayMenu.item === trayRow.modelData
                                    function openMenu() {
                                        trayMenu.toggle(trayRow.modelData, trayMenuButton.QsWindow.window, trayMenuButton);
                                    }
                                    onClicked: openMenu()
                                }
                            }
                        }
                    }
                    Item {
                        Layout.preferredHeight: 4
                    }
                }
            }
            C.EdgeFade {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                flickable: controlScroll.contentItem
            }
        }
        // The power row, in the order Settings → Control center gives its buttons: Capture, Lock, and the session
        // keys (Sleep, Restart, which asks for a second press, and Hold to power off, which takes the rest of the
        // row). Settings sits in the header.
        RowLayout {
            id: actionFooter
            visible: ShellState.detail === "" && !Theme.tui
            Layout.fillWidth: true
            spacing: Theme.tui ? Theme.cell : Theme.gapS
            Repeater {
                model: root.footerKeys
                Loader {
                    required property string modelData
                    Layout.fillWidth: modelData === "poweroff"
                    Layout.minimumWidth: 0
                    Layout.preferredHeight: Theme.tui ? Theme.controlHeight : 44
                    sourceComponent: ({
                            capture: captureKey,
                            lock: lockKey,
                            sleep: sleepKey,
                            restart: restartKey,
                            poweroff: powerOffKey
                        })[modelData]
                }
            }
        }
        // TUI: the same keys as keycaps under a dashed rule, each with its letter (C capture, L lock, S sleep,
        // R restart, which asks for a second press), then Hold to power off at the right end.
        ColumnLayout {
            id: keyFooter
            visible: ShellState.detail === "" && Theme.tui
            Layout.fillWidth: true
            Layout.leftMargin: 2
            Layout.rightMargin: 2
            spacing: Theme.lines(0.45)
            C.DashRule {
                Layout.fillWidth: true
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: Math.round(Theme.cell / 2)
                Repeater {
                    model: keyFooter.visible ? root.footerKeys.filter(key => key !== "poweroff") : []
                    FooterKey {}
                }
                Item {
                    Layout.fillWidth: true
                }
                Loader {
                    active: keyFooter.visible && root.footerKeys.indexOf("poweroff") >= 0
                    visible: active
                    sourceComponent: powerOffKey
                }
            }
        }
    }
    Component {
        id: captureKey
        ControlPowerKey {
            glyph: "camera"
            hint: "Capture"
            implicitWidth: Theme.tui ? Theme.cells(3) : 44
            onClicked: ShellState.open("capture")
        }
    }
    Component {
        id: lockKey
        ControlPowerKey {
            glyph: "lock"
            hint: "Lock"
            implicitWidth: Theme.tui ? Theme.cells(3) : 44
            enabled: !root.leaving
            onClicked: ShellState.action("lock")
        }
    }
    Component {
        id: sleepKey
        ControlPowerKey {
            glyph: "moon"
            hint: "Sleep · locks first"
            implicitWidth: Theme.tui ? Theme.cells(3) : 44
            enabled: !root.leaving
            onClicked: ShellState.action("suspend")
        }
    }
    Component {
        id: restartKey
        // Armed, it spells out the question until the second press or the timeout.
        ControlPowerKey {
            text: root.restartArmed ? "Restart?" : ""
            glyph: "refresh"
            implicitWidth: root.restartArmed ? implicitContentWidth + leftPadding + rightPadding : Theme.tui ? Theme.cells(3) : 44
            hint: root.restartArmed ? "Press again to restart" : "Restart"
            selected: root.restartArmed
            enabled: !root.leaving
            onClicked: {
                if (root.restartArmed) {
                    root.endSession("reboot");
                } else {
                    root.restartArmed = true;
                    restartDisarm.restart();
                }
            }
        }
    }
    Component {
        id: powerOffKey
        C.HoldButton {
            id: powerOff
            text: "Hold to power off"
            destructive: true
            implicitHeight: Theme.tui ? 24 : 44
            implicitWidth: holdRow.implicitWidth + leftPadding + rightPadding
            leftPadding: Theme.tui ? Theme.cell : 12
            rightPadding: Theme.tui ? Theme.cell : 12
            topPadding: 0
            bottomPadding: 0
            armed: !root.leaving && ShellState.panel === "control" && !ShellState.locked && root.Window.active
            onConfirmed: root.endSession("shutdown")
            contentItem: Item {
                implicitWidth: holdRow.implicitWidth
                implicitHeight: holdRow.implicitHeight
                Row {
                    id: holdRow
                    anchors.centerIn: parent
                    spacing: Theme.tui ? Math.round(Theme.cell / 2) : Theme.gapS
                    C.Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "power"
                        size: Theme.tui ? Theme.small : 17
                        color: Theme.tui ? Theme.danger : Theme.dangerText
                    }
                    // TUI: lower case and in the plain danger red, like the rest of the footer's words.
                    C.Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: powerOff.progress > 0 ? (Theme.tui ? "keep holding" : "Keep holding") : Theme.tui ? "hold to power off" : "Hold to power off"
                        color: Theme.tui ? Theme.danger : Theme.dangerText
                        font.pixelSize: Theme.tui ? Theme.small : Theme.label
                        font.weight: Theme.tui ? Font.Normal : Font.DemiBold
                    }
                }
            }
        }
    }
    // A second press within a few seconds restarts; after that Restart asks again.
    Timer {
        id: restartDisarm
        interval: 4000
        onTriggered: root.restartArmed = false
    }
    Timer {
        id: scanWait
        interval: 1500
        onTriggered: root.refresh()
    }
    Timer {
        id: brightnessDebounce
        interval: 60
        onTriggered: ShellState.run("brightness.set", {
            value: ShellState.brightness
        }, r => ShellState.osd("Brightness", r.value, "sun"))
    }
}
