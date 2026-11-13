/*
    Welcome to Choutes Project: a short tour after the installation. Six steps: hello, how the
    computer is used (everyday, gaming, or automatic), the look (dark or light and an accent
    colour), keeping the system in shape (updates, drivers, cleaning, Windows programs), apps
    and games, and where to get help. Every choice works at once and can be changed later.
    Follows the colours and the accent colour of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 1000
    height: 680
    minimumWidth: 880
    minimumHeight: 600
    visible: true
    color: theme.c.bg
    title: qsTr("Welcome to Choutes Project")

    // The steps of the tour (the same names as WELCOME_PAGES of choutesos-apps).
    readonly property var pageNames: ["welcome", "performance", "look", "system", "apps", "done"]
    readonly property var pageTitles: [qsTr("Hello"), qsTr("Performance"), qsTr("Style"),
                                       qsTr("Upkeep"), qsTr("Apps & games"), qsTr("Ready")]
    property int page: Math.max(0, pageNames.indexOf(backend.startPage))
    readonly property bool lastPage: page === pageNames.length - 1
    readonly property var applications: JSON.parse(backend.applications)
    readonly property var info: JSON.parse(backend.systemInfo)
    readonly property var summary: JSON.parse(backend.updateSummary)

    function next() { if (!lastPage) page++; else root.close(); }
    function back() { if (page > 0) page--; }

    // Text styles --------------------------------------------------------------------------
    component Eyebrow: Text {
        color: theme.c.accentText
        font.family: "Inter"
        font.pixelSize: 12
        font.weight: Font.Bold
        font.letterSpacing: 1.4
        font.capitalization: Font.AllUppercase
    }
    component Heading: Text {
        width: parent ? parent.width : 0
        color: theme.c.text
        font.family: "Inter"
        font.pixelSize: 30
        font.weight: Font.Bold
        lineHeight: 1.1
        wrapMode: Text.WordWrap
    }
    component Body: Text {
        width: parent ? parent.width : 0
        color: theme.c.textMuted
        font.family: "Inter"
        font.pixelSize: 14
        lineHeight: 1.35
        wrapMode: Text.WordWrap
    }

    // The mascot of Choutes Project, moving (frames of /usr/share/choutesos/mascot).
    component Mascot: AnimatedSprite {
        property string mood: "wave"
        width: Math.round(height * 220 / 340)
        source: "file:///usr/share/choutesos/mascot/" + mood + "-frames.png"
        frameCount: mood === "walk" ? 16 : mood === "celebrate" ? 26 : 24
        frameWidth: 220
        frameHeight: 340
        frameDuration: mood === "celebrate" ? 70 : 80
        loops: AnimatedSprite.Infinite
        interpolate: false
        smooth: true
    }

    // A large choice: icon, title, text, and a ring when it is chosen.
    component ChoiceCard: Rectangle {
        id: choice
        property string glyph
        property string title
        property string text
        property string badge
        property bool chosen: false
        signal picked()
        height: Math.max(196, cardColumn.implicitHeight + 40)
        radius: 18
        color: chosen ? theme.c.accentSoft : (cardArea.containsMouse ? theme.c.surfaceHover : theme.c.surface)
        border.width: chosen ? 2 : 1
        border.color: chosen ? theme.c.accent : theme.c.border
        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }
        scale: cardArea.pressed ? 0.985 : 1
        Behavior on scale { NumberAnimation { duration: 90 } }

        Column {
            id: cardColumn
            x: 20
            y: 20
            width: parent.width - 40
            spacing: 10
            Row {
                width: parent.width
                ChoutesIconTile {
                    size: 48
                    glyph: choice.glyph
                    tone: choice.chosen ? "accent" : "neutral"
                }
                Item { width: parent.width - 48 - selectRing.width; height: 1 }
                Rectangle {
                    id: selectRing
                    width: 22
                    height: 22
                    radius: 11
                    color: choice.chosen ? theme.c.accent : "transparent"
                    border.width: choice.chosen ? 0 : 1.5
                    border.color: theme.c.checkBorder
                    ChoutesGlyph {
                        anchors.centerIn: parent
                        visible: choice.chosen
                        name: "check"
                        size: 14
                        color: theme.c.onAccent
                    }
                }
            }
            Item { width: 1; height: 4 }
            Row {
                spacing: 8
                Text {
                    text: choice.title
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                }
                ChoutesBadge {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: choice.badge !== ""
                    text: choice.badge
                    tone: "accent"
                }
            }
            Text {
                width: parent.width
                text: choice.text
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                lineHeight: 1.3
                wrapMode: Text.WordWrap
            }
        }
        MouseArea {
            id: cardArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: choice.picked()
        }
    }

    // A row with an icon, a title, a status text, and a button.
    component TaskRow: Rectangle {
        id: task
        property string glyph
        property string iconName
        property string title
        property string text
        property string tone: "neutral"
        property string action
        property bool primary: false
        signal triggered()
        width: parent ? parent.width : 0
        height: Math.max(76, taskText.implicitHeight + 32)
        radius: 16
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        ChoutesIconTile {
            id: taskIcon
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            size: 44
            glyph: task.glyph
            iconName: task.iconName
            tone: task.tone
        }
        Column {
            id: taskText
            anchors.left: taskIcon.right
            anchors.leftMargin: 14
            anchors.right: taskButton.left
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Text {
                width: parent.width
                text: task.title
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: task.text
                color: task.tone === "warning" ? theme.c.warningText : task.tone === "success" ? theme.c.successText : theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }
        ChoutesButton {
            id: taskButton
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            visible: task.action !== ""
            label: task.action
            primary: task.primary
            compact: true
            onActivated: task.triggered()
        }
    }

    // A small tile for an application.
    component AppTile: Rectangle {
        id: tile
        property string glyph
        property string iconName
        property string title
        property string text
        signal triggered()
        height: 132
        radius: 16
        color: tileArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
        border.width: 1
        border.color: tileArea.containsMouse ? theme.c.borderStrong : theme.c.border
        Behavior on color { ColorAnimation { duration: 140 } }
        Column {
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 8
            ChoutesIconTile {
                size: 44
                // The real icon of the application when there is one, else a line icon.
                glyph: tile.iconName !== "" ? "" : tile.glyph
                iconName: tile.iconName
                tone: tile.iconName !== "" ? "neutral" : "accent"
            }
            Text {
                width: parent.width
                text: tile.title
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }
            Text {
                width: parent.width
                text: tile.text
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }
        MouseArea {
            id: tileArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: tile.triggered()
        }
    }

    // Top: the name and the steps -----------------------------------------------------------
    Rectangle {
        id: top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: 64
        color: theme.c.bg
        Row {
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: 28
                height: 28
                source: "file:///usr/share/icons/hicolor/scalable/apps/choutesos-welcome.svg"
                sourceSize.width: 56
                sourceSize.height: 56
                smooth: true
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Welcome")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }
        }
        // Steps: a pill for every step; the current one is wide and in the accent colour.
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6
            Repeater {
                model: root.pageNames.length
                delegate: Rectangle {
                    required property int index
                    anchors.verticalCenter: parent.verticalCenter
                    width: index === root.page ? 28 : 8
                    height: 8
                    radius: 4
                    color: index <= root.page ? theme.c.accent : theme.c.track
                    Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 220 } }
                    MouseArea {
                        anchors.fill: parent
                        anchors.margins: -6
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.page = parent.index
                    }
                }
            }
        }
    }

    // The steps --------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: top.bottom
        anchors.bottom: bottom.top
        contentHeight: Math.max(height, pages.height + 40)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Item {
            id: pages
            x: 48
            y: 12
            width: flick.width - 96
            height: Math.max(flick.height - 40, current.height)
            readonly property Item current: [p0, p1, p2, p3, p4, p5][root.page]

            // 1. Hello --------------------------------------------------------------------
            Item {
                id: p0
                width: parent.width
                height: Math.max(440, helloText.height)
                visible: root.page === 0
                Rectangle {
                    id: helloGlow
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(300, parent.width * 0.34)
                    height: width
                    radius: width / 2
                    color: theme.c.accentSoft
                    Mascot {
                        anchors.centerIn: parent
                        height: parent.height * 0.82
                        mood: "wave"
                        running: root.page === 0 && root.visible
                    }
                }
                Column {
                    id: helloText
                    anchors.left: helloGlow.right
                    anchors.leftMargin: 48
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14
                    Eyebrow { text: root.info.version !== "" ? qsTr("Choutes Project %1").arg(root.info.version) : "Choutes Project" }
                    Heading { text: qsTr("Hi there, welcome aboard!") }
                    Body { text: qsTr("Let's set up a few things together. It takes about a minute, and you can change every choice later in System Settings.") }
                    Flow {
                        width: parent.width
                        spacing: 8
                        Repeater {
                            model: [root.info.cpu, root.info.gpu, root.info.memory !== "" ? qsTr("%1 memory").arg(root.info.memory) : ""]
                            delegate: Rectangle {
                                required property string modelData
                                visible: modelData !== ""
                                width: chipText.implicitWidth + 24
                                height: 30
                                radius: 15
                                color: theme.c.surface
                                border.width: 1
                                border.color: theme.c.border
                                Text {
                                    id: chipText
                                    anchors.centerIn: parent
                                    text: parent.modelData
                                    color: theme.c.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }
                    Item { width: 1; height: 6 }
                    Rectangle {
                        width: parent.width
                        height: privacyRow.implicitHeight + 28
                        radius: 16
                        color: theme.c.surface
                        border.width: 1
                        border.color: theme.c.border
                        Row {
                            id: privacyRow
                            x: 16
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 32
                            spacing: 14
                            ChoutesIconTile {
                                anchors.verticalCenter: parent.verticalCenter
                                size: 40
                                glyph: "shield"
                                tone: "success"
                            }
                            Column {
                                width: parent.width - 54
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    text: qsTr("Your privacy comes first")
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    width: parent.width
                                    text: qsTr("Choutes Project collects no data about you. No tracking, no telemetry, nothing sent in the background.")
                                    color: theme.c.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 13
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }
            }

            // 2. Performance -------------------------------------------------------------
            Column {
                id: p1
                width: parent.width
                visible: root.page === 1
                spacing: 14
                topPadding: 8
                Eyebrow { text: qsTr("Performance") }
                Heading { text: qsTr("How do you use your computer?") }
                Body { text: qsTr("Choose what fits you best. Your choice works right away.") }
                Item { width: 1; height: 6 }
                Row {
                    width: parent.width
                    spacing: 14
                    readonly property real cell: (width - spacing * 2) / 3
                    ChoiceCard {
                        width: parent.cell
                        glyph: "home"
                        title: qsTr("Everyday")
                        text: qsTr("Quiet and efficient for browsing, work, school, and films. Saves energy and keeps the fans calm.")
                        chosen: backend.performanceMode === "everyday"
                        onPicked: backend.setPerformanceMode("everyday")
                    }
                    ChoiceCard {
                        width: parent.cell
                        glyph: "gamepad"
                        title: qsTr("Gaming")
                        text: qsTr("Full power at all times. Games always get top priority and the fastest processor speed.")
                        chosen: backend.performanceMode === "gaming"
                        onPicked: backend.setPerformanceMode("gaming")
                    }
                    ChoiceCard {
                        width: parent.cell
                        glyph: "bolt"
                        title: qsTr("Both")
                        badge: qsTr("Recommended")
                        text: qsTr("Everyday mode while you work, gaming mode by itself as soon as a game starts, and back when you close it.")
                        chosen: backend.performanceMode === "automatic"
                        onPicked: backend.setPerformanceMode("automatic")
                    }
                }
                Item { width: 1; height: 4 }
                Row {
                    spacing: 10
                    ChoutesGlyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "info"
                        size: 16
                        color: theme.c.textFaint
                    }
                    Text {
                        width: p1.width - 30
                        text: qsTr("Games from Steam, Faugus Launcher, Lutris, Heroic, and Windows App Support are found by themselves. No launch options needed.")
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }

            // 3. Style --------------------------------------------------------------------
            Column {
                id: p2
                width: parent.width
                visible: root.page === 2
                spacing: 14
                topPadding: 8
                readonly property var accents: ["#9660F8", "#3D8BFD", "#14B8A6", "#22C55E", "#F5A524", "#F97316", "#EF4444", "#EC4899"]
                Eyebrow { text: qsTr("Style") }
                Heading { text: qsTr("Make it look like you") }
                Body { text: qsTr("Pick dark or light and an accent colour. The desktop, the apps, the login screen, and the boot screen follow along.") }
                Item { width: 1; height: 4 }
                Row {
                    width: parent.width
                    spacing: 16
                    Repeater {
                        model: [{ key: "dark", name: qsTr("Dark"), shot: "org.choutesos.desktop" },
                                { key: "light", name: qsTr("Light"), shot: "org.choutesos.light.desktop" }]
                        delegate: Rectangle {
                            id: look
                            required property var modelData
                            readonly property bool chosen: backend.colourScheme === modelData.key
                            width: (p2.width - 16) / 2
                            height: shot.height + 60
                            radius: 18
                            color: chosen ? theme.c.accentSoft : theme.c.surface
                            border.width: chosen ? 2 : 1
                            border.color: chosen ? theme.c.accent : theme.c.border
                            Image {
                                id: shot
                                x: 12
                                y: 12
                                width: parent.width - 24
                                height: Math.round(width * 0.5625)
                                source: "file:///usr/share/plasma/look-and-feel/" + look.modelData.shot + "/contents/previews/preview.png"
                                fillMode: Image.PreserveAspectCrop
                                sourceSize.width: 800
                                smooth: true
                            }
                            Text {
                                x: 18
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 16
                                text: look.modelData.name
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                            }
                            ChoutesBadge {
                                anchors.right: parent.right
                                anchors.rightMargin: 16
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 15
                                visible: look.chosen
                                text: qsTr("In use")
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.setColourScheme(look.modelData.key)
                            }
                        }
                    }
                }
                Item { width: 1; height: 4 }
                Text {
                    text: qsTr("Accent colour")
                    color: theme.c.text
                    font.family: "Inter"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }
                Row {
                    spacing: 12
                    Repeater {
                        model: p2.accents
                        delegate: Item {
                            id: swatch
                            required property string modelData
                            readonly property bool chosen: backend.accentColour.toUpperCase() === modelData.toUpperCase()
                            width: 40
                            height: 40
                            Rectangle {
                                anchors.centerIn: parent
                                width: swatch.chosen ? 40 : 32
                                height: width
                                radius: width / 2
                                color: "transparent"
                                border.width: swatch.chosen ? 3 : 0
                                border.color: swatch.modelData
                                Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            }
                            Rectangle {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: 14
                                color: swatch.modelData
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.setAccentColour(swatch.modelData)
                            }
                        }
                    }
                }
                Text {
                    width: parent.width
                    text: qsTr("Changes take a few seconds. More colours and themes are in System Settings.")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }

            // 4. Upkeep -------------------------------------------------------------------
            Column {
                id: p3
                width: parent.width
                visible: root.page === 3
                spacing: 12
                topPadding: 8
                Eyebrow { text: qsTr("Upkeep") }
                Heading { text: qsTr("Keep everything in shape") }
                Body { text: qsTr("A few tools look after your computer, so you do not have to.") }
                Item { width: 1; height: 4 }
                TaskRow {
                    glyph: "download"
                    tone: root.summary.release !== "" ? "warning" : root.summary.count > 0 ? "accent" : "success"
                    title: qsTr("Updates")
                    text: root.summary.release !== "" ? qsTr("Choutes Project %1 is out. This version is behind; update soon.").arg(root.summary.release)
                        : root.summary.count > 0 ? qsTr("%n update(s) ready. System updates install while the computer restarts.", "", root.summary.count)
                        : root.summary.checked !== "" ? qsTr("Up to date (checked %1).").arg(root.summary.checked)
                        : qsTr("Software checks for updates once you are online.")
                    action: root.summary.count > 0 ? qsTr("Update") : qsTr("Open")
                    primary: root.summary.count > 0
                    onTriggered: backend.openApp("update")
                }
                TaskRow {
                    glyph: "cpu"
                    tone: "accent"
                    title: qsTr("Drivers")
                    text: qsTr("Finds what your hardware still needs, including NVIDIA, and lets you search for printers, controllers, and more.")
                    action: qsTr("Open")
                    onTriggered: backend.openApp("drivers")
                }
                TaskRow {
                    glyph: "sparkles"
                    tone: "accent"
                    title: qsTr("Cleaner")
                    text: qsTr("Clears caches and leftovers to free up space. It can tidy up once a week by itself.")
                    action: qsTr("Open")
                    onTriggered: backend.openApp("cleaner")
                }
                TaskRow {
                    glyph: "apps"
                    tone: "accent"
                    title: qsTr("Windows App Support")
                    text: qsTr("Double-click any .exe or .msi file to install or run it, just like on Windows.")
                    action: qsTr("Learn More")
                    onTriggered: backend.launch("choutesos-windows-apps")
                }
            }

            // 5. Apps and games ----------------------------------------------------------
            Column {
                id: p4
                width: parent.width
                visible: root.page === 4
                spacing: 14
                topPadding: 8
                Eyebrow { text: qsTr("Apps & games") }
                Heading { text: qsTr("Everything you need, ready to go") }
                Body { text: qsTr("Your favourite apps and games are a click away, and Software has thousands more.") }
                Item { width: 1; height: 4 }
                Grid {
                    width: parent.width
                    columns: 3
                    columnSpacing: 14
                    rowSpacing: 14
                    readonly property real cell: (width - columnSpacing * 2) / 3
                    AppTile {
                        width: parent.cell
                        glyph: "store"
                        iconName: "choutesos-store"
                        title: qsTr("Software")
                        text: qsTr("Thousands of apps and games from Flathub and the AUR.")
                        onTriggered: backend.openApp("store")
                    }
                    AppTile {
                        width: parent.cell
                        glyph: "gamepad"
                        iconName: "steam"
                        title: qsTr("Steam")
                        text: qsTr("Your library, with Proton for Windows games.")
                        onTriggered: backend.launch("steam")
                    }
                    AppTile {
                        width: parent.cell
                        glyph: "rocket"
                        iconName: "io.github.Faugus.faugus-launcher"
                        title: qsTr("Faugus Launcher")
                        text: qsTr("Games from Epic, GOG, and other stores.")
                        onTriggered: backend.launch("io.github.Faugus.faugus-launcher")
                    }
                    AppTile {
                        width: parent.cell
                        glyph: "layers"
                        iconName: "com.vysp3r.ProtonPlus"
                        title: qsTr("ProtonPlus")
                        text: qsTr("Newer Proton and Wine versions for tricky games.")
                        onTriggered: backend.launch("com.vysp3r.ProtonPlus")
                    }
                    AppTile {
                        width: parent.cell
                        glyph: "history"
                        iconName: "btrfs-assistant"
                        title: qsTr("Snapshots")
                        text: qsTr("Go back in time if an update ever goes wrong.")
                        onTriggered: backend.launch("btrfs-assistant")
                    }
                    AppTile {
                        width: parent.cell
                        glyph: "settings"
                        iconName: "preferences-system"
                        title: qsTr("System Settings")
                        text: qsTr("Displays, sound, network, accounts, and more.")
                        onTriggered: backend.launch("systemsettings")
                    }
                }
            }

            // 6. Ready -------------------------------------------------------------------
            Item {
                id: p5
                width: parent.width
                height: Math.max(440, doneText.height)
                visible: root.page === 5
                Rectangle {
                    id: doneGlow
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(300, parent.width * 0.34)
                    height: width
                    radius: width / 2
                    color: theme.c.accentSoft
                    Mascot {
                        anchors.centerIn: parent
                        height: parent.height * 0.82
                        mood: "celebrate"
                        running: root.page === 5 && root.visible
                    }
                }
                Column {
                    id: doneText
                    anchors.left: doneGlow.right
                    anchors.leftMargin: 48
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 14
                    Eyebrow { text: qsTr("All set") }
                    Heading { text: qsTr("Enjoy your new computer!") }
                    Body { text: qsTr("That's everything. Whenever you need a hand, guides and answers are one click away.") }
                    Item { width: 1; height: 4 }
                    Flow {
                        width: parent.width
                        spacing: 10
                        ChoutesButton {
                            label: qsTr("Help & Guides")
                            glyph: "help"
                            onActivated: backend.openUrl("https://help.choutes.com")
                        }
                        ChoutesButton {
                            label: qsTr("choutes.com")
                            glyph: "globe"
                            onActivated: backend.openUrl("https://choutes.com")
                        }
                        ChoutesButton {
                            label: qsTr("Support the Project")
                            glyph: "heart"
                            onActivated: backend.openUrl("https://sociabuzz.com/choutesproject/tribe")
                        }
                    }
                    Item { width: 1; height: 8 }
                    ChoutesCheck {
                        label: qsTr("Show this window when I log in")
                        checked: backend.showAtLogin
                        onToggled: (value) => backend.showAtLogin = value
                    }
                }
            }
        }
    }

    // Bottom: back and next ----------------------------------------------------------------
    Rectangle {
        id: bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 76
        color: theme.c.bg
        Rectangle { width: parent.width; height: 1; color: theme.c.divider }
        Text {
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Step %1 of %2 · %3").arg(root.page + 1).arg(root.pageNames.length).arg(root.pageTitles[root.page])
            color: theme.c.textFaint
            font.family: "Inter"
            font.pixelSize: 13
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            ChoutesButton {
                visible: root.page > 0
                label: qsTr("Back")
                onActivated: root.back()
            }
            ChoutesButton {
                primary: true
                label: root.lastPage ? qsTr("Let's Go") : root.page === 0 ? qsTr("Get Started") : qsTr("Next")
                onActivated: root.next()
            }
        }
    }

    // Keyboard: arrows move between the steps.
    Item {
        focus: true
        Keys.onRightPressed: root.next()
        Keys.onLeftPressed: root.back()
    }
}
