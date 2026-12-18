/*
    ChoutesOS Task Manager (pack 321, in the ChoutesOS 27 design). Left: Processes, Performance,
    Startup apps, Users, Details, Services. Processes: the apps and the background processes with CPU and
    memory, End task. Performance: CPU, Memory, Disk, Ethernet and GPU with their last 60 seconds. Every
    number comes from the system (backend.tmData, refreshed every 2 seconds); what the system does not tell
    (for example the GPU load of some drivers) is shown as not available.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 1100
    height: 720
    minimumWidth: 860
    minimumHeight: 540
    visible: true
    color: theme.c.bg
    title: qsTr("Task Manager")

    readonly property var tm: JSON.parse(backend.tmData || "{}")
    readonly property var procs: tm.procs || []
    readonly property var allProcs: tm.all || []
    property var selectedPids: []
    property string page: "processes"
    property string query: ""
    property int selected: -1
    property string sortKey: "cpu"
    property string message: ""
    property string perf: "cpu"
    property var startup: []
    property var services: []

    Timer {
        interval: 2000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: backend.tmRefresh()
    }
    Timer { id: messageTimer; interval: 5000; onTriggered: root.message = "" }

    function size(bytes) {
        if (bytes === undefined || bytes === null) return "—";
        var u = ["B", "KB", "MB", "GB", "TB"], i = 0, v = bytes;
        while (v >= 1024 && i < u.length - 1) { v /= 1024; i++; }
        return (i >= 2 ? v.toFixed(1) : Math.round(v)) + " " + u[i];
    }
    function rate(bytes) { return root.size(bytes) + "/s"; }
    function matches(p) {
        var q = root.query.trim().toLowerCase();
        return q === "" || p.name.toLowerCase().indexOf(q) >= 0 || String(p.pid) === q || p.comm.toLowerCase().indexOf(q) >= 0;
    }
    function sorted(list) {
        var key = root.sortKey;
        return list.slice().sort(function(a, b) {
            if (key === "name") return a.name.localeCompare(b.name);
            return (b[key] || 0) - (a[key] || 0);
        });
    }
    readonly property var apps: sorted(procs.filter(function(p) { return p.app && matches(p); }))
    readonly property var background: sorted(procs.filter(function(p) { return !p.app && matches(p); }))
    function endTask(force) {
        if (root.selected < 0) return;
        var m = root.selectedPids.length > 1 ? backend.tmEndMany(JSON.stringify(root.selectedPids), force)
                                             : backend.tmEnd(root.selected, force);
        root.message = m;
        if (m !== "") messageTimer.restart();
        root.selected = -1;
        root.selectedPids = [];
        backend.tmRefresh();
    }
    function openPage(p) {
        root.page = p;
        if (p === "startup") root.startup = JSON.parse(backend.tmStartup());
        if (p === "services") root.services = JSON.parse(backend.tmServices());
    }

    component Graph: Canvas {
        id: graph
        property var values: []
        property real maximum: 100
        property color tint: theme.c.accent
        onValuesChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.strokeStyle = Qt.rgba(1, 1, 1, 0.08);
            c.lineWidth = 1;
            for (var g = 1; g < 4; g++) { c.beginPath(); c.moveTo(0, height * g / 4); c.lineTo(width, height * g / 4); c.stroke(); }
            if (!values || values.length < 2) return;
            var max = graph.maximum > 0 ? graph.maximum : Math.max.apply(null, values.concat([1]));
            c.beginPath();
            for (var i = 0; i < values.length; i++) {
                var x = width - (values.length - 1 - i) * width / 59;
                var y = height - Math.min(1, values[i] / max) * height;
                if (i === 0) c.moveTo(x, y); else c.lineTo(x, y);
            }
            c.strokeStyle = graph.tint;
            c.lineWidth = 1.5;
            c.stroke();
            c.lineTo(width, height);
            c.lineTo(width - (values.length - 1) * width / 59, height);
            c.closePath();
            c.fillStyle = Qt.rgba(graph.tint.r, graph.tint.g, graph.tint.b, 0.15);
            c.fill();
        }
    }

    component Stat: Column {
        id: stat
        property string label
        property string value
        Text { text: stat.label; color: theme.c.textFaint; font.family: "Inter"; font.pixelSize: 11 }
        Text { text: stat.value; color: theme.c.text; font.family: "Inter"; font.pixelSize: 18 }
    }

    // The search field at the top.
    Rectangle {
        id: top
        width: parent.width
        height: 52
        color: theme.c.sidebar
        Row {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Kirigami.Icon { width: 22; height: 22; source: "choutesos-task-manager"; anchors.verticalCenter: parent.verticalCenter }
            Text { text: qsTr("Task Manager"); color: theme.c.text; font.family: "Poppins"; font.pixelSize: 15; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: theme.c.divider }
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(420, parent.width - 300)
            height: 30
            radius: 10
            color: theme.c.surface
            border.width: 1
            border.color: search.activeFocus ? theme.c.accent : theme.c.border
            ChoutesGlyph { x: 10; anchors.verticalCenter: parent.verticalCenter; name: "search"; size: 14; color: theme.c.textFaint }
            Controls.TextField {
                id: search
                anchors.fill: parent
                leftPadding: 32
                placeholderText: qsTr("Type a name or a process number to search")
                placeholderTextColor: theme.c.textFaint
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 13
                background: Item { }
                onTextChanged: root.query = text
            }
        }
    }

    // The pages on the left.
    Rectangle {
        id: nav
        anchors.top: top.bottom
        anchors.bottom: parent.bottom
        width: 200
        color: theme.c.sidebar
        Column {
            x: 8
            y: 8
            width: parent.width - 16
            spacing: 2
            Repeater {
                model: [{ "key": "processes", "label": qsTr("Processes"), "glyph": "apps" },
                        { "key": "performance", "label": qsTr("Performance"), "glyph": "bolt" },
                        { "key": "startup", "label": qsTr("Startup apps"), "glyph": "rocket" },
                        { "key": "users", "label": qsTr("Users"), "glyph": "users" },
                        { "key": "details", "label": qsTr("Details"), "glyph": "layers" },
                        { "key": "services", "label": qsTr("Services"), "glyph": "settings" }]
                delegate: Rectangle {
                    required property var modelData
                    width: parent.width
                    height: 36
                    radius: 10
                    color: root.page === modelData.key ? theme.c.surfaceHover : (navMouse.containsMouse ? theme.c.surfaceAlt : "transparent")
                    Rectangle { visible: root.page === modelData.key; width: 3; height: 16; radius: 2; anchors.verticalCenter: parent.verticalCenter; color: theme.c.accent }
                    ChoutesGlyph { x: 14; anchors.verticalCenter: parent.verticalCenter; name: modelData.glyph; size: 16; color: theme.c.text }
                    Text { x: 42; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: theme.c.text; font.family: "Inter"; font.pixelSize: 13 }
                    MouseArea { id: navMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.openPage(modelData.key) }
                }
            }
        }
    }

    Item {
        id: body
        anchors.left: nav.right
        anchors.right: parent.right
        anchors.top: top.bottom
        anchors.bottom: parent.bottom
        anchors.margins: 18

        // Title and actions of the page.
        Item {
            id: head
            width: parent.width
            height: 38
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: ({ "processes": qsTr("Processes"), "performance": qsTr("Performance"), "startup": qsTr("Startup apps"),
                         "users": qsTr("Users"), "details": qsTr("Details"), "services": qsTr("Services") })[root.page]
                color: theme.c.text
                font.family: "Poppins"
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                visible: root.page === "processes" || root.page === "details" || root.page === "performance"
                ChoutesButton { label: qsTr("Run new task"); onActivated: backend.tmRunTask() }
                ChoutesButton { label: qsTr("End task"); visible: root.page !== "performance"; enabled: root.selected > 0; onActivated: root.endTask(false) }
                ChoutesButton { label: qsTr("End now"); visible: root.page === "details"; enabled: root.selected > 0; onActivated: root.endTask(true) }
            }
        }
        Text {
            id: note
            anchors.top: head.bottom
            visible: root.message !== ""
            text: root.message
            color: theme.c.warningText
            font.family: "Inter"
            font.pixelSize: 12
        }

        // ---- Processes and Details: a table ----------------------------------------------------------
        Item {
            anchors.top: note.visible ? note.bottom : head.bottom
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            width: parent.width
            visible: root.page === "processes" || root.page === "details"

            Row {
                id: columns
                width: parent.width
                height: 40
                readonly property real nameW: width - 300
                Repeater {
                    model: root.page === "details"
                           ? [{ "k": "name", "t": qsTr("Name"), "w": columns.nameW - 160 }, { "k": "pid", "t": qsTr("PID"), "w": 70 },
                              { "k": "user", "t": qsTr("User"), "w": 90 }, { "k": "cpu", "t": qsTr("CPU"), "w": 90 },
                              { "k": "mem", "t": qsTr("Memory"), "w": 110 }, { "k": "threads", "t": qsTr("Threads"), "w": 100 }]
                           : [{ "k": "name", "t": qsTr("Name"), "w": columns.nameW }, { "k": "state", "t": qsTr("Status"), "w": 80 },
                              { "k": "cpu", "t": (root.tm.cpu !== undefined ? Math.round(root.tm.cpu) + "%\n" : "") + qsTr("CPU"), "w": 100 },
                              { "k": "mem", "t": (root.tm.memTotal ? Math.round(100 * root.tm.memUsed / root.tm.memTotal) + "%\n" : "") + qsTr("Memory"), "w": 120 }]
                    delegate: Item {
                        required property var modelData
                        width: modelData.w
                        height: columns.height
                        Text {
                            anchors.right: modelData.k === "name" || modelData.k === "user" || modelData.k === "state" ? undefined : parent.right
                            anchors.rightMargin: 10
                            x: modelData.k === "name" ? 8 : 0
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 4
                            text: modelData.t
                            horizontalAlignment: Text.AlignRight
                            color: root.sortKey === modelData.k ? theme.c.accentText : theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                        MouseArea { anchors.fill: parent; onClicked: if (["name", "cpu", "mem", "pid", "threads"].indexOf(modelData.k) >= 0) root.sortKey = modelData.k }
                    }
                }
            }
            Rectangle { anchors.top: columns.bottom; width: parent.width; height: 1; color: theme.c.divider }

            ListView {
                id: table
                anchors.top: columns.bottom
                anchors.topMargin: 2
                anchors.bottom: parent.bottom
                width: parent.width
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                model: {
                    if (root.page === "details")
                        return root.sorted(root.allProcs.filter(root.matches));
                    var rows = [{ "header": qsTr("Apps (%1)").arg(root.apps.length) }];
                    rows = rows.concat(root.apps);
                    rows.push({ "header": qsTr("Background processes (%1)").arg(root.background.length) });
                    return rows.concat(root.background);
                }
                delegate: Rectangle {
                    required property var modelData
                    width: table.width
                    height: modelData.header ? 34 : 30
                    color: !modelData.header && root.selected === modelData.pid ? theme.c.accentSoft
                         : (!modelData.header && rowMouse.containsMouse ? theme.c.surfaceAlt : "transparent")
                    Text {
                        visible: modelData.header !== undefined
                        x: 8
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 6
                        text: modelData.header || ""
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    Row {
                        visible: !modelData.header
                        anchors.verticalCenter: parent.verticalCenter
                        Item {
                            width: root.page === "details" ? columns.nameW - 160 : columns.nameW
                            height: 30
                            Kirigami.Icon {
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                width: 16
                                height: 16
                                source: modelData.icon || "application-x-executable"
                            }
                            Text {
                                x: 32
                                width: parent.width - 40
                                anchors.verticalCenter: parent.verticalCenter
                                text: (modelData.name || "") + (root.page !== "details" && (modelData.count || 1) > 1 ? "  (" + modelData.count + ")" : "")
                                elide: Text.ElideRight
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 13
                            }
                        }
                        Text {
                            visible: root.page === "details"
                            width: 70; horizontalAlignment: Text.AlignRight; rightPadding: 10
                            text: modelData.pid || ""; color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            visible: root.page === "details"
                            width: 90; elide: Text.ElideRight
                            text: modelData.user || ""; color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            visible: root.page !== "details"
                            width: 80
                            text: modelData.state === "T" ? qsTr("Stopped") : (modelData.state === "Z" ? qsTr("Ended") : "")
                            color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            width: root.page === "details" ? 90 : 100; horizontalAlignment: Text.AlignRight; rightPadding: 10
                            text: modelData.cpu !== undefined ? modelData.cpu.toFixed(1) + "%" : ""
                            color: theme.c.text; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            width: root.page === "details" ? 110 : 120; horizontalAlignment: Text.AlignRight; rightPadding: 10
                            text: modelData.mem !== undefined ? root.size(modelData.mem) : ""
                            color: theme.c.text; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            visible: root.page === "details"
                            width: 100; horizontalAlignment: Text.AlignRight; rightPadding: 10
                            text: modelData.threads || ""; color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 12
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        enabled: !modelData.header
                        onClicked: { root.selected = modelData.pid; root.selectedPids = root.page === "details" ? [modelData.pid] : (modelData.pids || [modelData.pid]); }
                    }
                }
            }
        }

        // ---- Performance ---------------------------------------------------------------------------
        Item {
            anchors.top: head.bottom
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            width: parent.width
            id: perfPage
            visible: root.page === "performance"
            readonly property var h: root.tm.history || {}
            readonly property var devices: [
                { "key": "cpu", "title": qsTr("CPU"), "line": (root.tm.cpu || 0).toFixed(0) + "%  " + (root.tm.speed || 0) + " GHz", "max": 100 },
                { "key": "mem", "title": qsTr("Memory"), "line": root.size(root.tm.memUsed) + " / " + root.size(root.tm.memTotal), "max": 100 },
                { "key": "disk", "title": qsTr("Disk"), "line": root.rate(root.tm.disk || 0), "max": 0 },
                { "key": "net", "title": qsTr("Ethernet"), "line": qsTr("R: %1  S: %2").arg(root.rate(root.tm.netRx || 0)).arg(root.rate(root.tm.netTx || 0)), "max": 0 },
                { "key": "gpu", "title": qsTr("GPU"), "line": root.tm.gpu === null || root.tm.gpu === undefined ? qsTr("Load not available from this driver") : root.tm.gpu + "%", "max": 100 }
            ]
            Column {
                id: deviceList
                width: 230
                spacing: 4
                Repeater {
                    model: perfPage.devices
                    delegate: Rectangle {
                        required property var modelData
                        width: deviceList.width
                        height: 58
                        radius: 10
                        color: root.perf === modelData.key ? theme.c.surfaceHover : (devMouse.containsMouse ? theme.c.surfaceAlt : "transparent")
                        Graph {
                            x: 8; y: 9; width: 60; height: 40
                            values: (perfPage.h || {})[modelData.key] || []
                            maximum: modelData.max
                        }
                        Column {
                            x: 78
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 84
                            Text { text: modelData.title; color: theme.c.text; font.family: "Inter"; font.pixelSize: 13; font.weight: Font.DemiBold }
                            Text { width: parent.width; text: modelData.line; elide: Text.ElideRight; color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 11 }
                        }
                        MouseArea { id: devMouse; anchors.fill: parent; hoverEnabled: true; onClicked: root.perf = modelData.key }
                    }
                }
            }
            Item {
                anchors.left: deviceList.right
                anchors.leftMargin: 18
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                id: perfDetail
                readonly property var dev: {
                    var d = perfPage.devices;
                    for (var i = 0; i < d.length; i++) if (d[i].key === root.perf) return d[i];
                    return d[0];
                }
                Text { id: perfTitle; text: perfDetail.dev.title; color: theme.c.text; font.family: "Inter"; font.pixelSize: 22; font.weight: Font.DemiBold }
                Text {
                    anchors.right: parent.right
                    anchors.baseline: perfTitle.baseline
                    text: root.perf === "cpu" ? (root.tm.cpuModel || "") : (root.perf === "gpu" ? (root.tm.gpuName || "") : "")
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 14
                }
                Rectangle {
                    id: bigGraph
                    anchors.top: perfTitle.bottom
                    anchors.topMargin: 12
                    width: parent.width
                    height: parent.height * 0.55
                    color: "transparent"
                    border.width: 1
                    border.color: theme.c.border
                    Graph {
                        anchors.fill: parent
                        anchors.margins: 1
                        values: (perfPage.h || {})[root.perf] || []
                        maximum: perfDetail.dev.max
                    }
                }
                Text {
                    anchors.top: bigGraph.bottom
                    anchors.topMargin: 4
                    text: qsTr("60 seconds")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 11
                }
                Grid {
                    anchors.top: bigGraph.bottom
                    anchors.topMargin: 26
                    columns: 3
                    columnSpacing: 36
                    rowSpacing: 12
                    Stat { label: qsTr("Utilization"); value: perfDetail.dev.line.split("  ")[0] }
                    Stat { label: qsTr("Processes"); value: String(root.tm.processes || 0) }
                    Stat { label: qsTr("Threads"); value: String(root.tm.threads || 0) }
                    Stat { label: qsTr("Logical processors"); value: String(root.tm.ncpu || 0) }
                    Stat { label: qsTr("Swap"); value: root.size(root.tm.swapUsed) + " / " + root.size(root.tm.swapTotal) }
                    Stat {
                        label: qsTr("Up time")
                        value: {
                            var s = root.tm.uptime || 0;
                            var d = Math.floor(s / 86400), hh = Math.floor(s % 86400 / 3600), mm = Math.floor(s % 3600 / 60), ss = s % 60;
                            return d + ":" + (hh < 10 ? "0" : "") + hh + ":" + (mm < 10 ? "0" : "") + mm + ":" + (ss < 10 ? "0" : "") + ss;
                        }
                    }
                }
            }
        }

        // ---- Startup apps, Users, Services: simple lists -----------------------------------------------
        ListView {
            anchors.top: head.bottom
            anchors.topMargin: 10
            anchors.bottom: parent.bottom
            width: parent.width
            clip: true
            visible: root.page === "startup" || root.page === "users" || root.page === "services"
            Controls.ScrollBar.vertical: Controls.ScrollBar { }
            model: {
                if (root.page === "startup") return root.startup;
                if (root.page === "services") return root.services;
                if (root.page === "users") {
                    var by = {};
                    for (var i = 0; i < root.allProcs.length; i++) {
                        var p = root.allProcs[i];
                        if (!by[p.user]) by[p.user] = { "user": p.user, "cpu": 0, "mem": 0, "n": 0 };
                        by[p.user].cpu += p.cpu; by[p.user].mem += p.mem; by[p.user].n += 1;
                    }
                    return Object.keys(by).map(function(k) { return by[k]; }).sort(function(a, b) { return b.mem - a.mem; });
                }
                return [];
            }
            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 40
                color: lm.containsMouse ? theme.c.surfaceAlt : "transparent"
                Kirigami.Icon {
                    x: 8; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18
                    source: root.page === "startup" ? (modelData.icon || "application-x-executable")
                          : (root.page === "users" ? "user-identity" : "preferences-system-services")
                }
                Text {
                    x: 36
                    width: parent.width * 0.45
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.page === "users" ? modelData.user + "  (" + modelData.n + ")" : modelData.name
                    elide: Text.ElideRight
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 13
                }
                Text {
                    x: parent.width * 0.5
                    width: parent.width * 0.3
                    anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: root.page === "startup" ? (modelData.enabled ? qsTr("Enabled") : qsTr("Disabled"))
                        : root.page === "users" ? modelData.cpu.toFixed(1) + "% CPU · " + root.size(modelData.mem)
                        : modelData.active + " (" + modelData.sub + ")  " + (modelData.text || "")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 12
                }
                ChoutesButton {
                    visible: root.page === "startup"
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    label: modelData.enabled ? qsTr("Disable") : qsTr("Enable")
                    onActivated: {
                        if (backend.tmSetStartup(modelData.file, !modelData.enabled))
                            root.startup = JSON.parse(backend.tmStartup());
                    }
                }
                MouseArea { id: lm; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton }
            }
        }
    }
}
