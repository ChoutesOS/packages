/*
    Welcome to Choutes Project: the first steps for new users, an overview of the computer, and
    quick ways to the Choutes Project tools. Follows the colours and the accent colour of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 1060
    height: 720
    minimumWidth: 920
    minimumHeight: 640
    visible: true
    color: theme.c.bg
    title: qsTr("Welcome to Choutes Project")

    readonly property var pageNames: ["welcome", "drivers", "updates", "apps", "gaming", "help"]
    readonly property var pageTitles: [qsTr("Welcome"), qsTr("Drivers"), qsTr("Updates"),
                                       qsTr("Applications"), qsTr("Gaming"), qsTr("Get help")]
    readonly property var pageGlyphs: ["home", "cpu", "download", "apps", "gamepad", "help"]
    property int page: Math.max(0, pageNames.indexOf(backend.startPage))
    readonly property var applications: JSON.parse(backend.applications)
    readonly property var info: JSON.parse(backend.systemInfo)
    readonly property var summary: JSON.parse(backend.updateSummary)

    component Heading: Text {
        width: parent ? parent.width : 0
        color: theme.c.text
        font.family: "Inter"
        font.pixelSize: 28
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
    }

    component Body: Text {
        width: parent ? parent.width : 0
        bottomPadding: 6
        color: theme.c.textMuted
        font.family: "Inter"
        font.pixelSize: 14
        lineHeight: 1.3
        wrapMode: Text.WordWrap
        textFormat: Text.StyledText
    }

    // A numbered step with a title, text, and an optional button.
    component Step: Rectangle {
        id: step
        property int number
        property string title
        property string text
        property string action
        property string actionGlyph
        signal triggered()
        width: parent ? parent.width : 0
        height: Math.max(84, stepColumn.implicitHeight + 36)
        radius: 16
        color: stepHover.hovered ? theme.c.surfaceHover : theme.c.surface
        border.width: 1
        border.color: stepHover.hovered ? theme.c.accentSoftBorder : theme.c.border
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }
        HoverHandler { id: stepHover }

        Rectangle {
            id: badge
            x: 20
            anchors.verticalCenter: parent.verticalCenter
            width: 36
            height: 36
            radius: 18
            color: theme.c.accentSoft
            border.width: 1
            border.color: theme.c.accentSoftBorder
            Text {
                anchors.centerIn: parent
                text: step.number
                color: theme.c.accentText
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.Bold
            }
        }
        Column {
            id: stepColumn
            anchors.left: badge.right
            anchors.leftMargin: 16
            anchors.right: stepButton.visible ? stepButton.left : parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: step.title
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                text: step.text
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                lineHeight: 1.25
                wrapMode: Text.WordWrap
                textFormat: Text.StyledText
            }
        }
        ChoutesButton {
            id: stepButton
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            visible: step.action !== ""
            label: step.action
            glyph: step.actionGlyph
            onActivated: step.triggered()
        }
    }

    // A quick action of the Welcome page: icon, name, and one line.
    component QuickTile: Rectangle {
        id: tile
        property string glyph
        property string title
        property string text
        signal triggered()
        height: 92
        radius: 16
        color: tileArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
        border.width: 1
        border.color: tileArea.containsMouse ? theme.c.accentSoftBorder : theme.c.border
        scale: tileArea.pressed ? 0.98 : 1
        Behavior on color { ColorAnimation { duration: 140 } }
        Behavior on border.color { ColorAnimation { duration: 140 } }
        Behavior on scale { NumberAnimation { duration: 90 } }
        ChoutesIconTile {
            id: tileIcon
            x: 16
            anchors.verticalCenter: parent.verticalCenter
            size: 46
            tone: "accent"
            glyph: tile.glyph
        }
        Column {
            anchors.left: tileIcon.right
            anchors.leftMargin: 14
            anchors.right: arrow.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            Text {
                width: parent.width
                text: tile.title
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 14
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
        ChoutesGlyph {
            id: arrow
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            size: 16
            name: "chevronRight"
            color: tileArea.containsMouse ? theme.c.accentText : theme.c.textFaint
            transform: Translate {
                x: tileArea.containsMouse ? 4 : 0
                Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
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

    // A small fact about the computer.
    component Fact: Rectangle {
        id: fact
        property string glyph
        property string label
        property string value
        height: 74
        radius: 14
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        ChoutesIconTile {
            id: factIcon
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            size: 38
            glyph: fact.glyph
        }
        Column {
            anchors.left: factIcon.right
            anchors.leftMargin: 12
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 3
            Text {
                text: fact.label
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 0.8
                font.capitalization: Font.AllUppercase
            }
            Text {
                width: parent.width
                text: fact.value
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }
    }

    // Sidebar with the Choutes Project logo and the pages ------------------------------------------
    Rectangle {
        id: sidebar
        width: 240
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        color: theme.c.sidebar
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: 1
            color: theme.c.divider
        }
        Image {
            id: logo
            anchors.top: parent.top
            anchors.topMargin: 32
            anchors.horizontalCenter: parent.horizontalCenter
            width: 168
            height: 42
            source: theme.dark ? "file:///usr/share/choutesos/logo/choutesos-horizontal-white.png"
                               : "file:///usr/share/choutesos/logo/choutesos-horizontal.png"
            sourceSize.width: 336
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }
        Item {
            id: nav
            anchors.top: logo.bottom
            anchors.topMargin: 36
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            height: root.pageTitles.length * 46

            // Highlight of the open page; it slides to the page that is chosen.
            Rectangle {
                width: parent.width
                height: 42
                radius: 12
                y: root.page * 46
                color: theme.c.accentSoft
                border.width: 1
                border.color: theme.c.accentSoftBorder
                Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutCubic } }
                Rectangle {
                    x: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: 3
                    height: 18
                    radius: 2
                    color: theme.c.accent
                }
            }
            Repeater {
                model: root.pageTitles
                Item {
                    id: navItem
                    required property string modelData
                    required property int index
                    readonly property bool current: index === root.page
                    y: index * 46
                    width: nav.width
                    height: 42
                    Rectangle {
                        anchors.fill: parent
                        radius: 12
                        color: theme.c.surfaceHover
                        opacity: navArea.containsMouse && !navItem.current ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                    }
                    ChoutesGlyph {
                        id: navGlyph
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        size: 18
                        name: root.pageGlyphs[navItem.index]
                        color: navItem.current ? theme.c.accentText : theme.c.textMuted
                    }
                    Text {
                        anchors.left: navGlyph.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: navItem.modelData
                        color: navItem.current ? theme.c.accentText : theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                        font.weight: navItem.current ? Font.DemiBold : Font.Medium
                    }
                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.page = navItem.index
                    }
                }
            }
        }
        Column {
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            spacing: 4
            Text {
                text: root.info.version !== "" ? qsTr("Choutes Project %1").arg(root.info.version) : "Choutes Project"
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: qsTr("Desktop %1").arg(root.info.version)
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 11
                elide: Text.ElideRight
            }
        }
    }

    // Page content ------------------------------------------------------------------------
    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: footer.top
        contentHeight: pages.height + 80
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Item {
            id: pages
            x: 40
            y: 36
            width: flick.width - 80
            height: [welcomePage, driversPage, updatesPage, appsPage, gamingPage, helpPage][root.page].height
            transform: Translate { id: pageShift }

            // 1. Welcome: greeting, this computer, and quick actions.
            Column {
                id: welcomePage
                width: parent.width
                visible: root.page === 0
                spacing: 18

                Rectangle {
                    id: hero
                    width: parent.width
                    height: 196
                    radius: 20
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: theme.c.supportStart }
                        GradientStop { position: 1.0; color: theme.c.supportEnd }
                    }
                    border.width: 1
                    border.color: theme.c.accentSoftBorder
                    // The Choutes Project mascot waves from the card, on a soft light.
                    Rectangle {
                        anchors.centerIn: heroLogo
                        width: 164
                        height: 164
                        radius: 82
                        color: theme.c.glow
                    }
                    Image {
                        id: heroLogo
                        anchors.right: parent.right
                        anchors.rightMargin: 48
                        anchors.verticalCenter: parent.verticalCenter
                        width: 120
                        height: 150
                        source: "file:///usr/share/choutesos/mascot/wave.svg"
                        sourceSize.height: 300
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        transform: Translate { id: heroFloat }
                        SequentialAnimation {
                            running: root.page === 0 && root.visible
                            loops: Animation.Infinite
                            NumberAnimation { target: heroFloat; property: "y"; from: 0; to: -6; duration: 1500; easing.type: Easing.InOutSine }
                            NumberAnimation { target: heroFloat; property: "y"; from: -6; to: 0; duration: 1500; easing.type: Easing.InOutSine }
                        }
                    }
                    Column {
                        x: 32
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 32 - heroLogo.width - 80
                        spacing: 10
                        ChoutesBadge {
                            text: root.info.version !== "" ? qsTr("Choutes Project %1").arg(root.info.version) : qsTr("Choutes Project")
                        }
                        Text {
                            width: parent.width
                            text: qsTr("Welcome to Choutes Project")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 30
                            font.weight: Font.Bold
                            wrapMode: Text.WordWrap
                        }
                        Text {
                            width: parent.width
                            text: qsTr("Your computer is ready for games and everyday work. Start with the drivers and updates, then make it yours.")
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 14
                            lineHeight: 1.3
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                // This computer.
                Grid {
                    width: parent.width
                    columns: 3
                    columnSpacing: 12
                    rowSpacing: 12
                    readonly property real cell: (width - 2 * columnSpacing) / 3
                    Fact { width: parent.cell; glyph: "cpu"; label: qsTr("Processor"); value: root.info.cpu || qsTr("Unknown") }
                    Fact { width: parent.cell; glyph: "gpu"; label: qsTr("Graphics"); value: root.info.gpu || qsTr("Unknown") }
                    Fact { width: parent.cell; glyph: "layers"; label: qsTr("Memory"); value: root.info.memory || qsTr("Unknown") }
                }

                // Updates waiting, from the last check.
                Rectangle {
                    width: parent.width
                    height: 64
                    radius: 14
                    readonly property bool outdated: (root.summary.release || "") !== ""
                    color: outdated ? theme.c.warningSoft : root.summary.count > 0 ? theme.c.accentSoft : theme.c.successSoft
                    border.width: 1
                    border.color: outdated ? theme.c.warningBorder : root.summary.count > 0 ? theme.c.accentSoftBorder : theme.c.successBorder
                    ChoutesGlyph {
                        id: updGlyph
                        x: 18
                        anchors.verticalCenter: parent.verticalCenter
                        size: 22
                        name: parent.outdated ? "alert" : root.summary.count > 0 ? "download" : "check"
                        color: parent.outdated ? theme.c.warningText : root.summary.count > 0 ? theme.c.accentText : theme.c.successText
                    }
                    Text {
                        anchors.left: updGlyph.right
                        anchors.leftMargin: 14
                        anchors.right: updButton.left
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.outdated
                              ? qsTr("Choutes Project %1 is available. This version is out of date; update now.").arg(root.summary.release)
                              : root.summary.count > 0
                              ? qsTr("%n update(s) are waiting. Installing them keeps Choutes Project fast and secure.", "", root.summary.count)
                              : root.summary.checked !== ""
                                ? qsTr("Choutes Project is up to date (checked %1).").arg(root.summary.checked)
                                : qsTr("Check for updates once you are connected to the internet.")
                        color: parent.outdated ? theme.c.warningText : root.summary.count > 0 ? theme.c.accentText : theme.c.successText
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }
                    ChoutesButton {
                        id: updButton
                        anchors.right: parent.right
                        anchors.rightMargin: 14
                        anchors.verticalCenter: parent.verticalCenter
                        compact: true
                        primary: root.summary.count > 0
                        label: root.summary.count > 0 ? qsTr("Update Now") : qsTr("Check")
                        glyph: root.summary.count > 0 ? "download" : "refresh"
                        onActivated: backend.openApp("update")
                    }
                }

                Text {
                    topPadding: 4
                    text: qsTr("Get started")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.0
                    font.capitalization: Font.AllUppercase
                }
                Grid {
                    width: parent.width
                    columns: 2
                    columnSpacing: 12
                    rowSpacing: 12
                    readonly property real cell: (width - columnSpacing) / 2
                    QuickTile {
                        width: parent.cell
                        glyph: "cpu"
                        title: qsTr("Drivers")
                        text: qsTr("Find missing and outdated drivers, including NVIDIA.")
                        onTriggered: backend.openApp("drivers")
                    }
                    QuickTile {
                        width: parent.cell
                        glyph: "download"
                        title: qsTr("Updates")
                        text: qsTr("See what each update changes and install it.")
                        onTriggered: backend.openApp("update")
                    }
                    QuickTile {
                        width: parent.cell
                        glyph: "store"
                        title: qsTr("Software")
                        text: qsTr("Applications and games from Flathub and the AUR.")
                        onTriggered: backend.openApp("store")
                    }
                    QuickTile {
                        width: parent.cell
                        glyph: "gamepad"
                        title: qsTr("Set up gaming")
                        text: qsTr("Steam, Proton, GameMode, and MangoHud.")
                        onTriggered: root.page = 4
                    }
                    QuickTile {
                        width: parent.cell
                        glyph: "settings"
                        title: qsTr("Settings")
                        text: qsTr("Display, sound, network, theme, and more.")
                        onTriggered: backend.launch("systemsettings")
                    }
                    QuickTile {
                        width: parent.cell
                        glyph: "users"
                        title: qsTr("Help and community")
                        text: qsTr("Ask questions on the Choutes Project Discord server.")
                        onTriggered: root.page = 5
                    }
                }
            }

            // 2. Drivers: Drivers is its own application.
            Column {
                id: driversPage
                width: parent.width
                visible: root.page === 1
                spacing: 14
                Heading { text: qsTr("Drivers") }
                Body {
                    text: qsTr("Choutes Project includes the open-source drivers for AMD, Intel, and NVIDIA graphics and for most network, sound, and printing devices. Drivers scans your hardware, shows which drivers are missing or out of date, and installs them in one click. For NVIDIA graphics it offers the NVIDIA driver.")
                }
                Step {
                    number: 1
                    title: qsTr("Scan your hardware")
                    text: qsTr("Drivers checks every device against the newest drivers for Choutes Project.")
                    action: qsTr("Open Drivers")
                    actionGlyph: "search"
                    onTriggered: backend.openApp("drivers")
                }
                Step {
                    number: 2
                    title: qsTr("Install or update")
                    text: qsTr("<b>Fix All</b> installs every missing driver and the updates. A restart finishes the installation.")
                }
                Step {
                    number: 3
                    title: qsTr("NVIDIA graphics")
                    text: qsTr("GeForce 16, RTX 20, and newer cards get the NVIDIA driver. Older GeForce 900 and 10 cards get the 580 legacy driver, built from the AUR in Drivers.")
                }
            }

            // 3. Updates
            Column {
                id: updatesPage
                width: parent.width
                visible: root.page === 2
                spacing: 14
                Heading { text: qsTr("Keep Choutes Project up to date") }
                Body {
                    text: qsTr("Updates bring new features, security fixes, and new versions of the Choutes Project desktop. You never need to download Choutes Project again to stay current.")
                }
                Step {
                    number: 1
                    title: qsTr("Update the system")
                    text: qsTr("Software runs in the background: it checks Choutes Project and your applications at every start, notifies you when updates or a new Choutes Project version are ready, installs everything with one click, and asks for a restart only when an update changes the system.")
                    action: qsTr("Updates")
                    actionGlyph: "download"
                    onTriggered: backend.openApp("update")
                }
                Step {
                    number: 2
                    title: qsTr("Find new applications")
                    text: qsTr("Software installs applications and games from Flathub and the AUR, with their pictures, descriptions, and developers.")
                    action: qsTr("Open Software")
                    actionGlyph: "store"
                    onTriggered: backend.openApp("store")
                }
                Step {
                    number: 3
                    title: qsTr("Undo an update if needed")
                    text: qsTr("On Btrfs, a snapshot is saved before and after every system update. Btrfs Assistant restores an earlier state.")
                    action: qsTr("Snapshots")
                    actionGlyph: "history"
                    onTriggered: backend.launch("btrfs-assistant")
                }
            }

            // 4. Applications
            Column {
                id: appsPage
                width: parent.width
                visible: root.page === 3
                spacing: 14
                Heading { text: qsTr("Your applications") }
                Body { text: qsTr("These applications are installed. Click one to open it. Find more in Software.") }
                Flow {
                    width: parent.width
                    spacing: 12
                    Repeater {
                        model: root.applications
                        Rectangle {
                            id: appCard
                            required property var modelData
                            width: Math.floor((appsPage.width - 24) / 3)
                            height: 80
                            radius: 16
                            color: appArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
                            border.width: 1
                            border.color: appArea.containsMouse ? theme.c.accentSoftBorder : theme.c.border
                            scale: appArea.pressed ? 0.98 : 1
                            Behavior on color { ColorAnimation { duration: 140 } }
                            Behavior on border.color { ColorAnimation { duration: 140 } }
                            Behavior on scale { NumberAnimation { duration: 90 } }
                            Kirigami.Icon {
                                id: appIcon
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                width: 42
                                height: 42
                                source: appCard.modelData.icon
                            }
                            Column {
                                anchors.left: appIcon.right
                                anchors.leftMargin: 14
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 3
                                Text {
                                    width: parent.width
                                    text: appCard.modelData.name
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: appCard.modelData.comment
                                    color: theme.c.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                            MouseArea {
                                id: appArea
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: backend.launch(appCard.modelData.id)
                            }
                        }
                    }
                }
            }

            // 5. Gaming
            Column {
                id: gamingPage
                width: parent.width
                visible: root.page === 4
                spacing: 14
                Heading { text: qsTr("Set up gaming") }
                Body { text: qsTr("Choutes Project is ready for games. These steps get the best results.") }
                Step {
                    number: 1
                    title: qsTr("Play Windows games on Steam")
                    text: qsTr("In Steam, open <b>Steam → Settings → Compatibility</b> and turn on <b>Enable Steam Play for all other titles</b>.")
                    action: qsTr("Open Steam")
                    actionGlyph: "gamepad"
                    onTriggered: backend.launch("steam")
                }
                Step {
                    number: 2
                    title: qsTr("More speed and a performance overlay")
                    text: qsTr("In a game's <b>Properties → Launch Options</b>, enter <b>gamemoderun mangohud %command%</b>. GameMode gives the game priority; MangoHud shows the frame rate.")
                }
                Step {
                    number: 3
                    title: qsTr("Newer Proton versions")
                    text: qsTr("ProtonPlus installs GE-Proton and other versions that help with some games.")
                    action: qsTr("Open ProtonPlus")
                    actionGlyph: "rocket"
                    onTriggered: backend.launch("com.vysp3r.ProtonPlus")
                }
                Step {
                    number: 4
                    title: qsTr("Games outside Steam")
                    text: qsTr("Faugus Launcher runs Windows games from other stores. Prism Launcher is for Minecraft, Sober for Roblox.")
                    action: qsTr("Open Faugus")
                    actionGlyph: "gamepad"
                    onTriggered: backend.launch("io.github.Faugus.faugus-launcher")
                }
                Step {
                    number: 5
                    title: qsTr("The best graphics driver")
                    text: qsTr("With NVIDIA graphics, install the NVIDIA driver in Drivers for the full performance in games.")
                    action: qsTr("Drivers")
                    actionGlyph: "cpu"
                    onTriggered: backend.openApp("drivers")
                }
            }

            // 6. Get help
            Column {
                id: helpPage
                width: parent.width
                visible: root.page === 5
                spacing: 14
                Heading { text: qsTr("Get help") }
                Body { text: qsTr("Questions, problems, or ideas? The Choutes Project community on Discord is here to help.") }
                Step {
                    number: 1
                    title: qsTr("Choutes Project website")
                    text: qsTr("Guides and the download of Choutes Project on choutes.com.")
                    action: qsTr("Visit")
                    actionGlyph: "globe"
                    onTriggered: backend.openUrl("https://choutes.com")
                }
                Step {
                    number: 2
                    title: qsTr("Help and bug reports")
                    text: qsTr("Ask questions, report problems, and chat with other Choutes Project users on the Choutes Project Discord server. Run <b>choutesos-diag</b> in Konsole and attach the file it creates.")
                    action: qsTr("Join")
                    actionGlyph: "users"
                    onTriggered: backend.openUrl("https://discord.gg/nYdsKv7Fra")
                }
                Step {
                    number: 3
                    title: qsTr("Support Choutes Project")
                    text: qsTr("Choutes Project is free. Donations help its development.")
                    action: qsTr("Donate")
                    actionGlyph: "heart"
                    onTriggered: backend.openUrl("https://sociabuzz.com/choutesproject/tribe")
                }
                Step {
                    number: 4
                    title: qsTr("About Choutes Project")
                    text: qsTr("The version you use and the parts of this computer.")
                    action: qsTr("About")
                    actionGlyph: "info"
                    onTriggered: backend.launch("systemsettings")
                }
            }
        }
    }

    // A new page fades in and moves up a little.
    ParallelAnimation {
        id: pageIn
        NumberAnimation { target: pages; property: "opacity"; from: 0; to: 1; duration: 240; easing.type: Easing.OutCubic }
        NumberAnimation { target: pageShift; property: "y"; from: 14; to: 0; duration: 240; easing.type: Easing.OutCubic }
    }
    onPageChanged: {
        flick.contentY = 0;
        pageIn.restart();
    }

    // Footer: show at login, page dots, Back, Next / Finish --------------------------------
    Rectangle {
        id: footer
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 72
        color: theme.c.bg
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: theme.c.divider
        }
        ChoutesCheck {
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Show this window at login")
            checked: backend.showAtLogin
            onToggled: (value) => backend.showAtLogin = value
        }
        // Where you are: one dot per page; the open page is a longer bar.
        Row {
            anchors.centerIn: parent
            spacing: 6
            Repeater {
                model: root.pageTitles.length
                Rectangle {
                    required property int index
                    anchors.verticalCenter: parent.verticalCenter
                    width: index === root.page ? 22 : 7
                    height: 7
                    radius: 4
                    color: index === root.page ? theme.c.accent : theme.c.track
                    Behavior on width { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 240 } }
                }
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            ChoutesButton {
                label: qsTr("Back")
                visible: root.page > 0
                onActivated: root.page = root.page - 1
            }
            ChoutesButton {
                label: root.page < root.pageTitles.length - 1 ? qsTr("Next") : qsTr("Finish")
                glyph: root.page < root.pageTitles.length - 1 ? "arrowRight" : "check"
                primary: true
                onActivated: {
                    if (root.page < root.pageTitles.length - 1) {
                        root.page = root.page + 1
                    } else {
                        Qt.quit()
                    }
                }
            }
        }
    }
}
