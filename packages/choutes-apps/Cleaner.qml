/*
    Cleaner: frees space that the system and this user no longer need (old versions of
    packages, unused Flatpak runtimes, old logs, old thumbnails, AUR build files, packages no
    longer needed, the Trash). Cleans by itself once a week; follows the light or dark colours.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 980
    height: 720
    minimumWidth: 780
    minimumHeight: 560
    visible: true
    color: theme.c.bg
    title: qsTr("Cleaner")

    ChoutesBackdrop { }

    readonly property var items: JSON.parse(backend.cleanerItems)
    readonly property var result: backend.cleanerResult !== "" ? JSON.parse(backend.cleanerResult) : null
    readonly property var summary: JSON.parse(backend.cleanerSummary)
    readonly property var storage: JSON.parse(backend.storageInfo)
    readonly property bool busy: backend.cleanerState === "scanning" || backend.cleanerState === "cleaning"
    // The items that are ticked (id -> true); filled from the defaults of every scan.
    property var picked: ({})
    property int pickedRevision: 0

    function sizeText(n) {
        if (n < 0) return qsTr("Shown after cleaning");
        if (n >= 1073741824) return (n / 1073741824).toFixed(1) + " GB";
        if (n >= 1048576) return (n / 1048576).toFixed(1) + " MB";
        if (n >= 1024) return (n / 1024).toFixed(0) + " KB";
        return n > 0 ? n + " B" : qsTr("Nothing to clean");
    }
    function pickedIds() {
        var ids = [];
        for (var i = 0; i < items.length; i++)
            if (picked[items[i].id] && items[i].bytes !== 0) ids.push(items[i].id);
        return ids;
    }
    function pickedBytes() {
        var total = 0;
        pickedRevision;
        for (var i = 0; i < items.length; i++)
            if (picked[items[i].id] && items[i].bytes > 0) total += items[i].bytes;
        return total;
    }
    // A new list after every scan and cleaning: the ticks start again from its defaults.
    property string seenItems: ""
    Connections {
        target: backend
        function onCleanerChanged() {
            if (backend.cleanerState === "ready" && backend.cleanerItems !== root.seenItems) {
                root.seenItems = backend.cleanerItems;
                root.resetPicked();
            }
        }
    }
    function resetPicked() {
        var p = {};
        for (var i = 0; i < items.length; i++) p[items[i].id] = items[i].checked && items[i].bytes !== 0;
        picked = p;
        pickedRevision += 1;
    }
    Component.onCompleted: {
        if (backend.cleanerState === "ready") {
            seenItems = backend.cleanerItems;
            resetPicked();
        }
    }

    Flickable {
        id: flick
        objectName: "page"    // found by the package check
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

            // Pack 283: the settings of this application, at the top right as in Software.
            Item {
                width: parent.width
                height: 40
                ChoutesSettingsButton {
                    anchors.right: parent.right
                    appTitle: qsTr("Cleaner")
                }
            }

            // The disk: how full it is, what can be freed, and Clean Now.
            Rectangle {
                id: hero
                width: parent.width
                height: 232
                radius: 20
                clip: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#24164A" }
                    GradientStop { position: 1.0; color: "#152056" }
                }
                Rectangle {
                    x: parent.width - 220
                    y: -90
                    width: 300
                    height: 300
                    radius: 150
                    color: "#FFFFFF"
                    opacity: 0.06
                }
                Canvas {
                    id: gauge
                    x: 30
                    anchors.verticalCenter: parent.verticalCenter
                    width: 168
                    height: 168
                    readonly property real used: root.storage.total > 0 ? (root.storage.total - root.storage.free) / root.storage.total : 0
                    readonly property real freeable: root.storage.total > 0 ? Math.min(gauge.used, root.pickedBytes() / root.storage.total) : 0
                    onUsedChanged: requestPaint()
                    onFreeableChanged: requestPaint()
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        var r = width / 2 - 12, cx = width / 2, cy = height / 2, start = -Math.PI / 2;
                        c.lineWidth = 16;
                        c.lineCap = "round";
                        c.strokeStyle = "rgba(255,255,255,0.18)";
                        c.beginPath(); c.arc(cx, cy, r, 0, Math.PI * 2); c.stroke();
                        if (gauge.used > 0) {
                            c.strokeStyle = "#FFFFFF";
                            c.beginPath(); c.arc(cx, cy, r, start, start + Math.PI * 2 * gauge.used); c.stroke();
                        }
                        if (gauge.freeable > 0.002) {
                            c.strokeStyle = "#FFD84D";
                            c.beginPath();
                            c.arc(cx, cy, r, start + Math.PI * 2 * (gauge.used - gauge.freeable), start + Math.PI * 2 * gauge.used);
                            c.stroke();
                        }
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: 0
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: root.storage.total > 0 ? Math.round(gauge.used * 100) + "%" : "–"
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 34
                            font.weight: Font.Bold
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: qsTr("used")
                            color: "#D8FFF0"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                    }
                }
                Column {
                    anchors.left: gauge.right
                    anchors.leftMargin: 32
                    anchors.right: parent.right
                    anchors.rightMargin: 30
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8
                    Row {
                        spacing: 10
                        Image {
                            width: 30
                            height: 30
                            source: "file://" + backend.dataDir + "/choutes-cleaner.svg"
                            sourceSize.width: 60
                            sourceSize.height: 60
                            smooth: true
                        }
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Cleaner")
                            color: "#D8FFF0"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                    }
                    Text {
                        width: parent.width
                        text: backend.cleanerState === "scanning" ? qsTr("Searching for leftovers…")
                              : backend.cleanerState === "cleaning" ? qsTr("Tidying up…")
                              : root.pickedBytes() > 0 ? qsTr("%1 can be freed").arg(root.sizeText(root.pickedBytes()))
                              : qsTr("Spotless! Nothing to clear")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 28
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: backend.cleanerState === "cleaning" ? backend.cleanerStatus
                              : root.storage.total > 0
                                ? qsTr("%1 free of %2. Your own files are never touched.").arg(backend.sizeText(root.storage.free)).arg(backend.sizeText(root.storage.total))
                                : qsTr("Your own files are never touched.")
                        color: "#D8FFF0"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                    Item { width: 1; height: 6 }
                    Row {
                        spacing: 10
                        Rectangle {
                            id: cleanButton
                            readonly property bool can: !root.busy && root.pickedIds().length > 0
                            width: cleanRow.implicitWidth + 36
                            height: 44
                            radius: 12
                            opacity: can ? 1 : 0.5
                            color: cleanArea.containsMouse && can ? "#F0FFF8" : "#FFFFFF"
                            Row {
                                id: cleanRow
                                anchors.centerIn: parent
                                spacing: 8
                                ChoutesGlyph {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: "broom"
                                    size: 17
                                    lineWidth: 2.2
                                    color: "#0B5E4A"
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: qsTr("Clean Now")
                                    color: "#0B5E4A"
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.Bold
                                }
                            }
                            MouseArea {
                                id: cleanArea
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: cleanButton.can
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.cleanNow(JSON.stringify(root.pickedIds()))
                            }
                        }
                        Rectangle {
                            width: rescanText.implicitWidth + 32
                            height: 44
                            radius: 12
                            opacity: root.busy ? 0.5 : 1
                            color: rescanArea.containsMouse && !root.busy ? "#40FFFFFF" : "#26FFFFFF"
                            border.width: 1
                            border.color: "#55FFFFFF"
                            Text {
                                id: rescanText
                                anchors.centerIn: parent
                                text: qsTr("Scan Again")
                                color: "#FFFFFF"
                                font.family: "Inter"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            MouseArea {
                                id: rescanArea
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: !root.busy
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.scanCleaner()
                            }
                        }
                    }
                }
                ChoutesProgress {
                    visible: root.busy
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 16
                    value: -1
                }
            }

            // The result of the last cleaning.
            Rectangle {
                visible: root.result !== null && !root.busy
                width: parent.width
                height: visible ? resultRow.implicitHeight + 30 : 0
                radius: 16
                color: root.result && root.result.errors.length > 0 ? theme.c.warningSoft : theme.c.successSoft
                border.width: 1
                border.color: root.result && root.result.errors.length > 0 ? theme.c.warningBorder : theme.c.successBorder
                Row {
                    id: resultRow
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    spacing: 14
                    ChoutesIconTile {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 40
                        glyph: root.result && root.result.errors.length > 0 ? "alert" : "check"
                        tone: root.result && root.result.errors.length > 0 ? "warning" : "success"
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 54
                        spacing: 3
                        Text {
                            width: parent.width
                            text: root.result ? qsTr("%1 freed").arg(root.sizeText(root.result.freed)) : ""
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 16
                            font.weight: Font.Bold
                        }
                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: root.result ? root.result.errors.join(" ") : ""
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // What can be cleaned: one tile each; a click chooses it.
            Text {
                text: qsTr("What to clear")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 18
                font.weight: Font.Bold
            }
            Flow {
                id: list
                width: parent.width
                spacing: 14
                Repeater {
                    model: root.items
                    Rectangle {
                        id: row
                        required property var modelData
                        required property int index
                        readonly property bool empty: row.modelData.bytes === 0
                        readonly property bool on: { root.pickedRevision; return root.picked[row.modelData.id] === true; }
                        width: (list.width - 14) / 2
                        height: 132
                        radius: 18
                        opacity: row.empty ? 0.6 : 1
                        color: row.on ? theme.c.accentSoft : rowArea.containsMouse && !row.empty ? theme.c.surfaceHover : theme.c.surface
                        border.width: row.on ? 2 : 1
                        border.color: row.on ? theme.c.accent : theme.c.border
                        function flip() {
                            if (root.busy || row.empty)
                                return;
                            var p = root.picked;
                            p[row.modelData.id] = !row.on;
                            root.picked = p;
                            root.pickedRevision += 1;
                        }
                        MouseArea {
                            id: rowArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: row.empty ? Qt.ArrowCursor : Qt.PointingHandCursor
                            onClicked: row.flip()
                        }
                        ChoutesIconTile {
                            id: rowTile
                            x: 18
                            y: 18
                            size: 44
                            glyph: row.modelData.glyph
                            tone: row.empty ? "neutral" : "accent"
                        }
                        // Chosen or not (the whole tile is the switch).
                        Rectangle {
                            id: rowCheck
                            anchors.right: parent.right
                            anchors.rightMargin: 18
                            y: 22
                            visible: !row.empty
                            width: 26
                            height: 26
                            radius: 13
                            color: row.on ? theme.c.accent : "transparent"
                            border.width: row.on ? 0 : 2
                            border.color: theme.c.checkBorder
                            ChoutesGlyph {
                                anchors.centerIn: parent
                                visible: row.on
                                name: "check"
                                size: 14
                                lineWidth: 2.6
                                color: "#FFFFFF"
                            }
                        }
                        Column {
                            anchors.left: rowTile.right
                            anchors.leftMargin: 14
                            anchors.right: rowCheck.left
                            anchors.rightMargin: 10
                            y: 18
                            spacing: 3
                            Row {
                                spacing: 8
                                Text {
                                    text: row.modelData.title
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                }
                                ChoutesBadge {
                                    visible: row.modelData.weekly
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: qsTr("Weekly")
                                    tone: "neutral"
                                }
                            }
                            Text {
                                width: parent.width
                                text: row.modelData.detail
                                color: theme.c.textMuted
                                font.family: "Inter"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }
                        Text {
                            x: 18
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 16
                            text: root.sizeText(row.modelData.bytes)
                            color: row.modelData.bytes > 0 ? theme.c.text : theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: row.modelData.bytes > 0 ? 20 : 13
                            font.weight: row.modelData.bytes > 0 ? Font.Bold : Font.Normal
                        }
                    }
                }
                Rectangle {
                    visible: root.items.length === 0
                    width: list.width
                    height: visible ? 120 : 0
                    radius: 18
                    color: theme.c.surface
                    border.width: 1
                    border.color: theme.c.border
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("Searching for leftovers…")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                    }
                }
            }

            // Cleaning by itself once a week.
            Rectangle {
                width: parent.width
                height: weeklyColumn.implicitHeight + 36
                radius: 16
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Column {
                    id: weeklyColumn
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 40
                    spacing: 8
                    ChoutesCheck {
                        label: qsTr("Clean by itself once a week")
                        checked: backend.cleanerAuto
                        active: !root.busy
                        onToggled: function (value) { backend.setCleanerAuto(value); }
                    }
                    Text {
                        width: parent.width
                        text: qsTr("Once a week, old versions of packages, unused runtimes, old logs, old thumbnails, and AUR build files are removed in the background, and a notification tells how much space was freed. Packages no longer needed and the Trash are only cleaned when you choose them here.")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                    Text {
                        width: parent.width
                        visible: text !== ""
                        text: root.summary.text
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
