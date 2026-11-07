/*
    LXQt (X11) on ChoutesOS: the application menu of the panel. Search, pinned applications, all
    applications, and Lock, Log Out, Restart, and Shut Down. Colours of ChoutesOS Dark or Light
    (the palette of the user), with the ChoutesOS purple.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 640
    height: 620
    visible: false
    flags: Qt.FramelessWindowHint | Qt.Tool | Qt.WindowStaysOnTopHint
    title: "ChoutesOS"
    color: pal.window

    SystemPalette { id: pal; colorGroup: SystemPalette.Active }
    readonly property bool dark: pal.window.hslLightness < 0.5
    readonly property color accent: "#9660F8"
    readonly property color textColor: pal.windowText
    readonly property color muted: Qt.rgba(textColor.r, textColor.g, textColor.b, 0.62)
    readonly property color surface: dark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(0, 0, 0, 0.035)
    readonly property color hover: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)
    readonly property color line: dark ? Qt.rgba(1, 1, 1, 0.09) : Qt.rgba(0, 0, 0, 0.09)
    readonly property color accentSoft: Qt.rgba(0.588, 0.376, 0.973, dark ? 0.22 : 0.14)

    readonly property var apps: JSON.parse(backend.apps)
    readonly property var pinnedIds: JSON.parse(backend.pinned)
    property string view: "home"        // home or all
    property string query: ""
    property string confirm: ""         // logout, reboot, or shutdown, while asked
    property string hint: ""

    function byId(id) {
        for (var i = 0; i < apps.length; i++)
            if (apps[i].id === id) return apps[i];
        return null;
    }
    function pinnedApps() {
        var out = [];
        for (var i = 0; i < pinnedIds.length; i++) {
            var a = byId(pinnedIds[i]);
            if (a) out.push(a);
        }
        return out;
    }
    function results() {
        var q = query.trim().toLowerCase();
        if (q === "") return [];
        var first = [], rest = [];
        for (var i = 0; i < apps.length; i++) {
            var a = apps[i];
            var name = a.name.toLowerCase();
            if (name.indexOf(q) === 0) first.push(a);
            else if ((name + " " + a.generic + " " + a.keywords + " " + a.exec + " " + a.comment).toLowerCase().indexOf(q) >= 0) rest.push(a);
        }
        return first.concat(rest).slice(0, 40);
    }
    function isPinned(id) { return pinnedIds.indexOf(id) >= 0; }
    function iconSource(name) { return "image://icon/" + encodeURIComponent(name === "" ? "application-x-executable" : name); }
    readonly property var found: results()
    // The lists of All applications and of the search (ListModel, for the letter sections).
    ListModel { id: allModel }
    ListModel { id: foundModel }
    function fill(model, items, letters) {
        model.clear();
        for (var i = 0; i < items.length; i++)
            model.append({ "appId": items[i].id, "letter": letters ? items[i].letter : "" });
    }
    onAppsChanged: fill(allModel, apps, true)
    onFoundChanged: fill(foundModel, found, false)
    Component.onCompleted: fill(allModel, apps, true)
    readonly property var confirmText: ({ "logout": qsTr("Log out now?"), "reboot": qsTr("Restart now?"), "shutdown": qsTr("Shut down now?") })
    readonly property var confirmButton: ({ "logout": qsTr("Log Out"), "reboot": qsTr("Restart"), "shutdown": qsTr("Shut Down") })

    Connections {
        target: backend
        function onOpened() {
            root.view = "home";
            root.query = "";
            root.confirm = "";
            root.hint = "";
            search.text = "";
            search.forceActiveFocus();
            appear.restart();
        }
    }
    onActiveChanged: if (!active && visible) backend.hideMenu()

    Rectangle {      // the frame of the menu
        anchors.fill: parent
        color: "transparent"
        border.width: 1
        border.color: root.line
        z: 10
    }

    Item {
        id: page
        anchors.fill: parent
        NumberAnimation { id: appear; target: page; property: "opacity"; from: 0.0; to: 1.0; duration: 140; easing.type: Easing.OutCubic }

        // Search.
        Rectangle {
            id: searchBox
            x: 20
            y: 20
            width: parent.width - 40
            height: 46
            radius: 23
            color: root.surface
            border.width: search.activeFocus ? 2 : 1
            border.color: search.activeFocus ? root.accent : root.line
            Image {
                id: searchIcon
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                width: 20
                height: 20
                sourceSize.width: 40
                sourceSize.height: 40
                source: root.iconSource("search")
            }
            TextInput {
                id: search
                anchors.left: searchIcon.right
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                color: root.textColor
                selectionColor: root.accent
                selectedTextColor: "#FFFFFF"
                font.pixelSize: 15
                clip: true
                onTextChanged: { root.query = text; root.confirm = ""; }
                Keys.onEscapePressed: {
                    if (text !== "") text = "";
                    else backend.hideMenu();
                }
                Keys.onReturnPressed: {
                    if (root.found.length > 0) backend.launch(root.found[0].id);
                }
                Keys.onEnterPressed: {
                    if (root.found.length > 0) backend.launch(root.found[0].id);
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: search.text === ""
                    text: qsTr("Search applications")
                    color: root.muted
                    font.pixelSize: 15
                }
            }
        }

        // Pinned applications (home).
        Item {
            id: home
            visible: root.query === "" && root.view === "home"
            x: 20
            y: searchBox.y + searchBox.height + 22
            width: parent.width - 40
            height: footer.y - y - 12
            Text {
                text: qsTr("Pinned")
                color: root.textColor
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            PillButton {
                anchors.right: parent.right
                y: -6
                label: qsTr("All applications") + "  ›"
                onClicked: root.view = "all"
            }
            Grid {
                y: 36
                columns: 6
                spacing: 4
                Repeater {
                    model: root.pinnedApps()
                    Tile {
                        required property var modelData
                        app: modelData
                    }
                }
            }
            Text {
                visible: root.pinnedIds.length === 0
                y: 60
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Right-click an application in All applications to pin it here.")
                color: root.muted
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }

        // All applications, or the search results.
        Item {
            id: listPage
            visible: root.query !== "" || root.view === "all"
            x: 12
            y: searchBox.y + searchBox.height + 16
            width: parent.width - 24
            height: footer.y - y - 8
            Item {
                id: listHead
                x: 8
                width: parent.width - 16
                height: 34
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.query !== "" ? (root.found.length > 0 ? qsTr("Results") : qsTr("No application found"))
                                            : qsTr("All applications")
                    color: root.textColor
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                PillButton {
                    visible: root.query === ""
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    label: "‹  " + qsTr("Back")
                    onClicked: root.view = "home"
                }
            }
            ListView {
                id: list
                anchors.top: listHead.bottom
                anchors.topMargin: 6
                width: parent.width
                height: parent.height - listHead.height - 6
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: root.query !== "" ? foundModel : allModel
                section.property: "letter"
                section.delegate: Text {
                    required property string section
                    x: 12
                    width: list.width
                    height: section === "" ? 0 : 30
                    visible: section !== ""
                    verticalAlignment: Text.AlignBottom
                    text: section
                    color: root.accent
                    font.pixelSize: 13
                    font.weight: Font.Bold
                }
                delegate: Item {
                    id: row
                    required property string appId
                    required property int index
                    width: list.width
                    height: 52
                    ListItem {
                        width: parent.width - 8
                        app: root.byId(row.appId)
                        first: root.query !== "" && row.index === 0
                    }
                }
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
            }
        }

        // The bottom bar: the user, and Lock, Log Out, Restart, Shut Down.
        Rectangle {
            id: footer
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 72
            color: root.surface
            Rectangle { width: parent.width; height: 1; color: root.line }

            Row {
                visible: root.confirm === ""
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                spacing: 12
                Rectangle {
                    width: 38
                    height: 38
                    radius: 19
                    color: root.accent
                    Text {
                        anchors.centerIn: parent
                        text: backend.userName.substring(0, 1).toUpperCase()
                        color: "#FFFFFF"
                        font.pixelSize: 17
                        font.weight: Font.Bold
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text {
                        text: backend.userName
                        color: root.textColor
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.hint !== "" ? root.hint : "ChoutesOS"
                        color: root.muted
                        font.pixelSize: 12
                    }
                }
            }
            Row {
                visible: root.confirm === ""
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6
                PowerButton { icon: "system-lock-screen"; tip: qsTr("Lock"); onClicked: backend.session("lock") }
                PowerButton { icon: "system-log-out"; tip: qsTr("Log Out"); onClicked: root.confirm = "logout" }
                PowerButton { icon: "system-reboot"; tip: qsTr("Restart"); onClicked: root.confirm = "reboot" }
                PowerButton { icon: "system-shutdown"; tip: qsTr("Shut Down"); onClicked: root.confirm = "shutdown" }
            }

            // Asked before the session ends.
            Text {
                visible: root.confirm !== ""
                x: 24
                anchors.verticalCenter: parent.verticalCenter
                text: root.confirm !== "" ? root.confirmText[root.confirm] : ""
                color: root.textColor
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
            Row {
                visible: root.confirm !== ""
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8
                PillButton { label: qsTr("Cancel"); onClicked: root.confirm = "" }
                PillButton {
                    label: root.confirm !== "" ? root.confirmButton[root.confirm] : ""
                    strong: true
                    onClicked: backend.session(root.confirm)
                }
            }
        }
    }

    // --- Parts -----------------------------------------------------------------------------
    component PillButton: Rectangle {
        id: pill
        property string label: ""
        property bool strong: false
        signal clicked()
        width: pillText.implicitWidth + 32
        height: 34
        radius: 17
        color: strong ? (pillMouse.containsMouse ? Qt.lighter(root.accent, 1.12) : root.accent)
                      : (pillMouse.containsMouse ? root.hover : root.surface)
        border.width: strong ? 0 : 1
        border.color: root.line
        Text {
            id: pillText
            anchors.centerIn: parent
            text: pill.label
            color: pill.strong ? "#FFFFFF" : root.textColor
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }
        MouseArea {
            id: pillMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: pill.clicked()
        }
    }

    component PowerButton: Rectangle {
        id: power
        property string icon: ""
        property string tip: ""
        signal clicked()
        width: 42
        height: 42
        radius: 21
        color: powerMouse.containsMouse ? root.hover : "transparent"
        Image {
            anchors.centerIn: parent
            width: 22
            height: 22
            sourceSize.width: 44
            sourceSize.height: 44
            source: root.iconSource(power.icon)
        }
        MouseArea {
            id: powerMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: root.hint = containsMouse ? power.tip : ""
            onClicked: power.clicked()
        }
    }

    component Tile: Rectangle {
        id: tile
        property var app
        width: 96
        height: 92
        radius: 14
        color: tileMouse.containsMouse ? root.hover : "transparent"
        Image {
            x: (parent.width - width) / 2
            y: 12
            width: 40
            height: 40
            sourceSize.width: 80
            sourceSize.height: 80
            source: root.iconSource(tile.app ? tile.app.icon : "")
        }
        Text {
            x: 6
            y: 58
            width: parent.width - 12
            horizontalAlignment: Text.AlignHCenter
            text: tile.app ? tile.app.name : ""
            color: root.textColor
            font.pixelSize: 12
            elide: Text.ElideRight
            maximumLineCount: 2
            wrapMode: Text.Wrap
        }
        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: root.hint = containsMouse && tile.app ? qsTr("Right-click to unpin") : ""
            onClicked: function (mouse) {
                if (!tile.app) return;
                if (mouse.button === Qt.RightButton) backend.unpin(tile.app.id);
                else backend.launch(tile.app.id);
            }
        }
    }

    component ListItem: Rectangle {
        id: item
        property var app
        property bool first: false
        height: 50
        radius: 12
        color: itemMouse.containsMouse ? root.hover : (first ? root.accentSoft : "transparent")
        Image {
            id: itemIcon
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: 30
            height: 30
            sourceSize.width: 60
            sourceSize.height: 60
            source: root.iconSource(item.app ? item.app.icon : "")
        }
        Column {
            anchors.left: itemIcon.right
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Text {
                width: parent.width
                text: item.app ? item.app.name : ""
                color: root.textColor
                font.pixelSize: 14
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                visible: text !== ""
                text: item.app ? (item.app.generic !== "" ? item.app.generic : item.app.comment) : ""
                color: root.muted
                font.pixelSize: 12
                elide: Text.ElideRight
            }
        }
        MouseArea {
            id: itemMouse
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            onContainsMouseChanged: root.hint = containsMouse && item.app
                                    ? (root.isPinned(item.app.id) ? qsTr("Right-click to unpin") : qsTr("Right-click to pin")) : ""
            onClicked: function (mouse) {
                if (!item.app) return;
                if (mouse.button === Qt.RightButton) {
                    if (root.isPinned(item.app.id)) backend.unpin(item.app.id);
                    else backend.pin(item.app.id);
                } else {
                    backend.launch(item.app.id);
                }
            }
        }
    }
}
