/*
    ChoutesOS Driver Manager: detects the hardware, shows the driver every device uses, and
    installs or removes drivers, firmware, and processor microcode, as in Linux Mint.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 920
    height: 680
    minimumWidth: 760
    minimumHeight: 560
    visible: true
    color: "#15131F"
    title: qsTr("Driver Manager")

    readonly property var devices: backend.devices === "" ? null : JSON.parse(backend.devices)
    readonly property var driverUpdates: JSON.parse(backend.driverUpdates)
    readonly property bool busy: backend.task !== ""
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
    Rectangle {
        id: header
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 104
        color: "#1A1726"
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: "#2E2843" }

        Rectangle {
            id: headerIcon
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            width: 56
            height: 56
            radius: 16
            color: "#2B2148"
            border.width: 1
            border.color: "#4A3880"
            Kirigami.Icon { anchors.centerIn: parent; width: 32; height: 32; source: "hwinfo" }
        }
        Column {
            anchors.left: headerIcon.right
            anchors.leftMargin: 18
            anchors.right: refresh.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                text: qsTr("Driver Manager")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.DemiBold
            }
            Row {
                spacing: 8
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 9
                    height: 9
                    radius: 5
                    color: !root.devices ? "#7FA7F5" : (root.recommendedCount > 0 ? "#F2B84B" : "#43C57A")
                }
                Text {
                    text: !root.devices ? qsTr("Checking your hardware…")
                          : root.recommendedCount > 0
                            ? qsTr("%n driver(s) recommended for your computer. They are selected below.", "", root.recommendedCount)
                            : qsTr("Your computer does not need any additional drivers.")
                    color: "#B4AFC8"
                    font.family: "Inter"
                    font.pixelSize: 13
                }
            }
        }
        ChoutesButton {
            id: refresh
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Check again")
            iconName: "view-refresh"
            active: !root.busy && root.devices !== null
            onActivated: backend.scanDrivers()
        }
    }

    // Devices ----------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.bottom: footer.top
        contentHeight: list.height + 48
        clip: true
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Controls.BusyIndicator {
            anchors.centerIn: parent
            running: root.devices === null
            visible: running
        }

        Column {
            id: list
            x: 28
            y: 24
            width: flick.width - 56
            spacing: 14
            visible: root.devices !== null

            // Driver updates waiting in Software Update.
            Rectangle {
                width: parent.width
                height: updatesRow.implicitHeight + 32
                radius: 14
                visible: root.driverUpdates.length > 0
                color: "#211A33"
                border.width: 1
                border.color: "#4A3880"
                Row {
                    id: updatesRow
                    x: 18
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 36
                    spacing: 14
                    Kirigami.Icon { width: 28; height: 28; source: "system-software-update"; anchors.verticalCenter: parent.verticalCenter }
                    Column {
                        width: parent.width - 28 - updateButton.width - 28
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            text: qsTr("Driver updates are available")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: root.driverUpdates.map(function(u) { return u.name + " " + u.new; }).join(", ")
                            color: "#B4AFC8"
                            font.family: "Inter"
                            font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                    }
                    ChoutesButton {
                        id: updateButton
                        anchors.verticalCenter: parent.verticalCenter
                        label: qsTr("Software Update")
                        iconName: "system-software-update"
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
                    height: cardColumn.implicitHeight + 32
                    radius: 14
                    color: "#1A1726"
                    border.width: 1
                    border.color: dev.needsAction ? "#5C4B22" : "#2E2843"

                    Column {
                        id: cardColumn
                        x: 18
                        y: 16
                        width: parent.width - 36
                        spacing: 12

                        Row {
                            width: parent.width
                            spacing: 14
                            Rectangle {
                                width: 40
                                height: 40
                                radius: 12
                                color: "#262236"
                                Kirigami.Icon { anchors.centerIn: parent; width: 24; height: 24; source: card.dev.icon; fallback: "hwinfo" }
                            }
                            Column {
                                width: parent.width - 54
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 3
                                Row {
                                    spacing: 10
                                    Text {
                                        text: card.dev.title
                                        color: "#FFFFFF"
                                        font.family: "Inter"
                                        font.pixelSize: 15
                                        font.weight: Font.DemiBold
                                    }
                                    Rectangle {
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: catText.implicitWidth + 16
                                        height: 20
                                        radius: 10
                                        color: "#2B2148"
                                        Text {
                                            id: catText
                                            anchors.centerIn: parent
                                            text: card.dev.category
                                            color: "#C9B3FF"
                                            font.family: "Inter"
                                            font.pixelSize: 11
                                            font.weight: Font.DemiBold
                                        }
                                    }
                                }
                                Text {
                                    width: parent.width
                                    visible: text !== ""
                                    text: card.dev.subtitle
                                    color: "#8C86A3"
                                    font.family: "Inter"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: card.dev.note
                            color: "#F2B84B"
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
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
                                height: Math.max(58, choiceText.implicitHeight + 22)
                                radius: 10
                                color: selected ? "#241A3F" : (choiceArea.containsMouse ? "#1F1B2D" : "#1C1929")
                                border.width: selected ? 1.5 : 1
                                border.color: selected ? "#7C46F3" : "#2A2540"
                                Behavior on color { ColorAnimation { duration: 120 } }

                                Rectangle {
                                    id: radio
                                    x: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 18
                                    height: 18
                                    radius: 9
                                    color: "transparent"
                                    border.width: 2
                                    border.color: choiceRow.selected ? "#9660F8" : "#4A4361"
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 8
                                        height: 8
                                        radius: 4
                                        color: "#9660F8"
                                        visible: choiceRow.selected
                                    }
                                }
                                Column {
                                    id: choiceText
                                    anchors.left: radio.right
                                    anchors.leftMargin: 14
                                    anchors.right: badges.left
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2
                                    Text {
                                        width: parent.width
                                        text: choiceRow.modelData.label
                                        color: "#EEECF6"
                                        font.family: "Inter"
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold
                                        wrapMode: Text.WordWrap
                                    }
                                    Text {
                                        width: parent.width
                                        text: choiceRow.modelData.detail
                                        color: "#9C96B3"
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
                                    Rectangle {
                                        visible: choiceRow.modelData.recommended
                                        width: recText.implicitWidth + 16
                                        height: 22
                                        radius: 11
                                        color: "#2B2148"
                                        Text { id: recText; anchors.centerIn: parent; text: qsTr("Recommended"); color: "#C9B3FF"; font.family: "Inter"; font.pixelSize: 11; font.weight: Font.DemiBold }
                                    }
                                    Rectangle {
                                        visible: card.dev.current === choiceRow.index
                                        width: useText.implicitWidth + 16
                                        height: 22
                                        radius: 11
                                        color: "#14301F"
                                        Text { id: useText; anchors.centerIn: parent; text: qsTr("In use"); color: "#6EE7A1"; font.family: "Inter"; font.pixelSize: 11; font.weight: Font.DemiBold }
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

            Text {
                width: parent.width
                text: qsTr("ChoutesOS uses open-source drivers. Proprietary NVIDIA drivers are not part of ChoutesOS.")
                color: "#6E6886"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }

    // Footer: progress, result, and the buttons -----------------------------------------
    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 76
        color: "#1A1726"
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: "#2E2843" }

        Row {
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.right: buttons.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Controls.BusyIndicator {
                width: 30
                height: 30
                running: root.busy
                visible: running
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                width: parent.width - (root.busy ? 42 : 0)
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool ok: backend.taskResult.indexOf("ok: ") === 0
                text: root.busy ? backend.taskStatus
                      : backend.taskResult !== ""
                        ? backend.taskResult.replace(/^(ok|error): /, "")
                          + (ok && backend.restartNeeded ? " " + qsTr("Restart the computer to finish.") : "")
                        : root.pending.count > 0 ? qsTr("Apply Changes installs the selected drivers. An internet connection is needed.")
                        : ""
                color: root.busy ? "#B4AFC8" : (backend.taskResult === "" ? "#8C86A3" : (ok ? "#43C57A" : "#F2B84B"))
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
            anchors.rightMargin: 28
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
                iconName: "edit-undo"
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
