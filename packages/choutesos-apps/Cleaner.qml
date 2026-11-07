/*
    ChoutesOS Cleaner: frees space that the system and this user no longer need (old versions of
    packages, unused Flatpak runtimes, old logs, old thumbnails, AUR build files, packages no
    longer needed, the Trash). Cleans by itself once a week; follows the light or dark colours.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 880
    height: 660
    minimumWidth: 760
    minimumHeight: 560
    visible: true
    color: theme.c.bg
    title: qsTr("ChoutesOS Cleaner")

    readonly property var items: JSON.parse(backend.cleanerItems)
    readonly property var result: backend.cleanerResult !== "" ? JSON.parse(backend.cleanerResult) : null
    readonly property var summary: JSON.parse(backend.cleanerSummary)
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

            // Heading.
            Row {
                spacing: 16
                Image {
                    width: 56
                    height: 56
                    source: "file://" + backend.dataDir + "/choutesos-cleaner.svg"
                    sourceSize.width: 112
                    sourceSize.height: 112
                    smooth: true
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text {
                        text: qsTr("ChoutesOS Cleaner")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 26
                        font.weight: Font.Bold
                    }
                    Text {
                        text: qsTr("Keeps your storage clean and your computer light.")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                    }
                }
            }

            // The space that can be freed, and the button.
            Rectangle {
                width: parent.width
                height: 112
                radius: 18
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: theme.c.supportStart }
                    GradientStop { position: 1.0; color: theme.c.supportEnd }
                }
                Column {
                    x: 26
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - cleanButton.width - 78
                    spacing: 6
                    Text {
                        width: parent.width
                        text: backend.cleanerState === "scanning" ? qsTr("Looking for files that are no longer needed…")
                              : backend.cleanerState === "cleaning" ? qsTr("Cleaning…")
                              : root.pickedBytes() > 0 ? qsTr("%1 can be freed").arg(root.sizeText(root.pickedBytes()))
                              : qsTr("Your computer is clean")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 24
                        font.weight: Font.Bold
                        elide: Text.ElideRight
                    }
                    Text {
                        width: parent.width
                        text: backend.cleanerState === "cleaning" ? backend.cleanerStatus
                              : qsTr("Choose what to clean below. Nothing that you made yourself is removed.")
                        color: "#E9E2FF"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                    }
                }
                ChoutesButton {
                    id: cleanButton
                    anchors.right: parent.right
                    anchors.rightMargin: 26
                    anchors.verticalCenter: parent.verticalCenter
                    label: qsTr("Clean Now")
                    glyph: "broom"
                    active: !root.busy && root.pickedIds().length > 0
                    onActivated: backend.cleanNow(JSON.stringify(root.pickedIds()))
                }
                ChoutesProgress {
                    visible: root.busy
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 14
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

            // What can be cleaned.
            Rectangle {
                width: parent.width
                height: list.height
                radius: 16
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Column {
                    id: list
                    width: parent.width
                    Repeater {
                        model: root.items
                        Item {
                            id: row
                            required property var modelData
                            required property int index
                            readonly property bool empty: row.modelData.bytes === 0
                            width: list.width
                            height: Math.max(76, rowText.implicitHeight + 28)
                            ChoutesIconTile {
                                id: rowTile
                                x: 18
                                anchors.verticalCenter: parent.verticalCenter
                                size: 42
                                glyph: row.modelData.glyph
                                tone: row.empty ? "neutral" : "accent"
                            }
                            Column {
                                id: rowText
                                anchors.left: rowTile.right
                                anchors.leftMargin: 14
                                anchors.right: rowSize.left
                                anchors.rightMargin: 14
                                anchors.verticalCenter: parent.verticalCenter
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
                                }
                            }
                            Text {
                                id: rowSize
                                anchors.right: rowCheck.left
                                anchors.rightMargin: 18
                                anchors.verticalCenter: parent.verticalCenter
                                width: 130
                                horizontalAlignment: Text.AlignRight
                                text: root.sizeText(row.modelData.bytes)
                                color: row.modelData.bytes > 0 ? theme.c.text : theme.c.textFaint
                                font.family: "Inter"
                                font.pixelSize: row.modelData.bytes > 0 ? 14 : 12
                                font.weight: row.modelData.bytes > 0 ? Font.DemiBold : Font.Normal
                                wrapMode: Text.WordWrap
                            }
                            ChoutesCheck {
                                id: rowCheck
                                anchors.right: parent.right
                                anchors.rightMargin: 20
                                anchors.verticalCenter: parent.verticalCenter
                                active: !root.busy && !row.empty
                                checked: { root.pickedRevision; return root.picked[row.modelData.id] === true; }
                                onToggled: function (value) {
                                    var p = root.picked;
                                    p[row.modelData.id] = value;
                                    root.picked = p;
                                    root.pickedRevision += 1;
                                }
                            }
                            Rectangle {
                                visible: row.index < root.items.length - 1
                                anchors.bottom: parent.bottom
                                x: 18
                                width: parent.width - 36
                                height: 1
                                color: theme.c.divider
                            }
                        }
                    }
                    Item {
                        visible: root.items.length === 0
                        width: list.width
                        height: visible ? 120 : 0
                        Text {
                            anchors.centerIn: parent
                            text: qsTr("Looking for files that are no longer needed…")
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 14
                        }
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
