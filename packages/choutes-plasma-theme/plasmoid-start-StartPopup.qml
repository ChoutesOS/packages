/*
    The open Menu of ChoutesOS (the owner's design, pack 326). Left: the rail Pinned, All apps, Games, Work, Recent,
    System, and the local account with the power button. Right: the page (Pinned with "Drag to reorder" and the recent
    files; All apps from A to Z; the apps of a category; Recent) and the search field at the bottom. While text is
    typed the right side shows the results of KRunner (apps, settings, files); Enter opens the first.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Effects
import QtQml
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons

Item {
    id: popup
    property var startApplet
    readonly property string page: startApplet.page
    readonly property bool searching: searchInput.text !== ""
    // Pack 338: the logo opens the Menu (no search field in it); the search box beside it opens Search only.
    // Typing in the Menu goes on in Search.
    readonly property bool searchMode: startApplet.searchFirst
    focus: true
    Keys.onPressed: (event) => {
        if (!popup.searchMode && event.text.length === 1 && event.text.trim() !== ""
                && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) {
            popup.startApplet.searchFirst = true;
            searchInput.text = event.text;
            searchInput.forceActiveFocus();
            event.accepted = true;
        }
    }
    readonly property var favorites: startApplet.rootModel.favoritesModel
    readonly property var allApps: startApplet.rootModel.count > 0 ? startApplet.rootModel.modelForRow(0) : null
    readonly property var results: startApplet.runnerModel.count > 0 ? startApplet.runnerModel.modelForRow(0) : null

    readonly property color text: Kirigami.Theme.textColor
    readonly property color muted: Qt.rgba(text.r, text.g, text.b, 0.62)
    readonly property color accent: "#8B5CF6"
    readonly property color hover: Qt.rgba(1, 1, 1, 0.06)
    readonly property color card: Qt.rgba(1, 1, 1, 0.035)
    readonly property color line: Qt.rgba(1, 1, 1, 0.08)

    Layout.preferredWidth: Kirigami.Units.gridUnit * 40
    Layout.preferredHeight: Kirigami.Units.gridUnit * 33
    Layout.minimumWidth: Layout.preferredWidth
    Layout.minimumHeight: Layout.preferredHeight

    Connections {
        target: popup.startApplet
        function onExpandedChanged() {
            if (popup.startApplet.expanded) {
                searchInput.text = "";
                if (popup.searchMode)
                    searchInput.forceActiveFocus();
                else
                    popup.forceActiveFocus();
            }
        }
        function onSearchFirstChanged() {
            if (popup.startApplet.searchFirst)
                searchInput.forceActiveFocus();
        }
    }
    KCoreAddons.KUser { id: kuser }

    function launch(model, row) {
        if (!model)
            return;
        model.trigger(row, "", null);
        popup.startApplet.expanded = false;
    }
    // The apps of a menu category, found by its name (Plasma's menu categories: Games, Office, System, Settings).
    function categoryModel(names) {
        var root = popup.startApplet.rootModel;
        for (var i = 1; i < root.count; i++) {
            var name = String(root.data(root.index(i, 0), Qt.DisplayRole) || "").toLowerCase();
            for (var j = 0; j < names.length; j++)
                if (name === names[j])
                    return root.modelForRow(i);
        }
        return null;
    }
    readonly property var pageModel: page === "games" ? categoryModel(["games", "permainan"])
                                    : page === "work" ? categoryModel(["office", "pejabat", "productivity"])
                                    : page === "system" ? categoryModel(["system", "sistem"])
                                    : page === "all" ? allApps
                                    : page === "recent" ? popup.startApplet.recentModel : null

    // ---- the menu of an app (its own actions from Plasma: pin, edit, uninstall...) ---------------------------------
    Controls.Menu {
        id: appMenu
        property var source: null
        property int row: -1
        property var acts: []
        function openFor(model, index, actions) {
            appMenu.source = model;
            appMenu.row = index;
            appMenu.acts = (actions || []).filter(function (a) { return a && a.text && a.type !== "title"; });
            if (appMenu.acts.length > 0)
                appMenu.popup();
        }
        Instantiator {
            model: appMenu.acts
            delegate: Controls.MenuItem {
                required property var modelData
                text: modelData.text
                icon.name: modelData.icon || ""
                onTriggered: appMenu.source.trigger(appMenu.row, modelData.actionId, modelData.actionArgument)
            }
            onObjectAdded: (index, object) => appMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => appMenu.removeItem(object)
        }
    }
    Controls.Menu {
        id: powerMenu
        // B42: the ChoutesOS power menu (not Plasma's list); sign out, restart and shut down show their screen.
        Controls.MenuItem { text: i18n("Lock"); icon.name: "system-lock-screen"; onTriggered: popup.startApplet.run("loginctl lock-session") }
        Controls.MenuItem { text: i18n("Sleep"); icon.name: "system-suspend"; onTriggered: popup.startApplet.run("systemctl suspend") }
        Controls.MenuSeparator { }
        Controls.MenuItem { text: i18n("Sign out"); icon.name: "system-log-out"; onTriggered: popup.startApplet.run("/usr/lib/choutes/transition logout") }
        Controls.MenuItem { text: i18n("Restart"); icon.name: "system-reboot"; onTriggered: popup.startApplet.run("/usr/lib/choutes/transition reboot") }
        Controls.MenuItem { text: i18n("Shut down"); icon.name: "system-shutdown"; onTriggered: popup.startApplet.run("/usr/lib/choutes/transition shutdown") }
    }

    // ---- parts ------------------------------------------------------------------------------------------------
    function menuFor(model, index, actions) {
        appMenu.openFor(model, index, actions);
    }
    component AppTile: Item {
        id: tile
        property Item host
        property var source
        property int row: -1
        property string label: ""
        property var iconSource
        property var actions: []
        property bool dragging: false
        width: 112
        height: 102
        Rectangle {
            anchors.fill: parent
            anchors.margins: 3
            radius: 14
            color: tileArea.containsMouse && !tile.dragging ? Qt.rgba(1, 1, 1, 0.06) : "transparent"
        }
        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            width: 48
            height: 48
            source: tile.iconSource
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 68
            width: parent.width - 10
            horizontalAlignment: Text.AlignHCenter
            text: tile.label
            elide: Text.ElideRight
            color: Kirigami.Theme.textColor
            font.pixelSize: 13
        }
        MouseArea {
            id: tileArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    tile.host.menuFor(tile.source, tile.row, tile.actions);
                else
                    tile.host.launch(tile.source, tile.row);
            }
        }
    }
    component AppRow: Rectangle {
        id: line
        property Item host
        property var source
        property int row: -1
        property string label: ""
        property string detail: ""
        property var iconSource
        property var actions: []
        property bool current: false
        height: detail !== "" ? 54 : 42
        radius: 10
        color: line.current ? Qt.rgba(139 / 255, 92 / 255, 246 / 255, 0.20) : (lineArea.containsMouse ? Qt.rgba(1, 1, 1, 0.06) : "transparent")
        Kirigami.Icon {
            id: lineIcon
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: line.detail !== "" ? 30 : 26
            height: width
            source: line.iconSource
        }
        Column {
            anchors.left: lineIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { width: parent.width; text: line.label; elide: Text.ElideRight; color: Kirigami.Theme.textColor; font.pixelSize: 13 }
            Text { width: parent.width; visible: line.detail !== ""; text: line.detail; elide: Text.ElideMiddle; color: Kirigami.Theme.textColor; opacity: 0.62; font.pixelSize: 11 }
        }
        MouseArea {
            id: lineArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    line.host.menuFor(line.source, line.row, line.actions);
                else
                    line.host.launch(line.source, line.row);
            }
        }
    }
    component Heading: Text {
        color: Kirigami.Theme.textColor
        font.family: "Poppins"
        font.pixelSize: 16
        font.weight: Font.DemiBold
    }

    // ---- the rail -------------------------------------------------------------------------------------------
    Item {
        id: rail
        visible: !popup.searchMode
        width: 196
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.margins: 6
        Column {
            width: parent.width
            spacing: 2
            Repeater {
                model: [{ "key": "pinned", "label": i18n("Pinned"), "icon": "starred-symbolic" },
                        { "key": "all", "label": i18n("All apps"), "icon": "view-app-grid-symbolic" },
                        { "key": "games", "label": i18n("Games"), "icon": "input-gamepad-symbolic" },
                        { "key": "work", "label": i18n("Work"), "icon": "folder-documents-symbolic" },
                        { "key": "recent", "label": i18n("Recent"), "icon": "document-open-recent-symbolic" },
                        { "key": "system", "label": i18n("System"), "icon": "preferences-system-symbolic" }]
                delegate: Rectangle {
                    required property var modelData
                    readonly property bool current: popup.page === modelData.key && !popup.searching
                    width: rail.width
                    height: 38
                    radius: 10
                    color: current ? Qt.rgba(popup.accent.r, popup.accent.g, popup.accent.b, 0.22) : (railArea.containsMouse ? popup.hover : "transparent")
                    Kirigami.Icon {
                        id: railIcon
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        source: modelData.icon
                        color: parent.current ? "#C4B5FD" : popup.text
                        isMask: true
                    }
                    Text {
                        anchors.left: railIcon.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.label
                        color: popup.text
                        font.pixelSize: 13
                        font.weight: parent.current ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        id: railArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: { searchInput.text = ""; popup.startApplet.page = modelData.key; }
                    }
                }
            }
        }
        // The local account and the power button.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 60
            radius: 12
            color: popup.card
            border.width: 1
            border.color: popup.line
            Rectangle {
                id: face
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                radius: 16
                color: "#2B2150"
                clip: true
                Text {
                    anchors.centerIn: parent
                    visible: faceImage.status !== Image.Ready
                    text: String(kuser.fullName || kuser.loginName || "?").charAt(0).toUpperCase()
                    color: "#FFFFFF"
                    font.pixelSize: 14
                }
                Image {
                    id: faceImage
                    anchors.fill: parent
                    visible: false
                    source: kuser.faceIconUrl
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 96
                    sourceSize.height: 96
                }
                // Pack 338: the picture is round (the clip of a Rectangle does not round it).
                Rectangle { id: faceMask; anchors.fill: parent; radius: width / 2; visible: false; layer.enabled: true }
                MultiEffect {
                    anchors.fill: parent
                    visible: faceImage.status === Image.Ready
                    source: faceImage
                    maskEnabled: true
                    maskSource: faceMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1.0
                }
            }
            Column {
                anchors.left: face.right
                anchors.leftMargin: 10
                anchors.right: powerButton.left
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                Text { width: parent.width; text: kuser.fullName || kuser.loginName; elide: Text.ElideRight; color: popup.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { width: parent.width; text: i18n("Local account"); color: popup.muted; font.pixelSize: 11 }
            }
            Rectangle {
                id: powerButton
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                radius: 10
                color: powerArea.containsMouse ? popup.hover : "transparent"
                Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: "system-shutdown-symbolic"; color: popup.text; isMask: true }
                MouseArea { id: powerArea; anchors.fill: parent; hoverEnabled: true; onClicked: powerMenu.popup() }
            }
        }
    }
    Rectangle { visible: !popup.searchMode; x: rail.x + rail.width + 8; y: 12; width: 1; height: parent.height - 24; color: popup.line }

    // ---- the page -------------------------------------------------------------------------------------------
    Item {
        id: area
        anchors.left: popup.searchMode ? parent.left : rail.right
        anchors.leftMargin: popup.searchMode ? 14 : 22
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.top: popup.searchMode ? searchBox.bottom : parent.top
        anchors.topMargin: 14
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12

        // Pinned and Recent files.
        Item {
            anchors.fill: parent
            visible: popup.page === "pinned" && !popup.searchMode
            Heading { id: pinTitle; text: i18n("Pinned"); font.pixelSize: 22 }
            Text { anchors.left: pinTitle.right; anchors.leftMargin: 10; anchors.baseline: pinTitle.baseline; text: i18n("Drag to reorder"); color: popup.muted; font.pixelSize: 13 }
            GridView {
                id: pinnedGrid
                y: 40
                width: parent.width
                height: Math.min(contentHeight, 3 * cellHeight)
                cellWidth: Math.floor(width / 4)
                cellHeight: 106
                interactive: false
                model: popup.favorites
                property int dragFrom: -1
                delegate: Item {
                    id: cell
                    required property int index
                    required property var model
                    width: pinnedGrid.cellWidth
                    height: pinnedGrid.cellHeight
                    AppTile {
                        id: pinTile
                        host: popup
                        x: (cell.width - width) / 2
                        y: (cell.height - height) / 2
                        source: popup.favorites
                        row: cell.index
                        label: cell.model.display || ""
                        iconSource: cell.model.decoration
                        actions: cell.model.actionList || []
                        dragging: dragArea.drag.active
                    }
                    // Drag to reorder: move a pinned app with the mouse and drop it on another place.
                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        propagateComposedEvents: true
                        drag.target: pinTile
                        drag.threshold: 8
                        onPressed: {
                            pinnedGrid.dragFrom = cell.index;
                        }
                        drag.onActiveChanged: {
                            if (drag.active) {
                                cell.z = 10;
                                pinTile.opacity = 0.85;
                            }
                        }
                        onReleased: (mouse) => {
                            var moved = pinTile.opacity < 1;
                            var p = mapToItem(pinnedGrid, mouse.x, mouse.y);
                            var to = pinnedGrid.indexAt(p.x + pinnedGrid.contentX, p.y + pinnedGrid.contentY);
                            cell.z = 0;
                            pinTile.opacity = 1;
                            pinTile.x = Qt.binding(function () { return (cell.width - pinTile.width) / 2; });
                            pinTile.y = Qt.binding(function () { return (cell.height - pinTile.height) / 2; });
                            if (moved && to >= 0 && to !== pinnedGrid.dragFrom)
                                popup.favorites.moveRow(pinnedGrid.dragFrom, to);
                            pinnedGrid.dragFrom = -1;
                        }
                        onClicked: (mouse) => { mouse.accepted = false; }
                    }
                }
            }
            Heading { id: recentTitle; y: pinnedGrid.y + pinnedGrid.height + 14; text: i18n("Recent files") }
            Rectangle {
                y: recentTitle.y + recentTitle.height + 10
                width: parent.width
                height: Math.min(parent.height - y, Math.max(52, recentList.contentHeight + 8))
                radius: 14
                color: popup.card
                border.width: 1
                border.color: popup.line
                Text {
                    anchors.centerIn: parent
                    visible: recentList.count === 0
                    text: i18n("Your recent files will show here.")
                    color: popup.muted
                    font.pixelSize: 13
                }
                ListView {
                    id: recentList
                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    interactive: contentHeight > height
                    model: popup.startApplet.recentDocsModel
                    delegate: AppRow {
                        required property int index
                        required property var model
                        host: popup
                        width: recentList.width
                        source: popup.startApplet.recentDocsModel
                        row: index
                        label: model.display || ""
                        detail: model.description || ""
                        iconSource: model.decoration
                        actions: model.actionList || []
                    }
                }
            }
        }

        // All apps, a category, Recent: one list (All apps with the first letters).
        Item {
            anchors.fill: parent
            visible: popup.page !== "pinned" && !popup.searchMode
            Heading {
                id: pageTitle
                font.pixelSize: 22
                text: popup.page === "all" ? i18n("All apps") : popup.page === "games" ? i18n("Games")
                    : popup.page === "work" ? i18n("Work") : popup.page === "recent" ? i18n("Recent") : i18n("System")
            }
            Text {
                y: 46
                visible: listView.count === 0
                text: popup.page === "recent" ? i18n("Files and apps you open will show here.") : i18n("No apps here yet. Software has more.")
                color: popup.muted
                font.pixelSize: 13
            }
            ListView {
                id: listView
                y: 40
                width: parent.width
                height: parent.height - y
                clip: true
                model: popup.pageModel
                section.property: popup.page === "all" ? "display" : ""
                section.criteria: ViewSection.FirstCharacter
                section.delegate: Text {
                    required property string section
                    height: 28
                    verticalAlignment: Text.AlignBottom
                    leftPadding: 12
                    text: section.toUpperCase()
                    color: "#A78BFA"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                delegate: AppRow {
                    required property int index
                    required property var model
                    host: popup
                    width: listView.width - 10
                    source: popup.pageModel
                    row: index
                    label: model.display || ""
                    detail: popup.page === "recent" ? (model.description || "") : ""
                    iconSource: model.decoration
                    actions: model.actionList || []
                }
            }
        }

        // Search results.
        Item {
            anchors.fill: parent
            visible: popup.searchMode
            Heading { id: resultTitle; text: !popup.searching ? i18n("Apps, settings and files") : resultList.count > 0 ? i18n("Best match") : i18n("Searching…") }
            ListView {
                id: resultList
                y: resultTitle.height + 10
                width: parent.width
                height: parent.height - y
                clip: true
                model: popup.results
                currentIndex: 0
                Controls.ScrollBar.vertical: Controls.ScrollBar { }
                delegate: AppRow {
                    required property int index
                    required property var model
                    host: popup
                    width: resultList.width - 10
                    source: popup.results
                    row: index
                    label: model.display || ""
                    detail: model.description || ""
                    iconSource: model.decoration
                    actions: model.actionList || []
                    current: ListView.isCurrentItem
                }
            }
        }
    }

    // ---- the search field at the bottom ------------------------------------------------------------------------
    Rectangle {
        id: searchBox
        visible: popup.searchMode
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.top: parent.top
        anchors.topMargin: 14
        height: 42
        radius: 12
        color: popup.card
        border.width: 1
        border.color: searchInput.activeFocus ? Qt.rgba(popup.accent.r, popup.accent.g, popup.accent.b, 0.7) : popup.line
        Kirigami.Icon {
            id: searchGlass
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 15
            height: 15
            source: "search"
            color: popup.muted
            isMask: true
        }
        TextInput {
            id: searchInput
            anchors.left: searchGlass.right
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            color: popup.text
            font.pixelSize: 13
            selectByMouse: true
            clip: true
            onTextChanged: {
                popup.startApplet.query = text;
                resultList.currentIndex = 0;
            }
            Keys.onEscapePressed: {
                if (text !== "")
                    text = "";
                else
                    popup.startApplet.expanded = false;
            }
            Keys.onDownPressed: resultList.currentIndex = Math.min(resultList.currentIndex + 1, resultList.count - 1)
            Keys.onUpPressed: resultList.currentIndex = Math.max(resultList.currentIndex - 1, 0)
            Keys.onReturnPressed: openCurrent()
            Keys.onEnterPressed: openCurrent()
            function openCurrent() {
                if (popup.results && resultList.count > 0) {
                    popup.startApplet.remember(text);
                    popup.launch(popup.results, Math.max(0, resultList.currentIndex));
                }
            }
        }
        Text {
            anchors.left: searchInput.left
            anchors.verticalCenter: parent.verticalCenter
            visible: searchInput.text === ""
            text: i18n("Type to search apps, files and settings")
            color: popup.muted
            font.pixelSize: 13
        }
    }
}
