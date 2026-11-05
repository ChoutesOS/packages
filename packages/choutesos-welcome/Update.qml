/*
    ChoutesOS Software Update: the ChoutesOS updates and the Arch updates, each with its
    source, installed together (recommended) or separately. Opened by the update timer when
    updates are waiting (ChoutesOS is checked every day, Arch every 3 days).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 760
    height: 640
    minimumWidth: 640
    minimumHeight: 520
    visible: true
    color: "#15131F"
    title: qsTr("Software Update")

    readonly property var updates: JSON.parse(backend.updates)
    readonly property var ours: updates.filter(function(u) { return u.repo === "choutesos"; })
    readonly property var arch: updates.filter(function(u) { return u.repo === "arch"; })
    readonly property bool busy: backend.task !== ""
    readonly property bool done: backend.taskResult.indexOf("ok: ") === 0
    property bool useOurs: true
    property bool useArch: true
    readonly property bool canUpdate: !busy && !backend.checking
        && ((useOurs && ours.length > 0) || (useArch && arch.length > 0))

    component SourceCard: Rectangle {
        id: source
        property string name
        property string origin
        property string badge
        property string iconName
        property var items: []
        property bool chosen: true
        property bool expanded: false
        signal choose(bool value)

        width: parent ? parent.width : 0
        height: items.length === 0 ? 0 : sourceColumn.implicitHeight + 32
        visible: items.length > 0
        radius: 14
        color: "#1A1726"
        border.width: chosen ? 1.5 : 1
        border.color: chosen ? "#5B3BB0" : "#2E2843"

        Column {
            id: sourceColumn
            x: 18
            y: 16
            width: parent.width - 36
            spacing: 12
            Row {
                width: parent.width
                spacing: 14
                ChoutesCheck {
                    anchors.verticalCenter: parent.verticalCenter
                    checked: source.chosen
                    onToggled: (value) => source.choose(value)
                }
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40
                    radius: 12
                    color: "#262236"
                    Kirigami.Icon { anchors.centerIn: parent; width: 24; height: 24; source: source.iconName; fallback: "package-x-generic" }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 20 - 40 - 28 - toggle.width - 14
                    spacing: 3
                    Row {
                        spacing: 10
                        Text {
                            text: source.name
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                        }
                        Rectangle {
                            visible: source.badge !== ""
                            anchors.verticalCenter: parent.verticalCenter
                            width: badgeText.implicitWidth + 16
                            height: 20
                            radius: 10
                            color: "#2B2148"
                            Text {
                                id: badgeText
                                anchors.centerIn: parent
                                text: source.badge
                                color: "#C9B3FF"
                                font.family: "Inter"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                    Text {
                        width: parent.width
                        text: qsTr("%n update(s) from %1", "", source.items.length).arg(source.origin)
                        color: "#9C96B3"
                        font.family: "Inter"
                        font.pixelSize: 12
                        elide: Text.ElideRight
                    }
                }
                Text {
                    id: toggle
                    anchors.verticalCenter: parent.verticalCenter
                    text: source.expanded ? qsTr("Hide") : qsTr("Show")
                    color: toggleArea.containsMouse ? "#FFFFFF" : "#A57CFF"
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    MouseArea {
                        id: toggleArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: source.expanded = !source.expanded
                    }
                }
            }
            Column {
                width: parent.width
                visible: source.expanded
                spacing: 0
                Repeater {
                    model: source.expanded ? source.items : []
                    Item {
                        required property var modelData
                        width: sourceColumn.width
                        height: 30
                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 34
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.modelData.name
                            color: "#DCD8EA"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: parent.modelData.old + "  →  " + parent.modelData.new
                            color: "#8C86A3"
                            font.family: "JetBrains Mono"
                            font.pixelSize: 12
                        }
                    }
                }
            }
        }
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
            Kirigami.Icon { anchors.centerIn: parent; width: 32; height: 32; source: "system-software-update" }
        }
        Column {
            anchors.left: headerIcon.right
            anchors.leftMargin: 18
            anchors.right: checkButton.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: backend.checking ? qsTr("Checking for updates…")
                      : root.busy ? qsTr("Installing updates…")
                      : root.done && root.updates.length === 0 ? qsTr("Your system is up to date")
                      : root.updates.length > 0 ? qsTr("%n update(s) available", "", root.updates.length)
                      : backend.checkError !== "" ? qsTr("Could not check for updates")
                      : qsTr("Your system is up to date")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: backend.checkError !== "" ? backend.checkError
                      : backend.checkedAt !== "" ? qsTr("Last checked: %1").arg(backend.checkedAt)
                      : qsTr("ChoutesOS is checked every day, Arch every 3 days.")
                color: backend.checkError !== "" ? "#F2B84B" : "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
        ChoutesButton {
            id: checkButton
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Check now")
            iconName: "view-refresh"
            active: !root.busy && !backend.checking
            onActivated: backend.checkNow()
        }
    }

    // Content ----------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: header.bottom
        anchors.bottom: footer.top
        contentHeight: content.height + 48
        clip: true
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Controls.BusyIndicator {
            anchors.centerIn: parent
            running: backend.checking && root.updates.length === 0
            visible: running
        }

        Column {
            id: content
            x: 28
            y: 24
            width: flick.width - 56
            spacing: 14

            // Nothing to install.
            Column {
                width: parent.width
                visible: !backend.checking && !root.busy && root.updates.length === 0 && backend.checkError === ""
                spacing: 10
                topPadding: 40
                Kirigami.Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 64
                    height: 64
                    source: "checkmark"
                    fallback: "dialog-ok"
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: qsTr("All ChoutesOS and Arch packages are up to date.")
                    color: "#DCD8EA"
                    font.family: "Inter"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }
            }

            SourceCard {
                name: qsTr("ChoutesOS updates")
                origin: qsTr("the ChoutesOS package repository")
                badge: qsTr("Recommended")
                iconName: "choutesos"
                items: root.ours
                chosen: root.useOurs
                onChoose: (value) => root.useOurs = value
            }
            SourceCard {
                name: qsTr("Arch updates")
                origin: qsTr("the Arch repositories")
                badge: ""
                iconName: "package-x-generic"
                items: root.arch
                chosen: root.useArch
                onChoose: (value) => root.useArch = value
            }

            Text {
                width: parent.width
                visible: root.updates.length > 0 && root.ours.length > 0 && root.arch.length > 0 && !(root.useOurs && root.useArch)
                text: qsTr("Installing both together is the safest choice: some ChoutesOS updates expect the newest Arch packages.")
                color: "#F2B84B"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                visible: root.updates.length > 0
                text: qsTr("On Btrfs, a snapshot is saved before and after the update, so it can be undone with Btrfs Assistant. Flatpak applications are updated in Bazaar.")
                color: "#6E6886"
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }

            // Progress of the installation.
            Rectangle {
                width: parent.width
                visible: root.busy || backend.taskLog !== ""
                height: logText.implicitHeight + 28
                radius: 12
                color: "#100E18"
                border.width: 1
                border.color: "#2A2540"
                Text {
                    id: logText
                    x: 14
                    y: 14
                    width: parent.width - 28
                    text: backend.taskLog === "" ? backend.taskStatus : backend.taskLog
                    color: "#B4AFC8"
                    font.family: "JetBrains Mono"
                    font.pixelSize: 11
                    wrapMode: Text.WrapAnywhere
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
        color: "#1A1726"
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: "#2E2843" }

        ChoutesCheck {
            id: snooze
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            visible: root.updates.length > 0 && !root.busy && backend.taskResult === ""
            label: qsTr("Remind me again in 7 days")
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.right: buttons.left
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            visible: !snooze.visible && backend.taskResult !== ""
            text: backend.taskResult.replace(/^(ok|error): /, "")
                  + (root.done && backend.restartNeeded ? " " + qsTr("Restart the computer to finish.") : "")
            color: root.done ? "#43C57A" : "#F2B84B"
            font.family: "Inter"
            font.pixelSize: 13
            wrapMode: Text.WordWrap
            maximumLineCount: 2
            elide: Text.ElideRight
        }
        Row {
            id: buttons
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            ChoutesButton {
                visible: root.done && backend.restartNeeded && !root.busy
                label: qsTr("Restart Now")
                iconName: "system-reboot"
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
                label: qsTr("Update Now")
                iconName: "system-software-update"
                active: root.canUpdate
                onActivated: backend.updateNow(root.useOurs, root.useArch)
            }
        }
    }
}
