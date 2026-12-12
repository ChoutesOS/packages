/*
    ChoutesOS Settings (pack 321, in the ChoutesOS 27 design). Left column: the local user (picture
    or initial, name, Administrator or Standard user), "Find a setting", and the categories with small purple
    icons: Home, System, Bluetooth & devices, Network & internet, Personalization, Apps, Accounts,
    Time & language, Gaming, Accessibility, Privacy & security, ChoutesOS Update. The pages are made by the
    program (settingsHost) into the area on the right; the ChoutesOS tools (Drivers, Kernel, Recovery, ...)
    are pages inside their category. No online account anywhere (directive §39).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 1180
    height: 780
    minimumWidth: 900
    minimumHeight: 600
    visible: true
    color: theme.c.bg
    title: qsTr("Settings")

    readonly property var groups: JSON.parse(backend.settingsGroups)
    readonly property var user: JSON.parse(backend.settingsUser || "{}")
    property string query: ""
    readonly property string current: settingsHost.current
    // The category that is lit in the left column (a tool page lights its category).
    readonly property string currentNav: {
        for (var i = 0; i < root.groups.length; i++)
            if (root.groups[i].key === root.current)
                return root.groups[i].parent || root.current;
        return root.current;
    }

    // Search: every category and every row of every category, by name, words and description.
    readonly property var results: {
        var q = root.query.trim().toLowerCase();
        var out = [];
        if (q === "")
            return out;
        for (var i = 0; i < root.groups.length; i++) {
            var g = root.groups[i];
            if (!g.hidden && (g.title.toLowerCase().indexOf(q) >= 0 || (g.keywords || "").toLowerCase().indexOf(q) >= 0))
                out.push({ "title": g.title, "where": qsTr("Settings"), "key": g.key, "id": "" });
            var mods = g.modules || [];
            for (var j = 0; j < mods.length; j++)
                if (mods[j].title.toLowerCase().indexOf(q) >= 0 || (mods[j].text || "").toLowerCase().indexOf(q) >= 0)
                    out.push({ "title": mods[j].title, "where": g.title, "key": g.key, "id": mods[j].id });
        }
        return out.slice(0, 9);
    }
    function openResult(r) {
        root.query = "";
        search.text = "";
        if (r.id.indexOf("page:") === 0)
            settingsHost.show(r.id.substr(5));
        else
            settingsHost.show(r.key);
    }
    function initials(name) {
        var parts = String(name || "").trim().split(/\s+/);
        if (parts.length === 0 || parts[0] === "")
            return "U";
        return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
    }

    Component.onCompleted: settingsHost.show(backend.startPage)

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
        width: 260
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: theme.c.sidebar

        // The local user.
        Row {
            id: userRow
            x: 16
            y: 18
            spacing: 12
            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: theme.c.accent
                clip: true
                Text {
                    anchors.centerIn: parent
                    visible: !face.visible
                    text: root.initials(root.user.name)
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                Image {
                    id: face
                    anchors.fill: parent
                    visible: status === Image.Ready
                    source: root.user.face || ""
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 80
                    sourceSize.height: 80
                }
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 1
                Text {
                    width: sidebar.width - 90
                    text: root.user.name || qsTr("User")
                    elide: Text.ElideRight
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }
                Text {
                    text: root.user.admin ? qsTr("Administrator") : qsTr("Standard user")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 11
                }
            }
        }

        // Find a setting.
        Rectangle {
            id: searchBox
            x: 16
            anchors.top: userRow.bottom
            anchors.topMargin: 16
            width: parent.width - 32
            height: 32
            radius: 10
            color: theme.c.surface
            border.width: 1
            border.color: search.activeFocus ? theme.c.accent : theme.c.border
            ChoutesGlyph {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 14
                color: theme.c.textFaint
            }
            Controls.TextField {
                id: search
                objectName: "settingsSearch"
                anchors.fill: parent
                leftPadding: 32
                rightPadding: 8
                placeholderText: qsTr("Find a setting")
                placeholderTextColor: theme.c.textFaint
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 13
                background: Item { }
                onTextChanged: root.query = text
                onAccepted: if (root.results.length > 0) root.openResult(root.results[0])
                Keys.onEscapePressed: text = ""
            }
        }

        Flickable {
            id: nav
            anchors.top: searchBox.bottom
            anchors.topMargin: 14
            anchors.bottom: parent.bottom
            width: parent.width
            contentHeight: navColumn.height + 20
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar { }

            Column {
                id: navColumn
                x: 8
                width: nav.width - 16
                spacing: 2

                Repeater {
                    model: root.groups
                    delegate: Rectangle {
                        id: item
                        required property var modelData
                        readonly property bool active: root.currentNav === modelData.key
                        visible: !modelData.hidden
                        width: navColumn.width
                        height: visible ? 36 : 0
                        radius: 10
                        color: active ? theme.c.surfaceHover : (itemMouse.containsMouse ? theme.c.surfaceAlt : "transparent")
                        activeFocusOnTab: visible
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.title
                        Keys.onReturnPressed: settingsHost.show(modelData.key)
                        Keys.onSpacePressed: settingsHost.show(modelData.key)

                        Rectangle {
                            visible: item.active
                            x: 0
                            anchors.verticalCenter: parent.verticalCenter
                            width: 3
                            height: 16
                            radius: 2
                            color: theme.c.accent
                        }
                        Rectangle {
                            id: iconBox
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: 10
                            color: theme.c.accent
                            ChoutesGlyph {
                                anchors.centerIn: parent
                                name: item.modelData.glyph
                                size: 13
                                lineWidth: 2.2
                                color: "#FFFFFF"
                            }
                        }
                        Text {
                            anchors.left: iconBox.right
                            anchors.leftMargin: 12
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: item.modelData.title
                            elide: Text.ElideRight
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 13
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
                            onClicked: settingsHost.show(item.modelData.key)
                        }
                    }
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

    // Search results, over the page, under the search field.
    Rectangle {
        visible: root.query.trim() !== ""
        x: searchBox.x
        y: searchBox.y + searchBox.height + 4
        width: 420
        height: Math.min(resultsColumn.implicitHeight + 12, 380)
        radius: 12
        color: theme.c.raised
        border.width: 1
        border.color: theme.c.borderStrong
        z: 20
        Column {
            id: resultsColumn
            x: 6
            y: 6
            width: parent.width - 12
            Repeater {
                model: root.results
                delegate: Rectangle {
                    required property var modelData
                    width: resultsColumn.width
                    height: 40
                    radius: 10
                    color: resultMouse.containsMouse ? theme.c.surfaceHover : "transparent"
                    Column {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        Text { text: modelData.title; color: theme.c.text; font.family: "Inter"; font.pixelSize: 13 }
                        Text { text: modelData.where; color: theme.c.textFaint; font.family: "Inter"; font.pixelSize: 11 }
                    }
                    MouseArea {
                        id: resultMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.openResult(modelData)
                    }
                }
            }
            Text {
                visible: root.results.length === 0
                width: resultsColumn.width
                padding: 10
                text: qsTr("No setting matches “%1”.").arg(root.query.trim())
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }
    }
}
