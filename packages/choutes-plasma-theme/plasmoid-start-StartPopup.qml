/*
    The open Start of ChoutesOS (see main.qml). Pages: home (Windows 11 style: Pinned and Recommended; Windows 10
    style: the list of all apps and the tiles), all (All apps: Category, Grid or List) and search (Top apps and
    Recent searches; while typing the results of KRunner with the best match and its details).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQml
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.coreaddons as KCoreAddons
import org.kde.plasma.plasma5support as P5Support

Item {
    id: popup
    property var startApplet
    readonly property bool win10: startApplet.win10
    readonly property string page: startApplet.page
    readonly property var favorites: startApplet.rootModel.favoritesModel
    readonly property var allApps: startApplet.rootModel.count > 0 ? startApplet.rootModel.modelForRow(0) : null
    readonly property var results: startApplet.runnerModel.count > 0 ? startApplet.runnerModel.modelForRow(0) : null
    property int categoryRow: -1

    readonly property color text: Kirigami.Theme.textColor
    readonly property color muted: Qt.rgba(text.r, text.g, text.b, 0.65)
    readonly property color accent: "#8B5CF6"
    readonly property color field: Qt.rgba(0, 0, 0, 0.30)
    readonly property color hover: Qt.rgba(1, 1, 1, 0.07)

    Layout.preferredWidth: page === "search" ? Kirigami.Units.gridUnit * 36 : (win10 ? Kirigami.Units.gridUnit * 54 : Kirigami.Units.gridUnit * 36)
    Layout.preferredHeight: page === "search" && win10 ? Kirigami.Units.gridUnit * 25 : Kirigami.Units.gridUnit * 38
    Layout.minimumWidth: Layout.preferredWidth
    Layout.minimumHeight: Layout.preferredHeight

    Connections {
        target: popup.startApplet
        function onExpandedChanged() {
            if (popup.startApplet.expanded) {
                popup.categoryRow = -1;
                searchInput.text = "";
                searchInput.forceActiveFocus();
            }
        }
    }

    KCoreAddons.KUser { id: kuser }
    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function run(command) { connectSource(command) }
    }
    function launch(model, row) {
        if (!model)
            return;
        model.trigger(row, "", null);
        popup.startApplet.expanded = false;
    }
    function runCommand(command) {
        shell.run(command);
        popup.startApplet.expanded = false;
    }
    function initials(name) {
        var parts = String(name || "").trim().split(/\s+/);
        if (parts.length === 0 || parts[0] === "")
            return "U";
        return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
    }
    readonly property var exploreIds: ["choutes-store", "gwenview", "haruna", "elisa", "showtime"]
    function isExplore(id) {
        var s = String(id || "");
        for (var i = 0; i < exploreIds.length; i++)
            if (s.indexOf(exploreIds[i]) >= 0)
                return true;
        return false;
    }

    // ---- the menu of an app (its own actions from Plasma: pin to Start, edit, uninstall...) ------------------------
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
                onTriggered: {
                    appMenu.source.trigger(appMenu.row, modelData.actionId, modelData.actionArgument);
                    if (modelData.actionId !== "addToFavorites" && modelData.actionId !== "removeFromFavorites")
                        popup.startApplet.expanded = false;
                }
            }
            onObjectAdded: (index, object) => appMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => appMenu.removeItem(object)
        }
    }
    Controls.Menu {
        id: powerMenu
        Instantiator {
            model: popup.startApplet.systemModel
            delegate: Controls.MenuItem {
                required property int index
                required property var model
                text: model.display || ""
                onTriggered: {
                    popup.startApplet.systemModel.trigger(index, "", null);
                    popup.startApplet.expanded = false;
                }
            }
            onObjectAdded: (index, object) => powerMenu.insertItem(index, object)
            onObjectRemoved: (index, object) => powerMenu.removeItem(object)
        }
    }

    // ---- parts ----------------------------------------------------------------------------------------------
    component AppTile: Rectangle {
        id: tile
        property var source
        property int row: -1
        property string label: ""
        property var iconSource
        property var actions: []
        width: 104
        height: 84
        radius: 10
        color: tileArea.containsMouse ? popup.hover : "transparent"
        Kirigami.Icon {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            width: 32
            height: 32
            source: tile.iconSource
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 52
            width: parent.width - 8
            horizontalAlignment: Text.AlignHCenter
            text: tile.label
            elide: Text.ElideRight
            color: popup.text
            font.pixelSize: 12
        }
        MouseArea {
            id: tileArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    appMenu.openFor(tile.source, tile.row, tile.actions);
                else
                    popup.launch(tile.source, tile.row);
            }
        }
    }
    component AppRow: Rectangle {
        id: line
        property var source
        property int row: -1
        property string label: ""
        property string detail: ""
        property var iconSource
        property var actions: []
        property bool current: false
        height: detail !== "" ? 48 : 38
        radius: 10
        color: line.current ? Qt.rgba(popup.accent.r, popup.accent.g, popup.accent.b, 0.22) : (lineArea.containsMouse ? popup.hover : "transparent")
        Kirigami.Icon {
            id: lineIcon
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 24
            source: line.iconSource
        }
        Column {
            anchors.left: lineIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            Text {
                width: parent.width
                text: line.label
                elide: Text.ElideRight
                color: popup.text
                font.pixelSize: 13
            }
            Text {
                width: parent.width
                visible: line.detail !== ""
                text: line.detail
                elide: Text.ElideRight
                color: popup.muted
                font.pixelSize: 11
            }
        }
        MouseArea {
            id: lineArea
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: (mouse) => {
                if (mouse.button === Qt.RightButton)
                    appMenu.openFor(line.source, line.row, line.actions);
                else
                    popup.launch(line.source, line.row);
            }
        }
    }
    component SmallButton: Rectangle {
        id: sb
        property string label
        property bool chosen: false
        signal clicked()
        width: sbText.implicitWidth + 24
        height: 28
        radius: 10
        color: sb.chosen ? Qt.rgba(popup.accent.r, popup.accent.g, popup.accent.b, 0.30) : (sbArea.containsMouse ? popup.hover : Qt.rgba(1, 1, 1, 0.05))
        Text {
            id: sbText
            anchors.centerIn: parent
            text: sb.label
            color: popup.text
            font.pixelSize: 12
        }
        MouseArea {
            id: sbArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: sb.clicked()
        }
    }
    component IconButton: Rectangle {
        id: ib
        property string iconName
        property string tip: ""
        signal clicked()
        width: 36
        height: 36
        radius: 10
        color: ibArea.containsMouse ? popup.hover : "transparent"
        Kirigami.Icon {
            anchors.centerIn: parent
            width: 18
            height: 18
            source: ib.iconName
            color: popup.text
            isMask: true
        }
        MouseArea {
            id: ibArea
            anchors.fill: parent
            hoverEnabled: true
            onClicked: ib.clicked()
        }
        Controls.ToolTip.visible: ibArea.containsMouse && ib.tip !== ""
        Controls.ToolTip.text: ib.tip
    }
    component Heading: Text {
        color: popup.text
        font.family: "Poppins"
        font.pixelSize: 15
        font.weight: Font.DemiBold
    }

    // ---- the search field -----------------------------------------------------------------------------------
    Rectangle {
        id: searchBox
        x: popup.win10 && popup.page !== "search" ? 330 : 28
        y: 20
        width: parent.width - x - 28
        height: 38
        radius: popup.win10 ? 10 : 19
        color: popup.field
        border.width: 1
        border.color: searchInput.activeFocus ? popup.accent : Qt.rgba(1, 1, 1, 0.10)
        visible: !popup.win10 || popup.page === "search"
        Kirigami.Icon {
            id: searchGlass
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            source: "search"
            color: popup.text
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
            font.pixelSize: 14
            selectByMouse: true
            clip: true
            onTextChanged: {
                popup.startApplet.query = text;
                if (text !== "" && popup.startApplet.page !== "search")
                    popup.startApplet.page = "search";
                resultList.currentIndex = 0;
            }
            Keys.onEscapePressed: popup.startApplet.expanded = false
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
            text: i18n("Search for apps, settings and documents")
            color: popup.muted
            font.pixelSize: 14
        }
    }
    // Windows 10 style: typing anywhere in Start searches.
    Keys.onPressed: (event) => {
        if (event.text !== "" && !searchInput.activeFocus && event.text.trim() !== "") {
            searchInput.text += event.text;
            searchInput.forceActiveFocus();
            event.accepted = true;
        }
    }

    // ---- Windows 11 style: Pinned and Recommended --------------------------------------------------------------
    Item {
        id: homePage
        visible: popup.page === "home" && !popup.win10
        anchors.fill: parent
        anchors.topMargin: 76
        anchors.bottomMargin: bottomBar.height
        Heading { x: 36; y: 8; text: i18n("Pinned") }
        SmallButton {
            x: parent.width - width - 32
            y: 2
            label: i18n("All apps") + "  ›"
            onClicked: popup.startApplet.page = "all"
        }
        GridView {
            id: pinnedGrid
            x: 28
            y: 40
            width: parent.width - 56
            height: Math.min(contentHeight, 3 * 90)
            cellWidth: width / 6
            cellHeight: 90
            interactive: contentHeight > height
            clip: true
            model: popup.favorites
            delegate: Item {
                required property int index
                required property var model
                width: pinnedGrid.cellWidth
                height: pinnedGrid.cellHeight
                AppTile {
                    anchors.centerIn: parent
                    source: popup.favorites
                    row: index
                    label: model.display || ""
                    iconSource: model.decoration
                    actions: model.actionList || []
                }
            }
        }
        Heading { x: 36; y: 330; text: i18n("Recommended") }
        Text {
            x: 36
            y: 366
            visible: recentGrid.count === 0
            text: i18n("Your recent files and new apps will show up here.")
            color: popup.muted
            font.pixelSize: 13
        }
        GridView {
            id: recentGrid
            x: 28
            y: 360
            width: parent.width - 56
            height: parent.height - y - 12
            cellWidth: width / 2
            cellHeight: 54
            clip: true
            interactive: contentHeight > height
            model: popup.startApplet.recentModel
            delegate: Item {
                required property int index
                required property var model
                width: recentGrid.cellWidth
                height: recentGrid.cellHeight
                AppRow {
                    anchors.fill: parent
                    anchors.margins: 3
                    source: popup.startApplet.recentModel
                    row: index
                    label: model.display || ""
                    detail: model.description || ""
                    iconSource: model.decoration
                    actions: model.actionList || []
                }
            }
        }
    }

    // ---- All apps: Category, Grid, List ------------------------------------------------------------------------
    Item {
        id: allPage
        visible: popup.page === "all" && !popup.win10
        anchors.fill: parent
        anchors.topMargin: 76
        anchors.bottomMargin: bottomBar.height
        Heading { x: 36; y: 8; text: popup.categoryRow > 0 ? popup.startApplet.rootModel.data(popup.startApplet.rootModel.index(popup.categoryRow, 0), Qt.DisplayRole) : i18n("All apps") }
        Row {
            x: parent.width - width - 32
            y: 2
            spacing: 6
            SmallButton { label: i18n("Category"); chosen: Plasmoid.configuration.allAppsView === "category"; onClicked: { Plasmoid.configuration.allAppsView = "category"; popup.categoryRow = -1; } }
            SmallButton { label: i18n("Grid"); chosen: Plasmoid.configuration.allAppsView === "grid"; onClicked: { Plasmoid.configuration.allAppsView = "grid"; popup.categoryRow = -1; } }
            SmallButton { label: i18n("List"); chosen: Plasmoid.configuration.allAppsView === "list"; onClicked: { Plasmoid.configuration.allAppsView = "list"; popup.categoryRow = -1; } }
            SmallButton {
                label: "‹  " + i18n("Back")
                onClicked: {
                    if (popup.categoryRow > 0)
                        popup.categoryRow = -1;
                    else
                        popup.startApplet.page = "home";
                }
            }
        }
        // Category: one card per menu category, with the icons of its first apps.
        GridView {
            id: categoryGrid
            visible: Plasmoid.configuration.allAppsView === "category" && popup.categoryRow < 0
            x: 28
            y: 44
            width: parent.width - 56
            height: parent.height - y - 8
            cellWidth: width / 3
            cellHeight: 150
            clip: true
            model: Math.max(0, popup.startApplet.rootModel.count - 1)
            delegate: Item {
                id: categoryCell
                required property int index
                readonly property int row: index + 1
                readonly property var apps: popup.startApplet.rootModel.modelForRow(row)
                width: categoryGrid.cellWidth
                height: categoryGrid.cellHeight
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 5
                    radius: 12
                    color: categoryArea.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.04)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.08)
                    Grid {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 16
                        columns: 2
                        spacing: 10
                        Repeater {
                            model: categoryCell.apps ? Math.min(4, categoryCell.apps.count) : 0
                            Kirigami.Icon {
                                required property int index
                                width: 32
                                height: 32
                                source: categoryCell.apps.data(categoryCell.apps.index(index, 0), Qt.DecorationRole)
                            }
                        }
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 12
                        width: parent.width - 16
                        horizontalAlignment: Text.AlignHCenter
                        text: popup.startApplet.rootModel.data(popup.startApplet.rootModel.index(categoryCell.row, 0), Qt.DisplayRole) || ""
                        elide: Text.ElideRight
                        color: popup.text
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: categoryArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: popup.categoryRow = categoryCell.row
                    }
                }
            }
        }
        // Grid of all apps (or of one category).
        GridView {
            id: appGrid
            readonly property var source: popup.categoryRow > 0 ? popup.startApplet.rootModel.modelForRow(popup.categoryRow) : popup.allApps
            visible: Plasmoid.configuration.allAppsView === "grid" || popup.categoryRow > 0
            x: 28
            y: 44
            width: parent.width - 56
            height: parent.height - y - 8
            cellWidth: width / 6
            cellHeight: 90
            clip: true
            model: source
            Controls.ScrollBar.vertical: Controls.ScrollBar { }
            delegate: Item {
                required property int index
                required property var model
                width: appGrid.cellWidth
                height: appGrid.cellHeight
                AppTile {
                    anchors.centerIn: parent
                    source: appGrid.source
                    row: index
                    label: model.display || ""
                    iconSource: model.decoration
                    actions: model.actionList || []
                }
            }
        }
        // List with the first letters.
        ListView {
            id: appList
            visible: Plasmoid.configuration.allAppsView === "list" && popup.categoryRow < 0
            x: 28
            y: 44
            width: parent.width - 56
            height: parent.height - y - 8
            clip: true
            model: popup.allApps
            section.property: "display"
            section.criteria: ViewSection.FirstCharacter
            section.delegate: Text {
                required property string section
                height: 30
                verticalAlignment: Text.AlignBottom
                leftPadding: 10
                text: section.toUpperCase()
                color: popup.accent
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Controls.ScrollBar.vertical: Controls.ScrollBar { }
            delegate: AppRow {
                required property int index
                required property var model
                width: appList.width - 12
                source: popup.allApps
                row: index
                label: model.display || ""
                iconSource: model.decoration
                actions: model.actionList || []
            }
        }
    }

    // ---- Windows 10 style: list on the left, tiles on the right -------------------------------------------------
    Item {
        id: tilesPage
        visible: popup.page !== "search" && popup.win10
        anchors.fill: parent
        // The narrow strip: menu, user, settings, files, power.
        Column {
            x: 6
            y: 8
            IconButton { iconName: "application-menu"; tip: i18n("Start") }
        }
        Column {
            x: 6
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 8
            spacing: 2
            Rectangle {
                width: 36
                height: 36
                radius: 18
                color: "#2B2150"
                Text { anchors.centerIn: parent; text: popup.initials(kuser.fullName || kuser.loginName); color: "#FFFFFF"; font.pixelSize: 13 }
            }
            IconButton { iconName: "configure"; tip: i18n("Settings"); onClicked: popup.runCommand("choutesos-settings") }
            IconButton { iconName: "folder"; tip: i18n("Files"); onClicked: popup.runCommand("dolphin") }
            IconButton { iconName: "system-shutdown"; tip: i18n("Power"); onClicked: powerMenu.popup() }
        }
        ListView {
            id: tenList
            x: 50
            y: 8
            width: 270
            height: parent.height - 16
            clip: true
            model: popup.allApps
            section.property: "display"
            section.criteria: ViewSection.FirstCharacter
            section.delegate: Text {
                required property string section
                height: 30
                verticalAlignment: Text.AlignBottom
                leftPadding: 10
                text: section.toUpperCase()
                color: popup.accent
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
            Controls.ScrollBar.vertical: Controls.ScrollBar { }
            delegate: AppRow {
                required property int index
                required property var model
                width: tenList.width - 12
                source: popup.allApps
                row: index
                label: model.display || ""
                iconSource: model.decoration
                actions: model.actionList || []
            }
        }
        Rectangle { x: 326; y: 16; width: 1; height: parent.height - 32; color: Qt.rgba(1, 1, 1, 0.10) }
        Flickable {
            x: 344
            y: 8
            width: parent.width - x - 12
            height: parent.height - 16
            contentHeight: tileColumns.height
            clip: true
            Row {
                id: tileColumns
                spacing: 32
                Repeater {
                    model: [{ "title": i18n("Productivity"), "explore": false }, { "title": i18n("Explore"), "explore": true }]
                    Column {
                        id: tileGroup
                        required property var modelData
                        spacing: 8
                        Heading { text: tileGroup.modelData.title; height: 28; verticalAlignment: Text.AlignVCenter }
                        Flow {
                            width: 3 * 104 + 2 * 4
                            spacing: 4
                            Repeater {
                                model: popup.favorites
                                Rectangle {
                                    id: bigTile
                                    required property int index
                                    required property var model
                                    readonly property string fid: String(model.favoriteId || "")
                                    readonly property bool wide: fid.indexOf("dolphin") >= 0 || fid.indexOf("choutes-store") >= 0
                                    visible: popup.isExplore(fid) === tileGroup.modelData.explore
                                    width: wide ? 2 * 104 + 4 : 104
                                    height: 104
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: tileArea2.containsMouse ? "#A27CFA" : "#9466F7" }
                                        GradientStop { position: 1.0; color: tileArea2.containsMouse ? "#8B5CF6" : "#7C3AED" }
                                    }
                                    Kirigami.Icon {
                                        anchors.centerIn: parent
                                        anchors.verticalCenterOffset: -8
                                        width: 36
                                        height: 36
                                        source: bigTile.model.decoration
                                    }
                                    Text {
                                        x: 8
                                        anchors.bottom: parent.bottom
                                        anchors.bottomMargin: 6
                                        width: parent.width - 16
                                        text: bigTile.model.display || ""
                                        elide: Text.ElideRight
                                        color: "#FFFFFF"
                                        font.pixelSize: 12
                                    }
                                    MouseArea {
                                        id: tileArea2
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        onClicked: (mouse) => {
                                            if (mouse.button === Qt.RightButton)
                                                appMenu.openFor(popup.favorites, bigTile.index, bigTile.model.actionList || []);
                                            else
                                                popup.launch(popup.favorites, bigTile.index);
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // ---- Search: Top apps, Recent searches, results --------------------------------------------------------------
    Item {
        id: searchPage
        visible: popup.page === "search"
        anchors.fill: parent
        anchors.topMargin: 72
        // Nothing typed yet.
        Item {
            anchors.fill: parent
            visible: searchInput.text === ""
            Heading { x: 28; y: 6; text: i18n("Top apps") }
            Row {
                x: 20
                y: 34
                Repeater {
                    model: popup.favorites
                    Item {
                        required property int index
                        required property var model
                        visible: index < 6
                        width: visible ? 96 : 0
                        height: 84
                        AppTile {
                            anchors.centerIn: parent
                            width: 92
                            source: popup.favorites
                            row: index
                            label: model.display || ""
                            iconSource: model.decoration
                            actions: model.actionList || []
                        }
                    }
                }
            }
            Heading { x: 28; y: 136; text: i18n("Recent searches"); visible: (Plasmoid.configuration.recentSearches || []).length > 0 }
            Column {
                x: 20
                y: 166
                width: parent.width - 40
                Repeater {
                    model: Plasmoid.configuration.recentSearches || []
                    Rectangle {
                        required property string modelData
                        width: parent.width
                        height: 32
                        radius: 10
                        color: recentArea.containsMouse ? popup.hover : "transparent"
                        Kirigami.Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: "search"; color: popup.muted; isMask: true }
                        Text { x: 36; anchors.verticalCenter: parent.verticalCenter; text: modelData; color: popup.text; font.pixelSize: 13 }
                        MouseArea { id: recentArea; anchors.fill: parent; hoverEnabled: true; onClicked: searchInput.text = modelData }
                    }
                }
            }
        }
        // Results: the list on the left, the details of the chosen one on the right.
        ListView {
            id: resultList
            visible: searchInput.text !== ""
            x: 20
            y: 4
            width: Math.round((parent.width - 40) * 0.52)
            height: parent.height - 16
            clip: true
            model: popup.results
            currentIndex: 0
            header: Heading { text: resultList.count > 0 ? i18n("Best match") : i18n("No results"); height: 30; leftPadding: 8; verticalAlignment: Text.AlignVCenter }
            Controls.ScrollBar.vertical: Controls.ScrollBar { }
            delegate: AppRow {
                required property int index
                required property var model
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
        Rectangle {
            visible: searchInput.text !== "" && resultList.count > 0
            x: resultList.x + resultList.width + 12
            y: 4
            width: parent.width - x - 20
            height: parent.height - 16
            radius: 12
            color: Qt.rgba(1, 1, 1, 0.04)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.08)
            readonly property int row: Math.max(0, resultList.currentIndex)
            readonly property var src: popup.results
            Column {
                anchors.centerIn: parent
                width: parent.width - 32
                spacing: 10
                Kirigami.Icon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 64
                    height: 64
                    source: parent.parent.src ? parent.parent.src.data(parent.parent.src.index(parent.parent.row, 0), Qt.DecorationRole) : ""
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: parent.parent.src ? (parent.parent.src.data(parent.parent.src.index(parent.parent.row, 0), Qt.DisplayRole) || "") : ""
                    wrapMode: Text.WordWrap
                    color: popup.text
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }
                SmallButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    label: i18n("Open")
                    chosen: true
                    onClicked: searchInput.openCurrent()
                }
            }
        }
    }

    // ---- bottom: the user, Settings, Files, Power (Windows 11 style) ----------------------------------------------
    Rectangle {
        id: bottomBar
        visible: !popup.win10 && popup.page !== "search"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: visible ? 64 : 0
        color: Qt.rgba(0, 0, 0, 0.18)
        Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.08) }
        Row {
            x: 56
            anchors.verticalCenter: parent.verticalCenter
            spacing: 12
            Rectangle {
                width: 32
                height: 32
                radius: 16
                color: "#2B2150"
                Text { anchors.centerIn: parent; text: popup.initials(kuser.fullName || kuser.loginName); color: "#FFFFFF"; font.pixelSize: 13 }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: kuser.fullName || kuser.loginName
                color: popup.text
                font.pixelSize: 13
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 56
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            IconButton { iconName: "configure"; tip: i18n("Settings"); onClicked: popup.runCommand("choutesos-settings") }
            IconButton { iconName: "folder"; tip: i18n("Files"); onClicked: popup.runCommand("dolphin") }
            IconButton { iconName: "system-shutdown"; tip: i18n("Power"); onClicked: powerMenu.popup() }
        }
    }
}
