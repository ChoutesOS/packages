/*
    ChoutesOS Settings: one control centre for the whole system (directive v12, §30.8 and §35.4).
    The sidebar holds every category; the pages of Hardware and Drivers, Kernel, Restore Points,
    Maintenance, Diagnostics, Windows Apps and System Updates are the ChoutesOS tools themselves
    (each with its own helper and password rules, unchanged); the categories that KDE Plasma
    provides list their real KDE settings modules, and only the modules installed on this computer.
    The pages are made by the program (settingsHost) into the area on the right.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 1200
    height: 800
    minimumWidth: 960
    minimumHeight: 620
    visible: true
    color: theme.c.bg
    title: qsTr("Settings")

    ChoutesBackdrop { }

    readonly property var groups: JSON.parse(backend.settingsGroups)
    property string query: ""
    readonly property string current: settingsHost.current

    // A category matches the search by its name, its words, and the names of its modules.
    function matches(group) {
        var q = root.query.trim().toLowerCase();
        if (q === "")
            return true;
        if (group.title.toLowerCase().indexOf(q) >= 0 || (group.keywords || "").toLowerCase().indexOf(q) >= 0)
            return true;
        var mods = group.modules || [];
        for (var i = 0; i < mods.length; i++)
            if (mods[i].title.toLowerCase().indexOf(q) >= 0 || mods[i].text.toLowerCase().indexOf(q) >= 0)
                return true;
        return false;
    }
    function firstMatch() {
        for (var i = 0; i < root.groups.length; i++)
            if (root.matches(root.groups[i]))
                return root.groups[i].key;
        return "";
    }

    Component.onCompleted: Qt.callLater(function() { settingsHost.show(backend.startPage); })

    Shortcut {
        sequences: [StandardKey.Find]
        onActivated: search.forceActiveFocus()
    }
    Shortcut {
        sequence: "Ctrl+Q"
        onActivated: Qt.quit()
    }

    Rectangle {
        id: sidebar
        width: 272
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: theme.c.sidebar

        Rectangle {
            anchors.right: parent.right
            width: 1
            height: parent.height
            color: theme.c.divider
        }

        Column {
            id: head
            x: 18
            y: 22
            width: parent.width - 36
            spacing: 16

            Row {
                spacing: 12
                ChoutesIconTile {
                    glyph: "settings"
                    tone: "accent"
                    size: 40
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text {
                        text: qsTr("Settings")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 20
                        font.weight: Font.Bold
                    }
                    Text {
                        text: "ChoutesOS"
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
            }

            Rectangle {
                width: parent.width
                height: 40
                radius: 12
                color: theme.c.surface
                border.width: 1
                border.color: search.activeFocus ? theme.c.accent : theme.c.border
                ChoutesGlyph {
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    name: "search"
                    size: 16
                    color: theme.c.textFaint
                }
                Controls.TextField {
                    id: search
                    objectName: "settingsSearch"
                    anchors.fill: parent
                    leftPadding: 36
                    rightPadding: 10
                    placeholderText: qsTr("Search settings")
                    placeholderTextColor: theme.c.textFaint
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 14
                    background: Item { }
                    onTextChanged: root.query = text
                    onAccepted: {
                        var key = root.firstMatch();
                        if (key !== "")
                            settingsHost.show(key);
                    }
                    Keys.onEscapePressed: text = ""
                }
            }
        }

        Flickable {
            id: nav
            anchors.top: head.bottom
            anchors.topMargin: 14
            anchors.bottom: parent.bottom
            width: parent.width
            contentHeight: navColumn.height + 24
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar { }

            Column {
                id: navColumn
                x: 12
                width: nav.width - 24
                spacing: 2

                Repeater {
                    model: root.groups
                    delegate: Column {
                        id: entry
                        required property var modelData
                        required property int index
                        readonly property bool shown: root.matches(modelData)
                        readonly property bool newSection: index === 0 || root.groups[index - 1].section !== modelData.section
                        width: navColumn.width
                        visible: shown
                        spacing: 2

                        Text {
                            visible: entry.newSection && root.query === ""
                            topPadding: entry.index === 0 ? 0 : 14
                            bottomPadding: 6
                            leftPadding: 10
                            text: entry.modelData.section
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            font.capitalization: Font.AllUppercase
                            font.letterSpacing: 0.8
                        }

                        Rectangle {
                            id: item
                            readonly property bool active: root.current === entry.modelData.key
                            width: parent.width
                            height: 40
                            radius: 12
                            color: active ? theme.c.accentSoft : itemMouse.containsMouse ? theme.c.surfaceHover : "transparent"
                            border.width: active ? 1 : 0
                            border.color: theme.c.accentSoftBorder
                            activeFocusOnTab: true
                            Accessible.role: Accessible.PageTab
                            Accessible.name: entry.modelData.title
                            Keys.onReturnPressed: settingsHost.show(entry.modelData.key)
                            Keys.onSpacePressed: settingsHost.show(entry.modelData.key)

                            Rectangle {
                                visible: item.active
                                x: 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: 3
                                height: 18
                                radius: 2
                                color: theme.c.accent
                            }
                            ChoutesGlyph {
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                name: entry.modelData.glyph
                                size: 18
                                color: item.active ? theme.c.accentText : theme.c.textMuted
                            }
                            Text {
                                x: 44
                                width: parent.width - 54
                                anchors.verticalCenter: parent.verticalCenter
                                text: entry.modelData.title
                                elide: Text.ElideRight
                                color: item.active ? theme.c.text : theme.c.textMuted
                                font.family: "Inter"
                                font.pixelSize: 14
                                font.weight: item.active ? Font.DemiBold : Font.Normal
                            }
                            Rectangle {
                                anchors.fill: parent
                                radius: parent.radius
                                color: "transparent"
                                border.width: item.activeFocus ? 2 : 0
                                border.color: theme.c.accent
                            }
                            MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: settingsHost.show(entry.modelData.key)
                            }
                        }
                    }
                }

                Text {
                    visible: root.query !== "" && root.firstMatch() === ""
                    width: parent.width
                    topPadding: 12
                    leftPadding: 10
                    text: qsTr("Nothing matches “%1”.").arg(root.query)
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }
        }
    }

    // The pages are put here by the program.
    Item {
        id: pageHost
        objectName: "pageHost"
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        clip: true
    }
}
