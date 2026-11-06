/*
    ChoutesOS App Store: applications from Flathub, the Arch and ChoutesOS repositories, and
    the AUR, with their official icons and screenshots; install, open, and remove them; and
    the updates of the whole system (one ChoutesOS system update, the Flatpak applications,
    and the AUR packages). After a system update, a restart is recommended so that every
    change is applied. Follows the colours and the accent colour of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 1180
    height: 760
    minimumWidth: 960
    minimumHeight: 640
    visible: true
    color: theme.c.bg
    title: qsTr("App Store")

    // home, category, search, details, installed, updates
    property string view: backend.startPage === "updates" ? "updates" : "home"
    property string backView: "home"
    property string categoryId: "games"
    property string query: ""
    property string detailKey: ""
    property int variantIndex: 0
    property bool showLog: false

    readonly property int rev: backend.storeRevision
    readonly property var homeSections: rev >= 0 ? JSON.parse(backend.storeHome()) : []
    readonly property var categoryApps: rev >= 0 && view === "category" ? JSON.parse(backend.storeCategory(categoryId)) : []
    // Search: Flathub on the internet (ranked by Flathub); the list on this computer when
    // Flathub cannot be reached.
    readonly property var onlineApps: JSON.parse(backend.flathubResults)
    readonly property var searchApps: query === "" ? []
                                    : backend.flathubError === "" && (onlineApps.length > 0 || backend.aurSearching) ? onlineApps
                                    : (rev >= 0 ? JSON.parse(backend.storeSearch(query)) : [])
    readonly property var detail: rev >= 0 && detailKey !== "" ? JSON.parse(backend.storeDetails(detailKey)) : ({})
    readonly property var installedApps: rev >= 0 && view === "installed" ? JSON.parse(backend.storeInstalled()) : []
    readonly property var aurApps: JSON.parse(backend.aurResults)
    readonly property var categories: backend.storeCategories

    readonly property var updates: JSON.parse(backend.updates)
    readonly property var systemUpdates: updates.filter(function(u) { return u.repo === "choutesos" || u.repo === "arch"; })
    readonly property var appUpdates: updates.filter(function(u) { return u.repo === "flatpak"; })
    readonly property var aurUpdates: updates.filter(function(u) { return u.repo === "aur"; })
    readonly property bool updating: backend.task === "update" || (backend.task === "store" && backend.storeBusy === "")
    readonly property bool done: backend.taskResult.indexOf("ok: ") === 0
    readonly property bool failed: backend.taskResult.indexOf("error: ") === 0

    function openApp(key) {
        if (root.view !== "details")
            root.backView = root.view;
        root.variantIndex = 0;
        root.detailKey = key;
        root.view = "details";
        flick.contentY = 0;
    }
    function go(view, category) {
        root.view = view;
        if (category !== undefined)
            root.categoryId = category;
        flick.contentY = 0;
    }
    function sourceName(source) {
        return source === "flatpak" ? qsTr("Flathub") : source === "choutesos" ? qsTr("ChoutesOS")
             : source === "arch" ? qsTr("Arch Linux") : qsTr("AUR");
    }
    function totalBytes(list) {
        var n = 0;
        for (var i = 0; i < list.length; i++) n += list[i].bytes || 0;
        return n;
    }

    // An application icon of the catalogue, or a ChoutesOS tile when it has none.
    component AppIcon: Item {
        id: appIcon
        property string source
        property int size: 56
        width: size
        height: size
        Image {
            id: picture
            anchors.fill: parent
            source: appIcon.source
            sourceSize.width: 256
            sourceSize.height: 256
            fillMode: Image.PreserveAspectFit
            asynchronous: true
            smooth: true
            mipmap: true
            visible: status === Image.Ready
        }
        ChoutesIconTile {
            anchors.centerIn: parent
            visible: picture.status !== Image.Ready
            size: appIcon.size
            glyph: "apps"
            tone: "accent"
        }
    }

    // A small label with the source of an application.
    component SourceLabel: Rectangle {
        id: sourceLabel
        property string source
        width: sourceText.implicitWidth + 14
        height: 20
        radius: 10
        color: sourceLabel.source === "aur" ? theme.c.warningSoft : theme.c.surfaceAlt
        border.width: 1
        border.color: sourceLabel.source === "aur" ? theme.c.warningBorder : theme.c.border
        Text {
            id: sourceText
            anchors.centerIn: parent
            text: sourceLabel.source === "flatpak" ? qsTr("Flathub") : sourceLabel.source === "choutesos" ? qsTr("ChoutesOS")
                : sourceLabel.source === "arch" ? qsTr("Arch Linux") : qsTr("AUR")
            color: sourceLabel.source === "aur" ? theme.c.warningText : theme.c.textMuted
            font.family: "Inter"
            font.pixelSize: 10
            font.weight: Font.DemiBold
        }
    }

    // One application: icon, name, summary, source, and Install or Open.
    component AppCard: Rectangle {
        id: card
        property var app: ({})
        signal opened(string key)
        readonly property var variant: card.app.variants && card.app.variants.length > 0 ? card.app.variants[0] : ({})
        readonly property bool busy: backend.storeBusy !== "" && backend.storeBusy === (card.variant.source + ":" + card.variant.id)
        height: 104
        radius: 16
        color: cardArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
        border.width: 1
        border.color: cardArea.containsMouse ? theme.c.accentSoftBorder : theme.c.border
        scale: cardArea.pressed ? 0.985 : 1
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 90 } }

        MouseArea {
            id: cardArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: card.opened(card.app.key)
        }
        AppIcon {
            id: cardIcon
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            size: 56
            source: card.app.icon || ""
        }
        Column {
            anchors.left: cardIcon.right
            anchors.leftMargin: 14
            anchors.right: cardButton.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: card.app.name || ""
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: card.app.summary || ""
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                maximumLineCount: 2
                wrapMode: Text.WordWrap
                elide: Text.ElideRight
            }
            SourceLabel { source: card.variant.source || "flatpak" }
        }
        ChoutesButton {
            id: cardButton
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            compact: true
            primary: !card.app.installed && !card.busy
            active: !card.busy && (card.app.installed || backend.task === "")
            label: card.busy ? qsTr("Working…") : card.app.installed ? qsTr("Open") : qsTr("Install")
            onActivated: {
                if (card.app.installed)
                    backend.storeOpen(card.variant.source, card.variant.id);
                else
                    backend.storeInstall(card.variant.source, card.variant.id, card.app.name);
            }
        }
    }

    // A title above a group of cards.
    component SectionTitle: Text {
        width: parent ? parent.width : 0
        color: theme.c.text
        font.family: "Inter"
        font.pixelSize: 19
        font.weight: Font.Bold
        topPadding: 8
    }

    // One update in the Updates page.
    component UpdateLine: Rectangle {
        id: line
        property var item: ({})
        property bool odd: false
        width: parent ? parent.width : 0
        height: 56
        color: line.odd ? theme.c.surfaceAlt : "transparent"
        ChoutesIconTile {
            id: lineIcon
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            size: 32
            glyph: line.item.glyph || "package"
            tone: line.item.repo === "choutesos" ? "accent" : "neutral"
        }
        Column {
            anchors.left: lineIcon.right
            anchors.leftMargin: 12
            anchors.right: lineVersions.left
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text {
                width: parent.width
                text: line.item.name || ""
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: (line.item.notes || "") !== "" ? line.item.notes : (line.item.description || line.item.category || "")
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
        Text {
            id: lineVersions
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            text: (line.item.old || "") !== "" ? (line.item.old + "  →  " + (line.item.new || "")) : (line.item.new || "")
            color: theme.c.textFaint
            font.family: "JetBrains Mono"
            font.pixelSize: 11
        }
    }

    // A group of updates with its name and size.
    component UpdateGroup: Rectangle {
        id: group
        property string title
        property string subtitle
        property string glyph
        property var items: []
        width: parent ? parent.width : 0
        visible: group.items.length > 0
        height: group.items.length > 0 ? groupHead.height + groupList.height + 8 : 0
        radius: 16
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        clip: true
        Item {
            id: groupHead
            width: parent.width
            height: 68
            ChoutesIconTile {
                id: groupIcon
                x: 18
                anchors.verticalCenter: parent.verticalCenter
                size: 40
                glyph: group.glyph
                tone: "accent"
            }
            Column {
                anchors.left: groupIcon.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 18
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                Text {
                    text: group.title
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    text: group.subtitle
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }
        }
        Column {
            id: groupList
            anchors.top: groupHead.bottom
            width: parent.width
            Rectangle { width: parent.width; height: 1; color: theme.c.divider }
            Repeater {
                model: group.items.length > 30 ? group.items.slice(0, 30) : group.items
                UpdateLine {
                    required property var modelData
                    required property int index
                    width: groupList.width
                    item: modelData
                    odd: index % 2 === 1
                }
            }
            Text {
                visible: group.items.length > 30
                x: 18
                height: 32
                verticalAlignment: Text.AlignVCenter
                text: qsTr("and %n more", "", group.items.length - 30)
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
            }
        }
    }

    // Sidebar --------------------------------------------------------------------------------
    readonly property var navItems: [
        { view: "home", category: "", title: qsTr("Discover"), glyph: "store" },
        { view: "category", category: "games", title: qsTr("Games"), glyph: "gamepad" },
        { view: "category", category: "create", title: qsTr("Create"), glyph: "sparkles" },
        { view: "category", category: "work", title: qsTr("Work"), glyph: "layers" },
        { view: "category", category: "internet", title: qsTr("Internet"), glyph: "globe" },
        { view: "category", category: "develop", title: qsTr("Develop"), glyph: "code" },
        { view: "category", category: "learn", title: qsTr("Learn"), glyph: "info" },
        { view: "category", category: "utilities", title: qsTr("Utilities"), glyph: "settings" },
        { view: "installed", category: "", title: qsTr("Installed"), glyph: "apps" },
        { view: "updates", category: "", title: qsTr("Updates"), glyph: "download" }
    ]
    readonly property int navIndex: {
        var v = root.view === "details" ? root.backView : root.view;
        for (var i = 0; i < navItems.length; i++)
            if (navItems[i].view === v && (v !== "category" || navItems[i].category === root.categoryId))
                return i;
        return -1;
    }

    Rectangle {
        id: sidebar
        width: 236
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: theme.c.sidebar
        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: theme.c.divider }
        Row {
            id: brand
            x: 24
            y: 28
            spacing: 12
            ChoutesIconTile {
                size: 40
                glyph: "store"
                tone: "accent"
            }
            Column {
                anchors.verticalCenter: parent.verticalCenter
                Text {
                    text: qsTr("App Store")
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 17
                    font.weight: Font.Bold
                }
                Text {
                    text: "ChoutesOS"
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
        }
        Item {
            id: nav
            anchors.top: brand.bottom
            anchors.topMargin: 26
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            height: root.navItems.length * 42 + 16
            Rectangle {
                width: parent.width
                height: 38
                radius: 11
                visible: root.navIndex >= 0
                y: root.navIndex * 42 + (root.navIndex >= 8 ? 16 : 0)
                color: theme.c.accentSoft
                border.width: 1
                border.color: theme.c.accentSoftBorder
                Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
            }
            Rectangle {
                x: 12
                y: 8 * 42 + 6
                width: parent.width - 24
                height: 1
                color: theme.c.divider
            }
            Repeater {
                model: root.navItems
                Item {
                    id: navItem
                    required property var modelData
                    required property int index
                    readonly property bool current: index === root.navIndex
                    y: index * 42 + (index >= 8 ? 16 : 0)
                    width: nav.width
                    height: 38
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: theme.c.surfaceHover
                        opacity: navArea.containsMouse && !navItem.current ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                    }
                    ChoutesGlyph {
                        id: navGlyph
                        x: 14
                        anchors.verticalCenter: parent.verticalCenter
                        size: 17
                        name: navItem.modelData.glyph
                        color: navItem.current ? theme.c.accentText : theme.c.textMuted
                    }
                    Text {
                        anchors.left: navGlyph.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: navItem.modelData.title
                        color: navItem.current ? theme.c.accentText : theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: navItem.current ? Font.DemiBold : Font.Medium
                    }
                    // Number of waiting updates.
                    Rectangle {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        visible: navItem.modelData.view === "updates" && root.updates.length > 0
                        width: Math.max(22, countText.implicitWidth + 12)
                        height: 20
                        radius: 10
                        color: theme.c.accent
                        Text {
                            id: countText
                            anchors.centerIn: parent
                            text: root.updates.length
                            color: theme.c.onAccent
                            font.family: "Inter"
                            font.pixelSize: 11
                            font.weight: Font.Bold
                        }
                    }
                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.go(navItem.modelData.view, navItem.modelData.category || undefined)
                    }
                }
            }
        }
    }

    // Search bar -----------------------------------------------------------------------------
    Rectangle {
        id: topBar
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: parent.top
        height: 76
        color: theme.c.bg
        Rectangle {
            id: searchBox
            anchors.left: parent.left
            anchors.leftMargin: 36
            anchors.right: parent.right
            anchors.rightMargin: 36
            anchors.verticalCenter: parent.verticalCenter
            height: 44
            radius: 22
            color: theme.c.surface
            border.width: searchInput.activeFocus ? 2 : 1
            border.color: searchInput.activeFocus ? theme.c.accent : theme.c.border
            Behavior on border.color { ColorAnimation { duration: 140 } }
            ChoutesGlyph {
                id: searchGlyph
                x: 16
                anchors.verticalCenter: parent.verticalCenter
                size: 18
                name: "search"
                color: theme.c.textFaint
            }
            TextInput {
                id: searchInput
                anchors.left: searchGlyph.right
                anchors.leftMargin: 10
                anchors.right: clearSearch.left
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                color: theme.c.text
                selectionColor: theme.c.accent
                selectedTextColor: theme.c.onAccent
                font.family: "Inter"
                font.pixelSize: 14
                clip: true
                onTextChanged: searchTimer.restart()
                Keys.onEscapePressed: text = ""
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: searchInput.text === ""
                    text: qsTr("Search applications and games")
                    color: theme.c.textFaint
                    font: searchInput.font
                }
            }
            ChoutesGlyph {
                id: clearSearch
                anchors.right: parent.right
                anchors.rightMargin: 16
                anchors.verticalCenter: parent.verticalCenter
                size: 16
                name: "close"
                color: clearArea.containsMouse ? theme.c.text : theme.c.textFaint
                visible: searchInput.text !== ""
                MouseArea {
                    id: clearArea
                    anchors.fill: parent
                    anchors.margins: -8
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: searchInput.text = ""
                }
            }
            Timer {
                id: searchTimer
                interval: 300
                onTriggered: {
                    var text = searchInput.text.trim();
                    root.query = text;
                    backend.searchOnline(text);
                    if (text !== "")
                        root.go("search");
                    else if (root.view === "search")
                        root.go("home");
                }
            }
        }
    }

    // Content --------------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: topBar.bottom
        anchors.bottom: taskBar.top
        contentHeight: content.height + 48
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 36
            y: 4
            width: flick.width - 72
            spacing: 16
            readonly property int columns: Math.max(1, Math.floor((width + 14) / 324))
            readonly property real cardWidth: (width - (columns - 1) * 14) / columns

            // The catalogue is being read, or is not there yet.
            Column {
                width: parent.width
                visible: backend.storeState !== "ready" && (root.view === "home" || root.view === "category")
                spacing: 16
                topPadding: 80
                ChoutesIconTile {
                    anchors.horizontalCenter: parent.horizontalCenter
                    size: 76
                    glyph: backend.storeState === "loading" ? "refresh" : "store"
                    tone: "accent"
                    spinning: backend.storeState === "loading"
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: backend.storeState === "loading" ? qsTr("Loading the applications…")
                                                           : qsTr("The list of applications is not downloaded yet")
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }
                Text {
                    width: parent.width
                    visible: backend.storeState === "empty"
                    horizontalAlignment: Text.AlignHCenter
                    text: backend.task === "store" ? qsTr("Downloading the list of Flathub applications. It takes about a minute.")
                                                   : qsTr("Connect to the internet and download it. It takes about a minute. Search works already.")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
                ChoutesButton {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: backend.storeState === "empty"
                    primary: true
                    glyph: "download"
                    label: qsTr("Download the list")
                    active: backend.task === ""
                    onActivated: backend.refreshCatalog()
                }
            }

            // Discover: a large featured application, then groups.
            Column {
                width: parent.width
                visible: root.view === "home" && backend.storeState === "ready"
                spacing: 16
                Rectangle {
                    id: hero
                    readonly property var app: root.homeSections.length > 0 && root.homeSections[0].apps.length > 0
                                               ? root.homeSections[0].apps[0] : null
                    width: parent.width
                    height: 210
                    radius: 22
                    visible: app !== null
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: theme.c.heroTop }
                        GradientStop { position: 1.0; color: theme.c.supportEnd }
                    }
                    border.width: 1
                    border.color: theme.c.accentSoftBorder
                    AppIcon {
                        id: heroIcon
                        x: 36
                        anchors.verticalCenter: parent.verticalCenter
                        size: 112
                        source: hero.app ? (hero.app.icon || "") : ""
                    }
                    Column {
                        anchors.left: heroIcon.right
                        anchors.leftMargin: 28
                        anchors.right: parent.right
                        anchors.rightMargin: 36
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        Text {
                            text: qsTr("Editor's pick")
                            color: theme.c.accentText
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 1
                            font.capitalization: Font.AllUppercase
                        }
                        Text {
                            width: parent.width
                            text: hero.app ? hero.app.name : ""
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 30
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: hero.app ? hero.app.summary : ""
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 15
                            elide: Text.ElideRight
                        }
                        ChoutesButton {
                            primary: true
                            label: qsTr("View")
                            glyph: "arrowRight"
                            onActivated: if (hero.app) root.openApp(hero.app.key)
                        }
                    }
                }
                Repeater {
                    model: root.homeSections
                    Column {
                        id: section
                        required property var modelData
                        width: content.width
                        spacing: 12
                        Item {
                            width: parent.width
                            height: 36
                            SectionTitle {
                                anchors.verticalCenter: parent.verticalCenter
                                text: section.modelData.title
                            }
                            Text {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                visible: section.modelData.id !== "featured"
                                text: qsTr("See all")
                                color: seeAll.containsMouse ? theme.c.text : theme.c.accentText
                                font.family: "Inter"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                                MouseArea {
                                    id: seeAll
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.go("category", section.modelData.id)
                                }
                            }
                        }
                        Flow {
                            width: parent.width
                            spacing: 14
                            Repeater {
                                model: section.modelData.apps
                                AppCard {
                                    required property var modelData
                                    width: content.cardWidth
                                    app: modelData
                                    onOpened: (key) => root.openApp(key)
                                }
                            }
                        }
                    }
                }
            }

            // A category, search results, or the installed applications.
            Column {
                width: parent.width
                visible: (root.view === "category" || root.view === "search" || root.view === "installed")
                         && (backend.storeState === "ready" || root.view !== "category")
                spacing: 14
                Text {
                    width: parent.width
                    text: {
                        if (root.view === "installed")
                            return qsTr("Installed");
                        if (root.view === "search")
                            return qsTr("Results for “%1”").arg(root.query);
                        for (var i = 0; i < root.categories.length; i++)
                            if (root.categories[i].id === root.categoryId)
                                return root.categories[i].title;
                        return "";
                    }
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 26
                    font.weight: Font.Bold
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width
                    readonly property var list: root.view === "installed" ? root.installedApps
                                              : root.view === "search" ? root.searchApps : root.categoryApps
                    visible: list.length === 0 || (root.view === "search" && backend.aurSearching && list.length === 0)
                    text: root.view === "search" ? (backend.aurSearching ? qsTr("Searching Flathub and the AUR…")
                                                                         : qsTr("No application of Flathub matches. See the AUR below."))
                        : root.view === "installed" ? qsTr("No application is installed from the App Store yet.")
                        : qsTr("No applications in this category.")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
                Flow {
                    width: parent.width
                    spacing: 14
                    Repeater {
                        model: root.view === "installed" ? root.installedApps
                             : root.view === "search" ? root.searchApps : root.categoryApps
                        AppCard {
                            required property var modelData
                            width: content.cardWidth
                            app: modelData
                            onOpened: (key) => root.openApp(key)
                        }
                    }
                }
                // AUR packages of the search: built from source by the community.
                Column {
                    width: parent.width
                    visible: root.view === "search" && (root.aurApps.length > 0 || backend.aurSearching || backend.aurError !== "")
                    spacing: 10
                    SectionTitle { text: qsTr("From the AUR") }
                    Text {
                        width: parent.width
                        text: backend.aurSearching ? qsTr("Searching the AUR…")
                            : backend.aurError !== "" ? backend.aurError
                            : qsTr("Packages made by the Arch community and not checked by ChoutesOS. They are built on this computer; your password is asked before they are installed.")
                        color: backend.aurError !== "" ? theme.c.warningText : theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                    Flow {
                        width: parent.width
                        spacing: 14
                        Repeater {
                            model: root.aurApps
                            AppCard {
                                required property var modelData
                                width: content.cardWidth
                                app: ({ key: "aur:" + modelData.name, name: modelData.name, summary: modelData.summary,
                                        icon: "", installed: false,
                                        variants: [{ source: "aur", id: modelData.name, version: modelData.version, installed: false }] })
                                onOpened: (key) => root.openApp(key)
                            }
                        }
                    }
                }
            }

            // Details of one application.
            Column {
                id: details
                width: parent.width
                visible: root.view === "details"
                spacing: 18
                readonly property var variants: root.detail.variants || []
                readonly property var variant: variants.length > 0 ? variants[Math.min(root.variantIndex, variants.length - 1)] : ({})
                readonly property bool busy: backend.storeBusy !== "" && backend.storeBusy === (variant.source + ":" + variant.id)

                ChoutesButton {
                    compact: true
                    label: qsTr("Back")
                    glyph: "home"
                    onActivated: root.go(root.backView)
                }
                Item {
                    width: parent.width
                    height: 128
                    AppIcon {
                        id: detailIcon
                        size: 112
                        anchors.verticalCenter: parent.verticalCenter
                        source: root.detail.icon || ""
                    }
                    Column {
                        anchors.left: detailIcon.right
                        anchors.leftMargin: 24
                        anchors.right: detailButtons.left
                        anchors.rightMargin: 20
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Text {
                            width: parent.width
                            text: root.detail.name || ""
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 28
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: root.detail.summary || ""
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 14
                            elide: Text.ElideRight
                        }
                        Row {
                            spacing: 8
                            ChoutesBadge {
                                visible: (root.detail.developer || "") !== ""
                                text: root.detail.developer || ""
                                tone: "neutral"
                            }
                            ChoutesBadge {
                                visible: !!root.detail.verified
                                text: qsTr("Verified")
                                tone: "success"
                            }
                            ChoutesBadge {
                                visible: !!details.variant.installed
                                text: qsTr("Installed")
                                tone: "accent"
                            }
                        }
                    }
                    Row {
                        id: detailButtons
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10
                        ChoutesButton {
                            visible: !!details.variant.installed && backend.storeCanRemove(details.variant.source || "", details.variant.id || "")
                            label: qsTr("Remove")
                            active: backend.task === ""
                            onActivated: backend.storeRemove(details.variant.source, details.variant.id, root.detail.name || "")
                        }
                        ChoutesButton {
                            primary: true
                            glyph: details.variant.installed ? "rocket" : "download"
                            label: details.busy ? qsTr("Working…") : details.variant.installed ? qsTr("Open") : qsTr("Install")
                            active: !details.busy && (!!details.variant.installed || backend.task === "")
                            onActivated: {
                                if (details.variant.installed)
                                    backend.storeOpen(details.variant.source, details.variant.id);
                                else
                                    backend.storeInstall(details.variant.source, details.variant.id, root.detail.name || "");
                            }
                        }
                    }
                }
                // Sources: the same application from Flathub, the Arch repositories, or the AUR.
                Row {
                    spacing: 8
                    visible: details.variants.length > 1
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("Install from")
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }
                    Repeater {
                        model: details.variants
                        Rectangle {
                            id: chip
                            required property var modelData
                            required property int index
                            readonly property bool current: index === Math.min(root.variantIndex, details.variants.length - 1)
                            width: chipText.implicitWidth + 24
                            height: 30
                            radius: 15
                            color: current ? theme.c.accentSoft : chipArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
                            border.width: 1
                            border.color: current ? theme.c.accentSoftBorder : theme.c.border
                            Text {
                                id: chipText
                                anchors.centerIn: parent
                                text: root.sourceName(chip.modelData.source) + (chip.modelData.installed ? " ✓" : "")
                                color: chip.current ? theme.c.accentText : theme.c.textMuted
                                font.family: "Inter"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            MouseArea {
                                id: chipArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.variantIndex = chip.index
                            }
                        }
                    }
                }
                // AUR: a warning before building packages of the community.
                Rectangle {
                    width: parent.width
                    visible: details.variant.source === "aur"
                    height: aurNote.implicitHeight + 24
                    radius: 12
                    color: theme.c.warningSoft
                    border.width: 1
                    border.color: theme.c.warningBorder
                    Text {
                        id: aurNote
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 32
                        text: qsTr("This package comes from the AUR, made by the Arch community and not checked by ChoutesOS. It is built on this computer, which takes a few minutes; your password is asked before it is installed. Install it only if you trust it.")
                        color: theme.c.warningText
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
                // Screenshots.
                ListView {
                    id: shots
                    width: parent.width
                    height: (root.detail.screenshots || []).length > 0 ? 340 : 0
                    visible: height > 0
                    orientation: ListView.Horizontal
                    spacing: 14
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.detail.screenshots || []
                    delegate: Rectangle {
                        id: shot
                        required property string modelData
                        width: 560
                        height: shots.height
                        radius: 14
                        color: theme.c.surfaceAlt
                        border.width: 1
                        border.color: theme.c.border
                        clip: true
                        Image {
                            id: shotImage
                            anchors.fill: parent
                            anchors.margins: 1
                            source: shot.modelData
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            smooth: true
                            mipmap: true
                            sourceSize.width: 1120
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: shotImage.status !== Image.Ready
                            text: shotImage.status === Image.Loading ? qsTr("Loading…") : qsTr("No picture")
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                    }
                }
                SectionTitle {
                    visible: (root.detail.description || "") !== ""
                    text: qsTr("About")
                }
                Text {
                    width: parent.width
                    visible: text !== ""
                    text: root.detail.description || ""
                    textFormat: Text.PlainText
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 14
                    lineHeight: 1.3
                    wrapMode: Text.WordWrap
                }
                // Facts.
                Flow {
                    width: parent.width
                    spacing: 12
                    Repeater {
                        model: [
                            { label: qsTr("Version"), value: details.variant.version || root.detail.version || "" },
                            { label: qsTr("Source"), value: details.variant.source ? root.sourceName(details.variant.source) : "" },
                            { label: qsTr("Package"), value: details.variant.id || "" },
                            { label: qsTr("License"), value: (root.detail.license || "").replace("LicenseRef-proprietary", qsTr("Proprietary")) }
                        ]
                        Rectangle {
                            id: fact
                            required property var modelData
                            visible: fact.modelData.value !== ""
                            width: Math.min(content.width, Math.max(160, factValue.implicitWidth + 32))
                            height: 62
                            radius: 12
                            color: theme.c.surface
                            border.width: 1
                            border.color: theme.c.border
                            Column {
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 3
                                Text {
                                    text: fact.modelData.label
                                    color: theme.c.textFaint
                                    font.family: "Inter"
                                    font.pixelSize: 11
                                    font.weight: Font.Bold
                                    font.capitalization: Font.AllUppercase
                                }
                                Text {
                                    id: factValue
                                    width: Math.min(implicitWidth, content.width - 32)
                                    text: fact.modelData.value
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 13
                                    font.weight: Font.Medium
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
                ChoutesButton {
                    visible: (root.detail.homepage || "") !== ""
                    label: qsTr("Website")
                    glyph: "globe"
                    onActivated: backend.openUrl(root.detail.homepage)
                }
            }

            // Updates of the whole system.
            Column {
                width: parent.width
                visible: root.view === "updates"
                spacing: 16
                Rectangle {
                    width: parent.width
                    height: 112
                    radius: 20
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: theme.c.heroTop }
                        GradientStop { position: 1.0; color: theme.c.surface }
                    }
                    border.width: 1
                    border.color: theme.c.accentSoftBorder
                    ChoutesIconTile {
                        id: stateTile
                        x: 24
                        anchors.verticalCenter: parent.verticalCenter
                        size: 58
                        tone: backend.checkError !== "" || root.failed ? "warning"
                            : root.updates.length === 0 && !backend.checking ? "success" : "accent"
                        glyph: backend.checkError !== "" || root.failed ? "alert" : backend.checking ? "refresh"
                             : root.updates.length === 0 ? "check" : "download"
                        spinning: backend.checking
                    }
                    Column {
                        anchors.left: stateTile.right
                        anchors.leftMargin: 18
                        anchors.right: checkButton.left
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 5
                        Text {
                            width: parent.width
                            text: backend.checking ? qsTr("Checking for updates…")
                                : root.updating ? qsTr("Installing updates…")
                                : root.updates.length > 0 ? qsTr("%n update(s) available", "", root.updates.length)
                                : backend.checkError !== "" ? qsTr("Could not check for updates")
                                : qsTr("Everything is up to date")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 21
                            font.weight: Font.Bold
                            elide: Text.ElideRight
                        }
                        Text {
                            width: parent.width
                            text: backend.checkError !== "" ? backend.checkError
                                : (backend.checkedAt !== "" ? qsTr("Last checked: %1").arg(backend.checkedAt)
                                                            : qsTr("Updates are checked in the background at every start; a notification tells you about new ones."))
                                  + (root.totalBytes(root.updates) > 0 ? "  ·  " + qsTr("%1 to download").arg(backend.sizeText(root.totalBytes(root.updates))) : "")
                            color: backend.checkError !== "" ? theme.c.warningText : theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }
                    }
                    ChoutesButton {
                        id: checkButton
                        anchors.right: parent.right
                        anchors.rightMargin: 24
                        anchors.verticalCenter: parent.verticalCenter
                        label: qsTr("Check Now")
                        glyph: "refresh"
                        active: backend.task === "" && !backend.checking
                        onActivated: backend.checkNow()
                    }
                }

                // Result of the update: a restart applies every change.
                Rectangle {
                    width: parent.width
                    visible: backend.taskResult !== "" && backend.task === ""
                    height: resultRow.implicitHeight + 32
                    radius: 16
                    color: root.done ? theme.c.successSoft : theme.c.warningSoft
                    border.width: 1
                    border.color: root.done ? theme.c.successBorder : theme.c.warningBorder
                    Row {
                        id: resultRow
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 36
                        spacing: 14
                        ChoutesGlyph {
                            anchors.verticalCenter: parent.verticalCenter
                            size: 22
                            name: root.done ? "check" : "alert"
                            color: root.done ? theme.c.successText : theme.c.warningText
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 22 - 14 - (restartButton.visible ? restartButton.width + 14 : 0)
                            spacing: 3
                            Text {
                                width: parent.width
                                text: backend.taskResult.replace(/^(ok|error): /, "")
                                color: root.done ? theme.c.successText : theme.c.warningText
                                font.family: "Inter"
                                font.pixelSize: 14
                                font.weight: Font.DemiBold
                                wrapMode: Text.WordWrap
                            }
                            Text {
                                width: parent.width
                                visible: root.done && backend.restartNeeded
                                text: qsTr("Restart the computer now so that every change of the update is applied.")
                                color: theme.c.successText
                                font.family: "Inter"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                        ChoutesButton {
                            id: restartButton
                            anchors.verticalCenter: parent.verticalCenter
                            visible: root.done && backend.restartNeeded
                            primary: true
                            label: qsTr("Restart Now")
                            glyph: "power"
                            onActivated: backend.restartComputer()
                        }
                    }
                }

                UpdateGroup {
                    title: qsTr("ChoutesOS system update")
                    subtitle: qsTr("%n package(s) of ChoutesOS and Arch Linux, installed together", "", root.systemUpdates.length)
                              + (root.totalBytes(root.systemUpdates) > 0 ? "  ·  " + backend.sizeText(root.totalBytes(root.systemUpdates)) : "")
                    glyph: "sparkles"
                    items: root.systemUpdates
                }
                UpdateGroup {
                    title: qsTr("Applications")
                    subtitle: qsTr("%n Flatpak update(s) from Flathub", "", root.appUpdates.length)
                              + (root.totalBytes(root.appUpdates) > 0 ? "  ·  " + backend.sizeText(root.totalBytes(root.appUpdates)) : "")
                    glyph: "apps"
                    items: root.appUpdates
                }
                UpdateGroup {
                    title: qsTr("AUR packages")
                    subtitle: qsTr("%n package(s), built on this computer after the other updates", "", root.aurUpdates.length)
                    glyph: "package"
                    items: root.aurUpdates
                }
                Row {
                    width: parent.width
                    visible: root.updates.length > 0
                    spacing: 10
                    ChoutesGlyph {
                        size: 16
                        name: "shield"
                        color: theme.c.textFaint
                    }
                    Text {
                        width: parent.width - 26
                        text: qsTr("ChoutesOS and Arch are always updated together, the safe way. On Btrfs, a snapshot is saved before and after the update, so it can be undone with Btrfs Assistant. A restart is recommended afterwards.")
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
                ChoutesButton {
                    visible: root.updates.length > 0
                    primary: true
                    glyph: "download"
                    label: qsTr("Update All (%1)").arg(root.updates.length)
                    active: backend.task === "" && !backend.checking
                    onActivated: {
                        root.showLog = false;
                        backend.updateEverything(root.systemUpdates.length > 0, root.appUpdates.length > 0, root.aurUpdates.length > 0);
                    }
                }
            }
        }
    }

    // Progress of an installation or an update -----------------------------------------------
    Rectangle {
        id: taskBar
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: backend.task !== "" ? taskColumn.implicitHeight + 28 : 0
        visible: height > 0
        color: theme.c.surface
        clip: true
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        Rectangle { width: parent.width; height: 1; color: theme.c.divider }
        Column {
            id: taskColumn
            x: 36
            y: 14
            width: parent.width - 72
            spacing: 8
            Item {
                width: parent.width
                height: 20
                Text {
                    anchors.left: parent.left
                    anchors.right: logToggle.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    text: backend.taskStatus
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Text {
                    id: logToggle
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.showLog ? qsTr("Hide details") : qsTr("Show details")
                    color: logArea.containsMouse ? theme.c.text : theme.c.accentText
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    MouseArea {
                        id: logArea
                        anchors.fill: parent
                        anchors.margins: -6
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.showLog = !root.showLog
                    }
                }
            }
            ChoutesProgress {
                width: parent.width
                height: 6
            }
            Rectangle {
                width: parent.width
                height: root.showLog ? Math.min(160, logText.implicitHeight + 20) : 0
                visible: height > 0
                radius: 10
                color: theme.c.codeBg
                clip: true
                Text {
                    id: logText
                    x: 10
                    y: 10
                    width: parent.width - 20
                    text: backend.taskLog
                    color: theme.c.codeText
                    font.family: "JetBrains Mono"
                    font.pixelSize: 11
                    wrapMode: Text.WrapAnywhere
                }
            }
        }
    }

    // A message after installing or removing an application (not for updates).
    Rectangle {
        id: toast
        readonly property bool shown: backend.task === "" && backend.taskResult !== "" && root.view !== "updates"
        anchors.horizontalCenter: flick.horizontalCenter
        y: shown ? root.height - height - 24 : root.height + 8
        width: Math.min(flick.width - 72, toastText.implicitWidth + 48)
        height: 46
        radius: 23
        color: root.done ? theme.c.successSoft : theme.c.warningSoft
        border.width: 1
        border.color: root.done ? theme.c.successBorder : theme.c.warningBorder
        opacity: shown ? 1 : 0
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Text {
            id: toastText
            anchors.centerIn: parent
            width: Math.min(implicitWidth, parent.width - 32)
            text: backend.taskResult.replace(/^(ok|error): /, "")
            color: root.done ? theme.c.successText : theme.c.warningText
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
    }
}
