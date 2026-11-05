/*
    ChoutesOS Software Update: the ChoutesOS updates and the Arch updates, each with its
    source, installed together (recommended) or separately. Every update says what it is, what
    kind of update it is, its old and new version, and its download size; ChoutesOS updates
    also say what changed. Opened by the update timer when updates are waiting (ChoutesOS is
    checked every day, Arch every 3 days). Follows the light or dark colours of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 820
    height: 700
    minimumWidth: 680
    minimumHeight: 560
    visible: true
    color: theme.c.bg
    title: qsTr("Software Update")

    readonly property var updates: JSON.parse(backend.updates)
    readonly property var ours: updates.filter(function(u) { return u.repo === "choutesos"; })
    readonly property var arch: updates.filter(function(u) { return u.repo === "arch"; })
    readonly property bool busy: backend.task !== ""
    readonly property bool done: backend.taskResult.indexOf("ok: ") === 0
    readonly property bool failed: backend.taskResult.indexOf("error: ") === 0
    readonly property bool upToDate: !backend.checking && !busy && updates.length === 0 && backend.checkError === ""
    property bool useOurs: true
    property bool useArch: true
    property bool showLog: false
    readonly property int chosenCount: (useOurs ? ours.length : 0) + (useArch ? arch.length : 0)
    readonly property bool canUpdate: !busy && !backend.checking && chosenCount > 0
    readonly property bool restartAfter: {
        for (var i = 0; i < updates.length; i++)
            if (updates[i].restart && ((updates[i].repo === "choutesos" && useOurs) || (updates[i].repo === "arch" && useArch)))
                return true;
        return false;
    }

    function totalBytes(list) {
        var n = 0;
        for (var i = 0; i < list.length; i++) n += list[i].bytes || 0;
        return n;
    }
    readonly property real chosenBytes: (useOurs ? totalBytes(ours) : 0) + (useArch ? totalBytes(arch) : 0)

    // One update: what it is, its kind, versions, size, and what changed.
    component UpdateRow: Rectangle {
        id: row
        property var item
        property bool odd: false
        width: parent ? parent.width : 0
        height: rowColumn.implicitHeight + 24
        color: rowHover.hovered ? theme.c.surfaceHover : (odd ? theme.c.surfaceAlt : "transparent")
        Behavior on color { ColorAnimation { duration: 120 } }
        HoverHandler { id: rowHover }

        ChoutesIconTile {
            id: rowIcon
            x: 20
            y: 12
            size: 36
            glyph: row.item.glyph || "package"
            tone: row.item.repo === "choutesos" ? "accent" : "neutral"
        }
        Column {
            id: rowColumn
            anchors.left: rowIcon.right
            anchors.leftMargin: 14
            anchors.right: versions.left
            anchors.rightMargin: 14
            y: 12
            spacing: 5
            Row {
                width: parent.width
                spacing: 8
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, parent.width - kindBadge.width - 8)
                    text: row.item.name
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                ChoutesBadge {
                    id: kindBadge
                    anchors.verticalCenter: parent.verticalCenter
                    text: row.item.kind || ""
                    visible: text !== ""
                    tone: row.item.kind === "Major update" ? "warning" : "neutral"
                }
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: row.item.description || ""
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
            // What changed, for ChoutesOS updates.
            Rectangle {
                width: parent.width
                visible: (row.item.notes || "") !== ""
                height: notesText.implicitHeight + 16
                radius: 8
                color: theme.c.accentSoft
                Text {
                    id: notesText
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 20
                    text: qsTr("What's new: %1").arg(row.item.notes || "")
                    color: theme.c.accentText
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
            Row {
                spacing: 6
                ChoutesBadge { text: row.item.category || qsTr("Package"); tone: "neutral" }
                ChoutesBadge { visible: !!row.item.restart; text: qsTr("Restart after"); tone: "warning" }
            }
        }
        Column {
            id: versions
            anchors.right: parent.right
            anchors.rightMargin: 20
            y: 14
            spacing: 4
            Row {
                anchors.right: parent.right
                spacing: 6
                Text {
                    text: row.item.old
                    color: theme.c.textFaint
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                }
                ChoutesGlyph {
                    anchors.verticalCenter: parent.verticalCenter
                    size: 12
                    name: "arrowRight"
                    color: theme.c.textFaint
                }
                Text {
                    text: row.item.new
                    color: theme.c.accentText
                    font.family: "JetBrains Mono"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }
            Text {
                anchors.right: parent.right
                visible: text !== ""
                text: backend.sizeText(row.item.bytes || 0)
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 11
            }
        }
    }

    // One source of updates: check box, name, number of updates, and the update list.
    component SourceCard: Rectangle {
        id: source
        property string name
        property string origin
        property string badge
        property string glyph
        property var items: []
        property real bytes: 0
        property bool chosen: true
        property bool expanded: true
        property bool locked: false
        signal choose(bool value)

        width: parent ? parent.width : 0
        height: items.length === 0 ? 0 : head.height + listBox.height
        visible: items.length > 0
        radius: 16
        color: theme.c.surface
        border.width: 1
        border.color: source.chosen ? theme.c.accentSoftBorder : theme.c.border
        clip: true
        Behavior on border.color { ColorAnimation { duration: 160 } }

        Item {
            id: head
            width: parent.width
            height: 76
            ChoutesCheck {
                id: sourceCheck
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                checked: source.chosen
                active: !source.locked
                onToggled: (value) => source.choose(value)
            }
            ChoutesIconTile {
                id: sourceIcon
                anchors.left: sourceCheck.right
                anchors.leftMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                size: 42
                glyph: source.glyph
                tone: source.chosen ? "accent" : "neutral"
            }
            Column {
                anchors.left: sourceIcon.right
                anchors.leftMargin: 14
                anchors.right: toggle.left
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Row {
                    spacing: 10
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: source.name
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    ChoutesBadge {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: source.badge !== ""
                        text: source.badge
                    }
                }
                Text {
                    width: parent.width
                    text: qsTr("%n update(s) from %1", "", source.items.length).arg(source.origin)
                          + (source.bytes > 0 ? "  ·  " + backend.sizeText(source.bytes) : "")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
            // Show or hide the updates; the arrow turns with the list.
            Rectangle {
                id: toggle
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                width: toggleRow.implicitWidth + 24
                height: 32
                radius: 9
                color: toggleArea.containsMouse ? theme.c.surfaceHover : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
                Row {
                    id: toggleRow
                    anchors.centerIn: parent
                    spacing: 6
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: source.expanded ? qsTr("Hide") : qsTr("Show")
                        color: theme.c.accentText
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                    ChoutesGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 14
                        name: "chevronDown"
                        color: theme.c.accentText
                        rotation: source.expanded ? 180 : 0
                        Behavior on rotation { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    }
                }
                MouseArea {
                    id: toggleArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: source.expanded = !source.expanded
                }
            }
        }

        // Update list, opened and closed with an animation.
        Item {
            id: listBox
            anchors.top: head.bottom
            width: parent.width
            height: source.expanded ? packages.implicitHeight + 8 : 0
            clip: true
            Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            Rectangle { width: parent.width; height: 1; color: theme.c.divider }
            Column {
                id: packages
                y: 1
                width: parent.width
                Repeater {
                    model: source.items
                    UpdateRow {
                        required property var modelData
                        required property int index
                        width: packages.width
                        item: modelData
                        odd: index % 2 === 1
                    }
                }
            }
        }
    }

    // Header: state of the system and "Check now" -----------------------------------------
    Rectangle {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 120
        gradient: Gradient {
            GradientStop { position: 0.0; color: theme.c.heroTop }
            GradientStop { position: 1.0; color: theme.c.bg }
        }

        ChoutesIconTile {
            id: stateTile
            x: 32
            anchors.verticalCenter: parent.verticalCenter
            size: 60
            tone: backend.checkError !== "" || root.failed ? "warning"
                : root.upToDate || (root.done && root.updates.length === 0) ? "success" : "accent"
            glyph: backend.checkError !== "" || root.failed ? "alert" : backend.checking ? "refresh" : root.upToDate ? "check" : "download"
            spinning: backend.checking
            pulse: root.updates.length > 0 && !root.busy && !backend.checking
        }
        Column {
            anchors.left: stateTile.right
            anchors.leftMargin: 18
            anchors.right: checkButton.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5
            Text {
                width: parent.width
                text: backend.checking ? qsTr("Checking for updates…")
                      : root.busy ? qsTr("Installing updates…")
                      : root.updates.length > 0 ? qsTr("%n update(s) available", "", root.updates.length)
                      : backend.checkError !== "" ? qsTr("Could not check for updates")
                      : qsTr("Your system is up to date")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 23
                font.weight: Font.Bold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: (backend.checkedAt !== "" ? qsTr("Last checked: %1").arg(backend.checkedAt)
                                                : qsTr("ChoutesOS is checked every day, Arch every 3 days."))
                      + (root.updates.length > 0 && root.chosenBytes > 0 ? "  ·  " + qsTr("%1 to download").arg(backend.sizeText(root.chosenBytes)) : "")
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
        ChoutesButton {
            id: checkButton
            anchors.right: parent.right
            anchors.rightMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Check Now")
            glyph: "refresh"
            active: !root.busy && !backend.checking
            onActivated: backend.checkNow()
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: theme.c.divider }
    }

    // Content ----------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.bottom: footer.top
        contentHeight: content.height + 56
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 32
            y: 28
            width: flick.width - 64
            spacing: 14

            // Checking, nothing known yet.
            Column {
                width: parent.width
                visible: backend.checking && root.updates.length === 0
                spacing: 18
                topPadding: 56
                ChoutesIconTile {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 76
                    tone: "accent"
                    glyph: "search"
                    pulse: parent.visible
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Looking for ChoutesOS and Arch updates…")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 14
                }
            }

            // Up to date.
            Column {
                id: upToDateView
                width: parent.width
                visible: root.upToDate
                spacing: 14
                topPadding: 48
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 96
                    height: 96
                    radius: 48
                    color: theme.c.successSoft
                    border.width: 1
                    border.color: theme.c.successBorder
                    scale: upToDateView.visible ? 1 : 0.8
                    opacity: upToDateView.visible ? 1 : 0
                    Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
                    Behavior on opacity { NumberAnimation { duration: 220 } }
                    ChoutesGlyph {
                        anchors.centerIn: parent
                        size: 46
                        lineWidth: 2.4
                        name: "check"
                        color: theme.c.success
                    }
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("Everything is up to date")
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("All ChoutesOS and Arch packages are current. Software Update tells you when new updates arrive.")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            // The check failed.
            Rectangle {
                width: parent.width
                visible: backend.checkError !== "" && !backend.checking
                height: errorRow.implicitHeight + 32
                radius: 14
                color: theme.c.warningSoft
                border.width: 1
                border.color: theme.c.warningBorder
                Row {
                    id: errorRow
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    spacing: 14
                    ChoutesGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 22
                        name: "alert"
                        color: theme.c.warningText
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 22 - 14 - retry.width - 14
                        spacing: 3
                        Text {
                            text: qsTr("Could not check for updates")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: backend.checkError
                            color: theme.c.warningText
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                    ChoutesButton {
                        id: retry
                        anchors.verticalCenter: parent.verticalCenter
                        label: qsTr("Try Again")
                        glyph: "refresh"
                        onActivated: backend.checkNow()
                    }
                }
            }

            // Result of the installation.
            Rectangle {
                width: parent.width
                visible: backend.taskResult !== "" && !root.busy
                height: resultRow.implicitHeight + 32
                radius: 14
                color: root.done ? theme.c.successSoft : theme.c.warningSoft
                border.width: 1
                border.color: root.done ? theme.c.successBorder : theme.c.warningBorder
                opacity: visible ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 240 } }
                Row {
                    id: resultRow
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    spacing: 14
                    ChoutesGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 22
                        name: root.done ? "check" : "alert"
                        color: root.done ? theme.c.successText : theme.c.warningText
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 22 - 14
                        text: backend.taskResult.replace(/^(ok|error): /, "")
                              + (root.done && backend.restartNeeded ? " " + qsTr("Restart the computer to finish.") : "")
                        color: root.done ? theme.c.successText : theme.c.warningText
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // Progress of the installation, with the details on request.
            Rectangle {
                width: parent.width
                visible: root.busy
                height: progressColumn.implicitHeight + 36
                radius: 16
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Column {
                    id: progressColumn
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 12
                    Item {
                        width: parent.width
                        height: 22
                        Text {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Installing updates")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.showLog ? qsTr("Hide details") : qsTr("Show details")
                            color: logArea.containsMouse ? theme.c.text : theme.c.accentText
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            MouseArea {
                                id: logArea
                                anchors.fill: parent
                                anchors.margins: -6
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.showLog = !root.showLog
                            }
                        }
                    }
                    ChoutesProgress {
                        width: parent.width
                        height: 6
                    }
                    Text {
                        width: parent.width
                        text: backend.taskStatus
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                    Rectangle {
                        width: parent.width
                        height: root.showLog ? logText.implicitHeight + 24 : 0
                        visible: height > 0
                        radius: 10
                        color: theme.c.codeBg
                        clip: true
                        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Text {
                            id: logText
                            x: 12
                            y: 12
                            width: parent.width - 24
                            text: backend.taskLog
                            color: theme.c.codeText
                            font.family: "JetBrains Mono"
                            font.pixelSize: 11
                            wrapMode: Text.WrapAnywhere
                        }
                    }
                }
            }

            // What to install.
            Text {
                visible: root.updates.length > 0
                text: qsTr("Choose what to install")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
                font.weight: Font.DemiBold
                font.letterSpacing: 0.8
                font.capitalization: Font.AllUppercase
            }
            SourceCard {
                name: qsTr("ChoutesOS updates")
                origin: qsTr("the ChoutesOS package repository")
                badge: qsTr("Recommended")
                glyph: "sparkles"
                items: root.ours
                bytes: root.totalBytes(root.ours)
                chosen: root.useOurs
                locked: root.busy
                onChoose: (value) => root.useOurs = value
            }
            SourceCard {
                name: qsTr("Arch updates")
                origin: qsTr("the Arch repositories")
                badge: ""
                glyph: "package"
                items: root.arch
                bytes: root.totalBytes(root.arch)
                expanded: root.arch.length <= 12
                chosen: root.useArch
                locked: root.busy
                onChoose: (value) => root.useArch = value
            }

            // Only one source chosen.
            Rectangle {
                width: parent.width
                visible: root.ours.length > 0 && root.arch.length > 0 && !(root.useOurs && root.useArch)
                height: bothText.implicitHeight + 24
                radius: 12
                color: theme.c.warningSoft
                Row {
                    x: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 28
                    spacing: 10
                    ChoutesGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 18
                        name: "alert"
                        color: theme.c.warningText
                    }
                    Text {
                        id: bothText
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 28
                        text: qsTr("Installing both together is the safest choice: some ChoutesOS updates expect the newest Arch packages.")
                        color: theme.c.warningText
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
            Row {
                width: parent.width
                visible: root.updates.length > 0
                spacing: 10
                ChoutesGlyph {
                    size: 16
                    name: "shield"
                    color: theme.c.textFaint
                }
                Text {
                    width: parent.width - 26
                    text: qsTr("On Btrfs, a snapshot is saved before and after the update, so it can be undone with Btrfs Assistant. Flatpak applications are updated in Bazaar.")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    // Footer -----------------------------------------------------------------------------
    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 76
        color: theme.c.surface
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: theme.c.divider }

        ChoutesCheck {
            id: snooze
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            visible: root.updates.length > 0 && !root.busy && backend.taskResult === ""
            label: root.restartAfter ? qsTr("Remind me in 7 days  ·  a restart is needed after") : qsTr("Remind me again in 7 days")
        }
        Row {
            id: buttons
            anchors.right: parent.right
            anchors.rightMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            ChoutesButton {
                visible: root.done && backend.restartNeeded && !root.busy
                label: qsTr("Restart Now")
                glyph: "power"
                onActivated: backend.restartComputer()
            }
            ChoutesButton {
                label: root.updates.length > 0 && backend.taskResult === "" ? qsTr("Later") : qsTr("Close")
                active: !root.busy
                onActivated: {
                    backend.later(snooze.visible && snooze.checked);
                    Qt.quit();
                }
            }
            ChoutesButton {
                visible: root.updates.length > 0
                primary: true
                label: root.chosenCount > 0 ? qsTr("Update Now (%1)").arg(root.chosenCount) : qsTr("Update Now")
                glyph: "download"
                active: root.canUpdate
                onActivated: {
                    root.showLog = false;
                    backend.updateNow(root.useOurs, root.useArch);
                }
            }
        }
    }
}
