/*
    A Settings category that KDE Plasma provides (Display, Sound, Network, ...): its title, what it
    is for, and its real KDE settings modules. Only the modules installed on this computer are
    listed (the program asks kcmshell6); each one opens in its own KDE settings window.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: root
    anchors.fill: parent
    color: theme.c.bg

    property string groupKey: ""
    readonly property var group: {
        var all = JSON.parse(backend.settingsGroups);
        for (var i = 0; i < all.length; i++)
            if (all[i].key === root.groupKey)
                return all[i];
        return ({ "title": "", "text": "", "glyph": "settings", "modules": [] });
    }
    readonly property var modules: group.modules || []
    property string opened: ""

    Timer {
        id: openedTimer
        interval: 2500
        onTriggered: root.opened = ""
    }

    Flickable {
        id: flick
        objectName: "page"
        anchors.fill: parent
        contentHeight: content.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 40
            y: 36
            width: Math.min(flick.width - 80, 860)
            spacing: 22

            Row {
                spacing: 16
                ChoutesIconTile {
                    glyph: root.group.glyph
                    tone: "accent"
                    size: 56
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text {
                        text: root.group.title
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 28
                        font.weight: Font.Bold
                    }
                    Text {
                        width: content.width - 80
                        text: root.group.text
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: list.height
                radius: 18
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                visible: root.modules.length > 0

                Column {
                    id: list
                    width: parent.width
                    Repeater {
                        model: root.modules
                        delegate: Rectangle {
                            id: row
                            required property var modelData
                            required property int index
                            width: list.width
                            height: Math.max(68, texts.implicitHeight + 28)
                            radius: 18
                            color: rowMouse.containsMouse ? theme.c.surfaceHover : "transparent"
                            activeFocusOnTab: true
                            Accessible.role: Accessible.Button
                            Accessible.name: modelData.title
                            Keys.onReturnPressed: rowMouse.clicked(null)
                            Keys.onSpacePressed: rowMouse.clicked(null)

                            Rectangle {
                                visible: row.index > 0
                                x: 20
                                width: parent.width - 40
                                height: 1
                                color: theme.c.divider
                            }
                            ChoutesIconTile {
                                id: tile
                                x: 18
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: row.modelData.icon
                                fallback: "preferences-system"
                                size: 40
                            }
                            Column {
                                id: texts
                                x: 74
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 74 - 150
                                spacing: 3
                                Text {
                                    width: parent.width
                                    text: row.modelData.title
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 15
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: row.modelData.text
                                    color: theme.c.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 13
                                    wrapMode: Text.WordWrap
                                }
                            }
                            Text {
                                anchors.right: chevron.left
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                visible: root.opened === row.modelData.id
                                text: qsTr("Opening…")
                                color: theme.c.accentText
                                font.family: "Inter"
                                font.pixelSize: 12
                            }
                            ChoutesGlyph {
                                id: chevron
                                anchors.right: parent.right
                                anchors.rightMargin: 20
                                anchors.verticalCenter: parent.verticalCenter
                                name: "chevronRight"
                                size: 18
                                color: theme.c.textFaint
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
                                onClicked: {
                                    if (backend.openModule(row.modelData.id)) {
                                        root.opened = row.modelData.id;
                                        openedTimer.restart();
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Nothing of this category is installed (for example no Bluetooth parts on a desktop).
            Rectangle {
                width: parent.width
                visible: root.modules.length === 0
                height: emptyText.implicitHeight + 40
                radius: 18
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Text {
                    id: emptyText
                    x: 20
                    y: 20
                    width: parent.width - 40
                    text: qsTr("The settings of this category are not installed on this computer.")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 14
                    wrapMode: Text.WordWrap
                }
            }

            Text {
                width: parent.width
                text: qsTr("These settings come from KDE Plasma, the desktop technology of ChoutesOS; each one opens in its own window.")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }
}
