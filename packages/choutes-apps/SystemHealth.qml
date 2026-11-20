/*
    System Health: how the computer is doing now, in plain words. Processor, memory, temperature,
    and disks; the programs that use the most memory (end one with a click); how long the start
    takes and what slows it; programs that start with the desktop; and safe settings for slow
    computers (fewer animations, no search indexing). Read every few seconds while open.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 1040
    height: 760
    minimumWidth: 820
    minimumHeight: 580
    visible: true
    color: theme.c.bg
    title: qsTr("System Health")

    ChoutesBackdrop { }

    readonly property var info: JSON.parse(backend.healthInfo || "{}")
    readonly property bool loaded: info.memory !== undefined
    readonly property var mem: info.memory || ({ total: 0, used: 0, swapTotal: 0, swapUsed: 0 })

    Component.onCompleted: backend.refreshHealth()
    Timer {
        interval: 3000
        repeat: true
        running: root.visible
        onTriggered: backend.refreshHealth()
    }

    function gb(n) {
        if (n >= 1073741824) return (n / 1073741824).toFixed(1) + " GB";
        if (n >= 1048576) return Math.round(n / 1048576) + " MB";
        return Math.round(n / 1024) + " KB";
    }
    function uptimeText(s) {
        var h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60);
        return h > 0 ? qsTr("%1 h %2 min").arg(h).arg(m) : qsTr("%1 min").arg(m);
    }

    component Gauge: Rectangle {
        id: gauge
        property string label
        property string value
        property string note
        property real level: 0          // 0 to 1
        property string glyph
        width: parent ? Math.floor((parent.width - 48) / 4) : 200
        height: 150
        radius: 18
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        readonly property color tint: gauge.level > 0.9 ? theme.c.danger : gauge.level > 0.75 ? theme.c.warning : theme.c.accent
        ChoutesIconTile {
            x: 16
            y: 16
            size: 38
            glyph: gauge.glyph
            tone: gauge.level > 0.9 ? "danger" : gauge.level > 0.75 ? "warning" : "accent"
        }
        Text {
            x: 64
            y: 26
            text: gauge.label
            color: theme.c.textMuted
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
        Text {
            x: 16
            y: 66
            text: gauge.value
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 24
            font.weight: Font.Bold
        }
        Text {
            x: 16
            y: 98
            width: parent.width - 32
            text: gauge.note
            color: theme.c.textFaint
            font.family: "Inter"
            font.pixelSize: 11
            elide: Text.ElideRight
        }
        Rectangle {
            x: 16
            y: parent.height - 22
            width: parent.width - 32
            height: 6
            radius: 3
            color: theme.c.track
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, gauge.level))
                height: parent.height
                radius: 3
                color: gauge.tint
                Behavior on width { NumberAnimation { duration: 400 } }
            }
        }
    }
    component Section: Rectangle {
        width: parent ? parent.width : 0
        radius: 18
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
    }
    component SectionHead: Column {
        id: head
        property string title
        property string text
        width: parent ? parent.width : 0
        spacing: 3
        Text {
            text: head.title
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 17
            font.weight: Font.Bold
        }
        Text {
            width: parent.width
            visible: head.text !== ""
            text: head.text
            color: theme.c.textMuted
            font.family: "Inter"
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    Flickable {
        id: flick
        objectName: "page"
        anchors.fill: parent
        contentHeight: content.height + 56
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 36
            y: 32
            width: flick.width - 72
            spacing: 18

            Row {
                spacing: 16
                ChoutesIconTile {
                    size: 56
                    glyph: "heart"
                    tone: "accent"
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Text {
                        text: qsTr("System Health")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 26
                        font.weight: Font.Bold
                    }
                    Text {
                        text: root.loaded ? qsTr("On for %1. Updated every few seconds.").arg(root.uptimeText(root.info.uptime || 0))
                                          : qsTr("Reading…")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                }
            }

            // Advice.
            Repeater {
                model: root.info.tips || []
                Rectangle {
                    id: tip
                    required property var modelData
                    width: content.width
                    height: tipText.implicitHeight + 26
                    radius: 14
                    color: tip.modelData.tone === "success" ? theme.c.successSoft : tip.modelData.tone === "danger" ? theme.c.dangerSoft : theme.c.warningSoft
                    border.width: 1
                    border.color: tip.modelData.tone === "success" ? theme.c.successBorder : tip.modelData.tone === "danger" ? theme.c.dangerBorder : theme.c.warningBorder
                    ChoutesGlyph {
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        name: tip.modelData.tone === "success" ? "check" : "alert"
                        size: 18
                        color: tip.modelData.tone === "success" ? theme.c.successText : tip.modelData.tone === "danger" ? theme.c.dangerText : theme.c.warningText
                    }
                    Text {
                        id: tipText
                        x: 46
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62
                        text: tip.modelData.text
                        color: tip.modelData.tone === "success" ? theme.c.successText : tip.modelData.tone === "danger" ? theme.c.dangerText : theme.c.warningText
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Flow {
                width: parent.width
                spacing: 16
                Gauge {
                    label: qsTr("Processor")
                    glyph: "cpu"
                    value: (root.info.cpu || 0) + " %"
                    note: qsTr("%n core(s)", "", root.info.cores || 1)
                    level: (root.info.cpu || 0) / 100
                }
                Gauge {
                    label: qsTr("Memory")
                    glyph: "layers"
                    value: root.mem.total > 0 ? Math.round(100 * root.mem.used / root.mem.total) + " %" : "–"
                    note: root.gb(root.mem.used) + " / " + root.gb(root.mem.total)
                    level: root.mem.total > 0 ? root.mem.used / root.mem.total : 0
                }
                Gauge {
                    label: qsTr("Temperature")
                    glyph: "bolt"
                    value: (root.info.cpuTemp || 0) > 0 ? root.info.cpuTemp + " °C" : "–"
                    note: (root.info.gpuTemp || 0) > 0 ? qsTr("Graphics %1 °C").arg(root.info.gpuTemp) : qsTr("Processor")
                    level: (root.info.cpuTemp || 0) / 100
                }
                Repeater {
                    model: root.info.disks || []
                    Gauge {
                        required property var modelData
                        label: modelData.mount === "System" ? qsTr("System disk") : qsTr("Home disk")
                        glyph: "package"
                        value: root.gb(modelData.free)
                        note: qsTr("free of %1").arg(root.gb(modelData.total))
                        level: modelData.total > 0 ? 1 - modelData.free / modelData.total : 0
                    }
                }
            }

            // Programs that use the most memory.
            Section {
                height: procCol.implicitHeight + 36
                Column {
                    id: procCol
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 6
                    SectionHead {
                        title: qsTr("Using the most memory")
                        text: qsTr("Your programs. End one that does not respond; save your work in it first if you can.")
                    }
                    Repeater {
                        model: root.info.processes || []
                        Item {
                            id: proc
                            required property var modelData
                            width: procCol.width
                            height: 40
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width * 0.45
                                text: proc.modelData.name
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                elide: Text.ElideRight
                            }
                            Text {
                                x: parent.width * 0.47
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.gb(proc.modelData.memory) + "   ·   " + qsTr("processor %1 %").arg(Math.round(proc.modelData.cpu))
                                color: theme.c.textMuted
                                font.family: "Inter"
                                font.pixelSize: 12
                            }
                            ChoutesButton {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                compact: true
                                label: qsTr("End")
                                onActivated: backend.endProcess(proc.modelData.pid)
                            }
                        }
                    }
                    ChoutesButton {
                        compact: true
                        glyph: "monitor"
                        label: qsTr("Open Task Manager")
                        onActivated: backend.launch("choutes-task-manager")
                    }
                }
            }

            // The start of the computer.
            Section {
                height: bootCol.implicitHeight + 36
                Column {
                    id: bootCol
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 6
                    SectionHead {
                        title: qsTr("Start of the computer")
                        text: ((root.info.boot || {}).seconds || 0) > 0
                              ? qsTr("The last start took %1 seconds (until the login screen). The slowest parts:").arg(root.info.boot.seconds)
                              : qsTr("The time of the start is not known yet.")
                    }
                    Repeater {
                        model: (root.info.boot || {}).slow || []
                        Text {
                            required property var modelData
                            text: modelData.time + "   " + modelData.name
                            color: theme.c.textMuted
                            font.family: "JetBrains Mono"
                            font.pixelSize: 12
                        }
                    }
                }
            }

            // Programs that start with the desktop.
            Section {
                height: autoCol.implicitHeight + 36
                Column {
                    id: autoCol
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 4
                    SectionHead {
                        title: qsTr("Start with the desktop")
                        text: qsTr("Fewer programs here make the desktop ready sooner. Choutes Project and KDE parts are not shown.")
                    }
                    Repeater {
                        model: root.info.autostart || []
                        ChoutesCheck {
                            required property var modelData
                            label: modelData.name
                            checked: modelData.enabled
                            onToggled: function (value) { backend.setAutostart(modelData.file, value); }
                        }
                    }
                    Text {
                        visible: (root.info.autostart || []).length === 0
                        text: qsTr("No other programs start with the desktop.")
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
            }

            // Safe settings for slower computers.
            Section {
                height: fastCol.implicitHeight + 36
                Column {
                    id: fastCol
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 8
                    SectionHead {
                        title: qsTr("Faster on older computers")
                        text: qsTr("Safe to change at any time, and back again.")
                    }
                    ChoutesCheck {
                        label: qsTr("Shorter animations")
                        checked: !!root.info.reduceAnimations
                        onToggled: function (value) { backend.setReduceAnimations(value); }
                    }
                    ChoutesCheck {
                        visible: !!root.info.indexingAvailable
                        label: qsTr("Search inside files (file indexing)")
                        checked: !!root.info.indexing
                        onToggled: function (value) { backend.setSearchIndexing(value); }
                    }
                    Row {
                        spacing: 10
                        ChoutesButton {
                            compact: true
                            glyph: "broom"
                            label: qsTr("Open Cleaner")
                            onActivated: backend.openApp("cleaner")
                        }
                        ChoutesButton {
                            compact: true
                            glyph: "bolt"
                            label: qsTr("Performance mode in Welcome")
                            onActivated: backend.openApp("welcome")
                        }
                    }
                }
            }
        }
    }
}
