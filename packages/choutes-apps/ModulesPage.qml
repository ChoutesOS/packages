/*
    A Settings category (pack 324, ChoutesOS 27 design of choutes.com): the title ("System", or "System › Storage"
    for a page inside a category) and one card per setting: icon tile, name, one line about it, and an arrow.
    A card opens, inside this window:
      - a KDE settings module (Display, Sound, Bluetooth, Network, ...): shown here with Apply, Reset and Defaults,
        exactly as KDE's System Settings does (KcmPage.qml, org.choutes.kcmhost);
      - a ChoutesOS page ("page:", Drivers, Kernel, Storage, ...);
    or runs a ChoutesOS action ("action:", the taskbar style) or opens an application ("app:", Disks).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Rectangle {
    id: root
    anchors.fill: parent
    color: theme.c.bg

    property string groupKey: ""
    readonly property var all: JSON.parse(backend.settingsGroups)
    function find(key) {
        for (var i = 0; i < root.all.length; i++)
            if (root.all[i].key === key)
                return root.all[i];
        return null;
    }
    readonly property var group: find(root.groupKey) || ({ "title": "", "text": "", "glyph": "settings", "modules": [] })
    readonly property var parentGroup: group.parent ? find(group.parent) : null
    readonly property var modules: group.modules || []
    // The KDE settings module shown in this page ("" = the list).
    property string module: ""
    property string moduleTitle: ""
    property string moduleIcon: ""
    property string message: ""
    property bool messageBad: false

    onVisibleChanged: if (!visible) root.module = ""
    Timer {
        id: messageTimer
        interval: 3000
        onTriggered: root.message = ""
    }
    function say(text, bad) {
        root.message = text;
        root.messageBad = bad;
        messageTimer.restart();
    }
    function isKcm(id) {
        return id.indexOf("page:") !== 0 && id.indexOf("action:") !== 0 && id.indexOf("app:") !== 0;
    }
    function activate(m) {
        if (m.id.indexOf("page:") === 0) {
            settingsHost.show(m.id.substr(5));
        } else if (m.id.indexOf("action:") === 0) {
            if (backend.runAction(m.id))
                root.say(qsTr("%1: done").arg(m.title), false);
            else
                root.say(qsTr("%1 could not be changed").arg(m.title), true);
        } else if (m.id.indexOf("app:") === 0) {
            if (backend.openModule(m.id))
                root.say(qsTr("%1 opened").arg(m.title), false);
            else
                root.say(qsTr("%1 is not installed").arg(m.title), true);
        } else {
            root.moduleTitle = m.title;
            root.moduleIcon = m.icon || "";
            root.module = m.id;
        }
    }

    // ---- the list of the category ------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"
        visible: root.module === ""
        anchors.fill: parent
        contentHeight: content.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: Math.max(32, (flick.width - width) / 2)
            y: 30
            width: Math.min(flick.width - 64, 920)
            spacing: 8

            Row {
                spacing: 8
                height: 44
                Rectangle {
                    visible: root.parentGroup !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: 10
                    color: backMouse.containsMouse ? theme.c.surfaceHover : "transparent"
                    Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: "go-previous"; color: theme.c.text; isMask: true }
                    MouseArea {
                        id: backMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsHost.show(root.group.parent)
                    }
                }
                Text {
                    visible: root.parentGroup !== null
                    anchors.verticalCenter: parent.verticalCenter
                    text: (root.parentGroup ? root.parentGroup.title : "") + "  ›"
                    color: theme.c.textMuted
                    font.family: "Poppins"
                    font.pixelSize: 26
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsHost.show(root.group.parent)
                    }
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.group.title
                    color: theme.c.text
                    font.family: "Poppins"
                    font.pixelSize: 26
                    font.weight: Font.DemiBold
                }
            }
            Text {
                width: parent.width
                visible: (root.group.text || "") !== ""
                bottomPadding: 14
                text: root.group.text || ""
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 14
                wrapMode: Text.WordWrap
            }

            // Network & internet: the connection in use, as the first card (pack 326).
            Rectangle {
                id: netCard
                visible: root.groupKey === "network"
                width: content.width
                height: visible ? 96 : 0
                radius: 16
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                property var net: ({})
                function refresh() {
                    try { netCard.net = JSON.parse(backend.networkStatus()); } catch (e) { netCard.net = {}; }
                }
                Timer { interval: 5000; repeat: true; running: netCard.visible && root.visible; triggeredOnStart: true; onTriggered: netCard.refresh() }
                Rectangle {
                    id: netIcon
                    x: 20
                    anchors.verticalCenter: parent.verticalCenter
                    width: 56
                    height: 56
                    radius: 28
                    color: netCard.net.state === "connected" ? theme.c.accent : theme.c.surfaceHover
                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 26
                        height: 26
                        source: netCard.net.type === "wifi" ? "network-wireless" : netCard.net.state === "connected" ? "network-wired" : "network-disconnect"
                        color: "#FFFFFF"
                        isMask: true
                    }
                }
                Column {
                    anchors.left: netIcon.right
                    anchors.leftMargin: 18
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Text {
                        width: parent.width
                        text: netCard.net.state === "connected" ? (netCard.net.name || qsTr("Connected")) : qsTr("Not connected")
                        elide: Text.ElideRight
                        color: theme.c.text
                        font.family: "Poppins"
                        font.pixelSize: 18
                        font.weight: Font.DemiBold
                    }
                    Text {
                        width: parent.width
                        text: netCard.net.state === "connected"
                              ? qsTr("Connected") + (netCard.net.type === "wifi" ? "  ·  Wi-Fi" : "  ·  Ethernet") + (netCard.net.ip ? "  ·  IPv4 " + netCard.net.ip : "")
                              : qsTr("Plug in a cable or choose a Wi-Fi network from the network icon on the taskbar.")
                        elide: Text.ElideRight
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                }
            }

            Repeater {
                model: root.modules
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: content.width
                    height: 66
                    radius: 14
                    color: rowMouse.pressed ? theme.c.raised : (rowMouse.containsMouse ? theme.c.surfaceHover : theme.c.surface)
                    border.width: 1
                    border.color: rowMouse.containsMouse ? theme.c.borderStrong : theme.c.border
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.title
                    Keys.onReturnPressed: root.activate(modelData)
                    Keys.onSpacePressed: root.activate(modelData)
                    Behavior on color { ColorAnimation { duration: 120 } }

                    Rectangle {
                        id: tile
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: 38
                        height: 38
                        radius: 10
                        color: theme.c.accentSoft
                        border.width: 1
                        border.color: theme.c.accentSoftBorder
                        Kirigami.Icon {
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            source: row.modelData.icon || "preferences-system"
                        }
                    }
                    Column {
                        anchors.left: tile.right
                        anchors.leftMargin: 16
                        anchors.right: chevron.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Text {
                            width: parent.width
                            text: row.modelData.title
                            elide: Text.ElideRight
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.Medium
                        }
                        Text {
                            width: parent.width
                            text: row.modelData.text || ""
                            elide: Text.ElideRight
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                    }
                    Kirigami.Icon {
                        id: chevron
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        source: row.modelData.id.indexOf("app:") === 0 ? "window-new" : "go-next"
                        color: theme.c.textFaint
                        isMask: true
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: parent.radius
                        color: "transparent"
                        border.width: row.activeFocus ? 2 : 0
                        border.color: theme.c.accent
                    }
                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.activate(row.modelData)
                    }
                }
            }

            Text {
                visible: root.modules.length === 0
                topPadding: 10
                text: qsTr("Nothing to set here on this computer.")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 13
            }
        }
    }

    // ---- a KDE settings module, inside this window -------------------------------------------------------------
    Loader {
        id: modulePage
        anchors.fill: parent
        active: root.module !== ""
        source: "KcmPage.qml"
        onStatusChanged: {
            // Without the module host (an older installation), the module opens in its own window as before.
            if (status === Loader.Error) {
                var id = root.module;
                root.module = "";
                if (backend.openModule(id))
                    root.say(qsTr("Opened in its own window"), false);
            }
        }
        onLoaded: {
            item.module = root.module;
            item.title = root.moduleTitle;
            item.icon = root.moduleIcon;
            item.categoryTitle = root.group.title;
        }
        Connections {
            target: modulePage.item
            ignoreUnknownSignals: true
            function onClosed() { root.module = ""; }
        }
    }

    // ---- a short message (an action was done, or could not be) ------------------------------------------------
    Rectangle {
        visible: root.message !== ""
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        width: messageText.implicitWidth + 36
        height: 40
        radius: 12
        color: root.messageBad ? theme.c.dangerSoft : theme.c.raised
        border.width: 1
        border.color: root.messageBad ? theme.c.dangerBorder : theme.c.borderStrong
        Text {
            id: messageText
            anchors.centerIn: parent
            text: root.message
            color: root.messageBad ? theme.c.dangerText : theme.c.text
            font.family: "Inter"
            font.pixelSize: 13
        }
    }
}
