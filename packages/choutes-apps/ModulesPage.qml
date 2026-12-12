/*
    A Settings category (pack 321, in the ChoutesOS 27 design): the title ("System", or
    "System > Storage" for a page inside a category, with a back arrow) and one row per setting: icon, name,
    one line about it, and an arrow. A row opens a ChoutesOS page ("page:"), runs a ChoutesOS action
    ("action:", e.g. the taskbar style), opens an application ("app:") or a KDE settings module in its own
    window. Only the modules installed on this computer are listed.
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
    property string opened: ""
    property string failed: ""

    Timer {
        id: openedTimer
        interval: 2500
        onTriggered: { root.opened = ""; root.failed = ""; }
    }
    function activate(m) {
        if (m.id.indexOf("page:") === 0) {
            settingsHost.show(m.id.substr(5));
            return;
        }
        if (m.id.indexOf("action:") === 0 ? backend.runAction(m.id) : backend.openModule(m.id)) {
            root.opened = m.id;
            root.failed = "";
        } else {
            root.failed = m.id;
            root.opened = "";
        }
        openedTimer.restart();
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
            x: 32
            y: 26
            width: Math.min(flick.width - 64, 900)
            spacing: 6

            Row {
                spacing: 10
                height: 40
                Rectangle {
                    visible: root.parentGroup !== null
                    anchors.verticalCenter: parent.verticalCenter
                    width: 28
                    height: 28
                    radius: 4
                    color: backMouse.containsMouse ? theme.c.surfaceHover : "transparent"
                    ChoutesGlyph {
                        anchors.centerIn: parent
                        name: "close"
                        visible: false
                    }
                    Text {
                        anchors.centerIn: parent
                        text: "←"
                        color: theme.c.text
                        font.pixelSize: 18
                    }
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
                    text: root.parentGroup ? root.parentGroup.title : ""
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 24
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsHost.show(root.group.parent)
                    }
                }
                Text {
                    visible: root.parentGroup !== null
                    anchors.verticalCenter: parent.verticalCenter
                    text: "›"
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 24
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.group.title
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 24
                    font.weight: Font.DemiBold
                }
            }
            Text {
                width: parent.width
                visible: (root.group.text || "") !== ""
                bottomPadding: 10
                text: root.group.text || ""
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }

            Repeater {
                model: root.modules
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    width: content.width
                    height: 58
                    radius: 4
                    color: rowMouse.pressed ? theme.c.raised : (rowMouse.containsMouse ? theme.c.surfaceHover : theme.c.surface)
                    activeFocusOnTab: true
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.title
                    Keys.onReturnPressed: root.activate(modelData)
                    Keys.onSpacePressed: root.activate(modelData)

                    Kirigami.Icon {
                        id: icon
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: 20
                        height: 20
                        source: row.modelData.icon || "preferences-system"
                    }
                    Column {
                        anchors.left: icon.right
                        anchors.leftMargin: 16
                        anchors.right: state.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            width: parent.width
                            text: row.modelData.title
                            elide: Text.ElideRight
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                        Text {
                            width: parent.width
                            text: row.modelData.text || ""
                            elide: Text.ElideRight
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 11
                        }
                    }
                    Text {
                        id: state
                        anchors.right: parent.right
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.opened === row.modelData.id ? qsTr("Opened")
                            : root.failed === row.modelData.id ? qsTr("Could not be opened")
                            : (row.modelData.id.indexOf("page:") === 0 || row.modelData.id.indexOf("kcm") === 0 ? "›" : "↗")
                        color: root.failed === row.modelData.id ? theme.c.dangerText
                             : root.opened === row.modelData.id ? theme.c.successText : theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: root.opened === row.modelData.id || root.failed === row.modelData.id ? 12 : 18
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
}
