/*
    Settings > Home (pack 321, in the ChoutesOS 27 design): the local user, "Find a setting", the
    state of ChoutesOS Update, the categories as cards, "Your device" and "Make it yours" (dark or light theme).
    Every value is read from the system when the page opens (backend.overviewInfo). No account card: ChoutesOS
    has no online account (directive §39.3).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: root
    anchors.fill: parent
    color: theme.c.bg

    readonly property var info: JSON.parse(backend.overviewInfo || "{}")
    readonly property var user: JSON.parse(backend.settingsUser || "{}")
    readonly property var groups: JSON.parse(backend.settingsGroups)
    readonly property var cards: {
        var out = [];
        for (var i = 0; i < root.groups.length; i++) {
            var g = root.groups[i];
            if (!g.hidden && g.key !== "overview" && g.key !== "updates")
                out.push(g);
        }
        return out;
    }
    property string query: ""
    property string themeDone: ""

    Component.onCompleted: backend.refreshOverview()

    function initials(name) {
        var parts = String(name || "").trim().split(/\s+/);
        if (parts.length === 0 || parts[0] === "")
            return "U";
        return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
    }
    function storageShare() {
        var m = String(root.info.storage || "").match(/([\d.]+)\s*(GB|TB) used of ([\d.]+)\s*(GB|TB)/);
        if (!m)
            return 0;
        var used = parseFloat(m[1]) * (m[2] === "TB" ? 1000 : 1);
        var total = parseFloat(m[3]) * (m[4] === "TB" ? 1000 : 1);
        return total > 0 ? Math.min(1, used / total) : 0;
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
            x: Math.max(32, (flick.width - width) / 2)
            y: 28
            width: Math.min(flick.width - 64, 920)
            spacing: 18

            // The user and the update state.
            Item {
                width: parent.width
                height: 64
                Row {
                    spacing: 14
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                        width: 56
                        height: 56
                        radius: 28
                        color: theme.c.accent
                        clip: true
                        Text {
                            anchors.centerIn: parent
                            visible: !face.visible
                            text: root.initials(root.user.name)
                            color: "#FFFFFF"
                            font.family: "Poppins"
                            font.pixelSize: 20
                            font.weight: Font.DemiBold
                        }
                        Image {
                            id: face
                            anchors.fill: parent
                            visible: status === Image.Ready
                            source: root.user.face || ""
                            fillMode: Image.PreserveAspectCrop
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Text {
                            text: root.user.name || qsTr("User")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }
                        Row {
                            spacing: 6
                            Text {
                                text: (root.user.admin ? qsTr("Administrator") : qsTr("Standard user")) + " ·"
                                color: theme.c.textFaint
                                font.family: "Inter"
                                font.pixelSize: 12
                            }
                            Text {
                                text: qsTr("Manage your local account")
                                color: theme.c.accentText
                                font.family: "Inter"
                                font.pixelSize: 12
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: settingsHost.show("accounts")
                                }
                            }
                        }
                    }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 290
                    height: 60
                    radius: 12
                    color: updMouse.containsMouse ? theme.c.surfaceHover : theme.c.surface
                    ChoutesGlyph {
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        name: "refresh"
                        size: 22
                        color: theme.c.accentText
                    }
                    Column {
                        x: 48
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 60
                        Text {
                            text: qsTr("ChoutesOS Update")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.info.updates > 0 ? qsTr("%n update(s) ready to install", "", root.info.updates)
                                : (root.info.checked ? qsTr("Up to date · checked %1").arg(root.info.checked) : qsTr("Not checked for updates yet"))
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 11
                        }
                    }
                    MouseArea {
                        id: updMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: settingsHost.show("updates")
                    }
                }
            }

            // The categories.
            Grid {
                id: grid
                width: parent.width
                columns: width > 820 ? 4 : 3
                spacing: 8
                Repeater {
                    model: root.cards
                    delegate: Rectangle {
                        id: card
                        required property var modelData
                        width: (grid.width - grid.spacing * (grid.columns - 1)) / grid.columns
                        height: 62
                        radius: 12
                        color: cardMouse.containsMouse ? theme.c.surfaceHover : theme.c.surface
                        Rectangle {
                            id: cardIcon
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 26
                            height: 26
                            radius: 5
                            color: theme.c.accent
                            ChoutesGlyph {
                                anchors.centerIn: parent
                                name: card.modelData.glyph
                                size: 15
                                lineWidth: 2.2
                                color: "#FFFFFF"
                            }
                        }
                        Column {
                            anchors.left: cardIcon.right
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text {
                                width: parent.width
                                text: card.modelData.title
                                elide: Text.ElideRight
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            Text {
                                width: parent.width
                                text: card.modelData.text || ""
                                elide: Text.ElideRight
                                color: theme.c.textFaint
                                font.family: "Inter"
                                font.pixelSize: 11
                            }
                        }
                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: settingsHost.show(card.modelData.key)
                        }
                    }
                }
            }

            Row {
                width: parent.width
                spacing: 12

                // Your device.
                Rectangle {
                    width: (parent.width - parent.spacing) / 2
                    height: 196
                    radius: 12
                    color: theme.c.surface
                    Column {
                        x: 16
                        y: 14
                        width: parent.width - 32
                        spacing: 8
                        Text { text: qsTr("Your device"); color: theme.c.text; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
                        Text {
                            width: parent.width
                            text: root.info.model || root.info.hostname || ""
                            elide: Text.ElideRight
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                        Text {
                            width: parent.width
                            text: [root.info.cpu || "", root.info.memory || ""].filter(function(s) { return s !== ""; }).join(" · ")
                            elide: Text.ElideRight
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                        Text {
                            width: parent.width
                            text: (root.info.name || "ChoutesOS") + " " + (root.info.version || "") + " · " + (root.info.kernelName || "")
                            elide: Text.ElideRight
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                        Rectangle {
                            width: parent.width
                            height: 6
                            radius: 3
                            color: theme.c.track
                            Rectangle {
                                width: parent.width * root.storageShare()
                                height: parent.height
                                radius: 3
                                color: theme.c.accent
                            }
                        }
                        Text { text: root.info.storage || ""; color: theme.c.textFaint; font.family: "Inter"; font.pixelSize: 11 }
                        Text {
                            text: qsTr("View details")
                            color: theme.c.accentText
                            font.family: "Inter"
                            font.pixelSize: 12
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: settingsHost.show("about") }
                        }
                    }
                }

                // Make it yours: the theme, at once.
                Rectangle {
                    width: (parent.width - parent.spacing) / 2
                    height: 196
                    radius: 12
                    color: theme.c.surface
                    Text { x: 16; y: 14; text: qsTr("Make it yours"); color: theme.c.text; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
                    Row {
                        x: 16
                        y: 44
                        spacing: 12
                        Repeater {
                            model: [{ "id": "action:theme-dark", "label": qsTr("ChoutesOS Night"), "light": false },
                                    { "id": "action:theme-light", "label": qsTr("ChoutesOS Day"), "light": true }]
                            delegate: Column {
                                required property var modelData
                                spacing: 6
                                Rectangle {
                                    width: 120
                                    height: 76
                                    radius: 10
                                    color: modelData.light ? "#ECEAF2" : "#14131A"
                                    border.width: 2
                                    border.color: root.themeDone === modelData.id || (themeMouse.containsMouse) ? theme.c.accent : theme.c.border
                                    Rectangle {
                                        x: 22; y: 12; width: 76; height: 40; radius: 2
                                        color: modelData.light ? "#FFFFFF" : "#2A2930"
                                    }
                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 2
                                        x: 2
                                        width: parent.width - 4
                                        height: 9
                                        color: modelData.light ? "#F7F6FA" : "#1F1E25"
                                        Rectangle { anchors.centerIn: parent; width: 30; height: 5; radius: 2; color: "#8B5CF6" }
                                    }
                                    MouseArea {
                                        id: themeMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: if (backend.runAction(modelData.id)) root.themeDone = modelData.id
                                    }
                                }
                                Text { text: modelData.label; color: theme.c.text; font.family: "Inter"; font.pixelSize: 12 }
                            }
                        }
                    }
                    Text {
                        x: 16
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 14
                        text: qsTr("Browse colours and backgrounds")
                        color: theme.c.accentText
                        font.family: "Inter"
                        font.pixelSize: 12
                        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: settingsHost.show("personalization") }
                    }
                }
            }
        }
    }
}
