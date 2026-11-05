/*
    ChoutesOS Driver Manager: detects the hardware, shows the driver every device uses, and
    installs or removes drivers, firmware, and processor microcode, as in Linux Mint.
    Follows the light or dark colours of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 940
    height: 700
    minimumWidth: 780
    minimumHeight: 580
    visible: true
    color: theme.c.bg
    title: qsTr("Driver Manager")

    readonly property var devices: backend.devices === "" ? null : JSON.parse(backend.devices)
    readonly property var driverUpdates: JSON.parse(backend.driverUpdates)
    readonly property bool busy: backend.task !== ""
    readonly property bool done: backend.taskResult.indexOf("ok: ") === 0
    readonly property int recommendedCount: {
        if (!devices) return 0;
        var n = 0;
        for (var i = 0; i < devices.length; i++) if (devices[i].needsAction) n++;
        return n;
    }

    // Chosen option of every device: the recommended one where something is missing,
    // otherwise the one in use.
    property var choices: ({})
    property int revision: 0
    onDevicesChanged: resetChoices()
    function resetChoices() {
        var c = {};
        if (devices) {
            for (var i = 0; i < devices.length; i++) {
                var d = devices[i];
                var rec = 0;
                for (var j = 0; j < d.options.length; j++) if (d.options[j].recommended) { rec = j; break; }
                c[d.id] = d.needsAction || d.current < 0 ? rec : d.current;
            }
        }
        choices = c;
        revision++;
        updatePending();
    }
    // Back to the drivers in use (devices with nothing in use keep the recommended choice).
    function revertChoices() {
        var c = {};
        for (var i = 0; i < devices.length; i++) {
            var d = devices[i];
            c[d.id] = d.current >= 0 ? d.current : choices[d.id];
        }
        choices = c;
        revision++;
        updatePending();
    }
    function choose(deviceId, index) {
        choices[deviceId] = index;
        revision++;
        updatePending();
    }
    function plan() {
        var install = [], remove = [], firmware = [];
        if (!devices) return { install: install, remove: remove, firmware: firmware, count: 0 };
        for (var i = 0; i < devices.length; i++) {
            var d = devices[i];
            var sel = choices[d.id];
            if (sel === undefined || sel === d.current) continue;
            var so = d.options[sel];
            var co = d.current >= 0 ? d.options[d.current] : null;
            for (var a = 0; a < so.packages.length; a++) install.push(so.packages[a]);
            for (var b = 0; b < so.firmware.length; b++) firmware.push(so.firmware[b]);
            if (co && co.removable)
                for (var k = 0; k < co.packages.length; k++)
                    if (so.packages.indexOf(co.packages[k]) < 0) remove.push(co.packages[k]);
        }
        return { install: install, remove: remove, firmware: firmware,
                 count: install.length + remove.length + firmware.length };
    }
    // What Apply Changes does; updated whenever a choice changes (not a binding, which would
    // loop through the device list).
    property var pending: ({ install: [], remove: [], firmware: [], count: 0 })
    function updatePending() {
        pending = plan();
    }

    // Header -----------------------------------------------------------------------------
    Item {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 112

        ChoutesIconTile {
            id: headerIcon
            x: 32
            anchors.verticalCenter: parent.verticalCenter
            size: 56
            tone: "accent"
            iconName: "hwinfo"
            fallback: "computer"
        }
        Column {
            anchors.left: headerIcon.right
            anchors.leftMargin: 18
            anchors.right: refresh.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Text {
                text: qsTr("Driver Manager")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
            Row {
                width: parent.width
                spacing: 8
                Rectangle {
                    id: stateDot
                    anchors.verticalCenter: parent.verticalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: !root.devices ? theme.c.accent : (root.recommendedCount > 0 ? theme.c.warning : theme.c.success)
                    // Pulses while the hardware is checked.
                    property real pulse: 1
                    opacity: root.devices ? 1 : pulse
                    Behavior on color { ColorAnimation { duration: 200 } }
                    SequentialAnimation on pulse {
                        running: !root.devices
                        loops: Animation.Infinite
                        NumberAnimation { from: 1; to: 0.3; duration: 600; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.3; to: 1; duration: 600; easing.type: Easing.InOutSine }
                    }
                }
                Text {
                    width: parent.width - 16
                    text: !root.devices ? qsTr("Checking your hardware…")
                          : root.recommendedCount > 0
                            ? qsTr("%n driver(s) recommended for your computer. They are selected below.", "", root.recommendedCount)
                            : qsTr("Your computer does not need any additional drivers.")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 13
                    elide: Text.ElideRight
                }
            }
        }
        ChoutesButton {
            id: refresh
            anchors.right: parent.right
            anchors.rightMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Check again")
            iconName: "view-refresh"
            active: !root.busy && root.devices !== null
            onActivated: backend.scanDrivers()
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: theme.c.divider }
    }

    // Devices ----------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.bottom: footer.top
        contentHeight: Math.max(list.height, scanning.height) + 56
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        // Scanning the hardware.
        Column {
            id: scanning
            x: 32
            y: 28
            width: flick.width - 64
            visible: root.devices === null
            spacing: 16
            topPadding: 70
            Controls.BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 48
                height: 48
                running: scanning.visible
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Detecting your graphics, network, audio, and other devices…")
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }
        }

        Column {
            id: list
            x: 32
            y: 28
            width: flick.width - 64
            spacing: 14
            visible: root.devices !== null
            opacity: visible ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 260 } }

            // Driver updates waiting in Software Update.
            Rectangle {
                width: parent.width
                height: updatesRow.implicitHeight + 32
                radius: 16
                visible: root.driverUpdates.length > 0
                color: theme.c.accentSoft
                border.width: 1
                border.color: theme.c.accentSoftBorder
                Row {
                    id: updatesRow
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    spacing: 14
                    ChoutesIconTile {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 40
                        iconName: "system-software-update"
                    }
                    Column {
                        width: parent.width - 40 - updateButton.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: qsTr("Driver updates are available")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: root.driverUpdates.map(function(u) { return u.name + " " + u.new; }).join(", ")
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    ChoutesButton {
                        id: updateButton
                        anchors.verticalCenter: parent.verticalCenter
                        label: qsTr("Software Update")
                        onActivated: backend.openApp("update")
                    }
                }
            }

            Repeater {
                model: root.devices ? root.devices : []
                Rectangle {
                    id: card
                    required property var modelData
                    readonly property var dev: modelData
                    width: list.width
                    height: cardColumn.implicitHeight + 36
                    radius: 16
                    color: theme.c.surface
                    border.width: 1
                    border.color: dev.needsAction ? theme.c.warningBorder : theme.c.border

                    Column {
                        id: cardColumn
                        x: 20
                        y: 18
                        width: parent.width - 40
                        spacing: 14

                        Row {
                            width: parent.width
                            spacing: 14
                            ChoutesIconTile {
                                size: 42
                                iconName: card.dev.icon
                                fallback: "hwinfo"
                            }
                            Column {
                                width: parent.width - 56
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 4
                                Row {
                                    spacing: 10
                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: card.dev.title
                                        color: theme.c.text
                                        font.family: "Inter"
                                        font.pixelSize: 15
                                        font.weight: Font.DemiBold
                                    }
                                    ChoutesBadge {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: card.dev.category || ""
                                        tone: "neutral"
                                    }
                                    ChoutesBadge {
                                        anchors.verticalCenter: parent.verticalCenter
                                        visible: !!card.dev.needsAction
                                        text: qsTr("Action needed")
                                        tone: "warning"
                                    }
                                }
                                Text {
                                    width: parent.width
                                    visible: text !== ""
                                    text: card.dev.subtitle || ""
                                    color: theme.c.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Rectangle {
                            width: parent.width
                            visible: (card.dev.note || "") !== ""
                            height: noteText.implicitHeight + 20
                            radius: 10
                            color: theme.c.warningSoft
                            Text {
                                id: noteText
                                x: 12
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 24
                                text: card.dev.note || ""
                                color: theme.c.warningText
                                font.family: "Inter"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }

                        // Driver choices.
                        Repeater {
                            model: card.dev.options
                            Rectangle {
                                id: choiceRow
                                required property var modelData
                                required property int index
                                readonly property bool selected: { root.revision; return root.choices[card.dev.id] === index; }
                                width: cardColumn.width
                                height: Math.max(60, choiceText.implicitHeight + 24)
                                radius: 12
                                color: selected ? theme.c.accentSoft : (choiceArea.containsMouse ? theme.c.surfaceHover : theme.c.surfaceAlt)
                                border.width: selected ? 1.5 : 1
                                border.color: selected ? theme.c.accent : theme.c.border
                                Behavior on color { ColorAnimation { duration: 140 } }
                                Behavior on border.color { ColorAnimation { duration: 140 } }

                                Rectangle {
                                    id: radio
                                    x: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 20
                                    height: 20
                                    radius: 10
                                    color: "transparent"
                                    border.width: 2
                                    border.color: choiceRow.selected ? theme.c.accent : theme.c.checkBorder
                                    Behavior on border.color { ColorAnimation { duration: 140 } }
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 10
                                        height: 10
                                        radius: 5
                                        color: theme.c.accent
                                        scale: choiceRow.selected ? 1 : 0
                                        Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                                    }
                                }
                                Column {
                                    id: choiceText
                                    anchors.left: radio.right
                                    anchors.leftMargin: 14
                                    anchors.right: badges.left
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3
                                    Text {
                                        width: parent.width
                                        text: choiceRow.modelData.label
                                        color: theme.c.text
                                        font.family: "Inter"
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        wrapMode: Text.WordWrap
                                    }
                                    Text {
                                        width: parent.width
                                        text: choiceRow.modelData.detail || ""
                                        color: theme.c.textMuted
                                        font.family: "Inter"
                                        font.pixelSize: 12
                                        wrapMode: Text.WordWrap
                                    }
                                }
                                Row {
                                    id: badges
                                    anchors.right: parent.right
                                    anchors.rightMargin: 14
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6
                                    ChoutesBadge {
                                        visible: !!choiceRow.modelData.recommended
                                        text: qsTr("Recommended")
                                    }
                                    ChoutesBadge {
                                        visible: card.dev.current === choiceRow.index
                                        text: qsTr("In use")
                                        tone: "success"
                                    }
                                }
                                MouseArea {
                                    id: choiceArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: !root.busy
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.choose(card.dev.id, choiceRow.index)
                                }
                            }
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 10
                Kirigami.Icon {
                    width: 16
                    height: 16
                    source: "dialog-information"
                }
                Text {
                    width: parent.width - 26
                    text: qsTr("ChoutesOS uses open-source drivers. Proprietary NVIDIA drivers are not part of ChoutesOS.")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    // Footer: progress, result, and the buttons -----------------------------------------
    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 80
        color: theme.c.surface
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: theme.c.divider }

        Column {
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.right: buttons.left
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            ChoutesProgress {
                width: parent.width
                height: 5
                visible: root.busy
            }
            Text {
                width: parent.width
                text: root.busy ? backend.taskStatus
                      : backend.taskResult !== ""
                        ? backend.taskResult.replace(/^(ok|error): /, "")
                          + (root.done && backend.restartNeeded ? " " + qsTr("Restart the computer to finish.") : "")
                        : root.pending.count > 0
                          ? qsTr("%n change(s) selected. Apply Changes installs them; an internet connection is needed.", "", root.pending.count)
                          : ""
                color: root.busy ? theme.c.textMuted
                     : backend.taskResult === "" ? theme.c.textFaint
                     : (root.done ? theme.c.successText : theme.c.warningText)
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
        Row {
            id: buttons
            anchors.right: parent.right
            anchors.rightMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            ChoutesButton {
                visible: backend.restartNeeded && !root.busy
                label: qsTr("Restart Now")
                iconName: "system-reboot"
                onActivated: backend.restartComputer()
            }
            ChoutesButton {
                label: qsTr("Revert")
                active: !root.busy && root.pending.count > 0
                onActivated: root.revertChoices()
            }
            ChoutesButton {
                primary: true
                label: qsTr("Apply Changes")
                iconName: "dialog-ok-apply"
                active: !root.busy && root.pending.count > 0
                onActivated: backend.applyDrivers(root.pending.install.join(" "), root.pending.remove.join(" "),
                                                  root.pending.firmware.join(" "))
            }
        }
    }
}
