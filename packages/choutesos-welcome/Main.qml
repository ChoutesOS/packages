/*
    Welcome to ChoutesOS: the first steps for new users.
    Follows the light or dark colours of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 1020
    height: 700
    minimumWidth: 900
    minimumHeight: 620
    visible: true
    color: theme.c.bg
    title: qsTr("Welcome to ChoutesOS")

    readonly property var pageNames: ["welcome", "drivers", "updates", "apps", "gaming", "help"]
    readonly property var pageTitles: [qsTr("Welcome"), qsTr("Drivers"), qsTr("Updates"),
                                       qsTr("Applications"), qsTr("Gaming"), qsTr("Get help")]
    property int page: Math.max(0, pageNames.indexOf(backend.startPage))
    readonly property var applications: JSON.parse(backend.applications)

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
        property string actionIcon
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
            iconName: step.actionIcon
            onActivated: step.triggered()
        }
    }

    // Sidebar with the ChoutesOS logo and the pages ------------------------------------------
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
            height: root.pageTitles.length * 44

            // Highlight of the open page; it slides to the page that is chosen.
            Rectangle {
                width: parent.width
                height: 40
                radius: 11
                y: root.page * 44
                color: theme.c.accentSoft
                Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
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
                    required property string modelData
                    required property int index
                    y: index * 44
                    width: nav.width
                    height: 40
                    Rectangle {
                        anchors.fill: parent
                        radius: 11
                        color: theme.c.surfaceHover
                        opacity: navArea.containsMouse && parent.index !== root.page ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: (parent.index + 1) + "   " + parent.modelData
                        color: parent.index === root.page ? theme.c.accentText : theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                        font.weight: parent.index === root.page ? Font.DemiBold : Font.Medium
                    }
                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.page = parent.index
                    }
                }
            }
        }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 34
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 24
            text: qsTr("ChoutesOS %1").arg(JSON.parse(backend.systemInfo).version)
            color: theme.c.textFaint
            font.family: "Inter"
            font.pixelSize: 12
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
            x: 44
            y: 40
            width: flick.width - 88
            height: [welcomePage, driversPage, updatesPage, appsPage, gamingPage, helpPage][root.page].height
            transform: Translate { id: pageShift }

            // 1. Welcome
            Column {
                id: welcomePage
                width: parent.width
                visible: root.page === 0
                spacing: 14
                Heading { text: qsTr("Welcome to ChoutesOS") }
                Body {
                    text: qsTr("Your computer is ready. This window guides you through the first steps: check your drivers, keep the system up to date, find your applications, and get the most out of your games.")
                }
                Step {
                    number: 1
                    title: qsTr("Check your drivers")
                    text: qsTr("Driver Manager finds and installs the drivers your computer needs.")
                    action: qsTr("Open")
                    onTriggered: root.page = 1
                }
                Step {
                    number: 2
                    title: qsTr("Install updates")
                    text: qsTr("Get the latest fixes for the system and your applications.")
                    action: qsTr("Open")
                    onTriggered: root.page = 2
                }
                Step {
                    number: 3
                    title: qsTr("Open your applications")
                    text: qsTr("Steam, Bazaar, Prism Launcher, Spotify, and more are already installed.")
                    action: qsTr("Open")
                    onTriggered: root.page = 3
                }
                Step {
                    number: 4
                    title: qsTr("Set up gaming")
                    text: qsTr("Proton, GameMode, and MangoHud in a few steps.")
                    action: qsTr("Open")
                    onTriggered: root.page = 4
                }
            }

            // 2. Drivers: the Driver Manager is its own application, as in Linux Mint.
            Column {
                id: driversPage
                width: parent.width
                visible: root.page === 1
                spacing: 14
                Heading { text: qsTr("Drivers") }
                Body {
                    text: qsTr("ChoutesOS includes the open-source drivers for AMD, Intel, and NVIDIA graphics and for most network, audio, and printing devices. Driver Manager checks your hardware, shows the driver every device uses, and installs what is still missing.")
                }
                Step {
                    number: 1
                    title: qsTr("Driver Manager")
                    text: qsTr("Detects your hardware and installs missing drivers, firmware, and processor microcode.")
                    action: qsTr("Open Driver Manager")
                    onTriggered: backend.openApp("drivers")
                }
            }

            // 3. Updates
            Column {
                id: updatesPage
                width: parent.width
                visible: root.page === 2
                spacing: 14
                Heading { text: qsTr("Keep ChoutesOS up to date") }
                Body {
                    text: qsTr("Updates bring new features, security fixes, and new versions of the ChoutesOS desktop. You never need to download ChoutesOS again to stay current.")
                }
                Step {
                    number: 1
                    title: qsTr("Update the system")
                    text: qsTr("Software Update checks ChoutesOS every day and Arch every 3 days, and tells you when updates are waiting.")
                    action: qsTr("Software Update")
                    onTriggered: backend.openApp("update")
                }
                Step {
                    number: 2
                    title: qsTr("Update your applications")
                    text: qsTr("Bazaar updates the Flatpak applications, such as Spotify and Prism Launcher.")
                    action: qsTr("Open Bazaar")
                    onTriggered: backend.launch("io.github.kolunmi.Bazaar")
                }
                Step {
                    number: 3
                    title: qsTr("Undo an update if needed")
                    text: qsTr("On Btrfs, a snapshot is saved before and after every system update. Btrfs Assistant restores an earlier state.")
                    action: qsTr("Snapshots")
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
                Body { text: qsTr("These applications are installed. Click one to open it. Find more in Bazaar.") }
                Flow {
                    width: parent.width
                    spacing: 12
                    Repeater {
                        model: root.applications
                        Rectangle {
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
                                source: parent.modelData.icon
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
                                    text: parent.parent.modelData.name
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: parent.parent.modelData.comment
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
                                onClicked: backend.launch(parent.modelData.id)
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
                Body { text: qsTr("ChoutesOS is ready for games. These steps get the best results.") }
                Step {
                    number: 1
                    title: qsTr("Play Windows games on Steam")
                    text: qsTr("In Steam, open <b>Steam → Settings → Compatibility</b> and turn on <b>Enable Steam Play for all other titles</b>.")
                    action: qsTr("Open Steam")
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
                    onTriggered: backend.launch("com.vysp3r.ProtonPlus")
                }
                Step {
                    number: 4
                    title: qsTr("Games outside Steam")
                    text: qsTr("Faugus Launcher runs Windows games from other stores. Prism Launcher is for Minecraft, Sober for Roblox.")
                    action: qsTr("Open Faugus")
                    onTriggered: backend.launch("io.github.Faugus.faugus-launcher")
                }
            }

            // 6. Get help
            Column {
                id: helpPage
                width: parent.width
                visible: root.page === 5
                spacing: 14
                Heading { text: qsTr("Get help") }
                Body { text: qsTr("Questions, problems, or ideas? The ChoutesOS community on Discord is here to help.") }
                Step {
                    number: 1
                    title: qsTr("ChoutesOS website")
                    text: qsTr("News, guides, and downloads on choutes.com.")
                    action: qsTr("Visit")
                    onTriggered: backend.openUrl("https://choutes.com")
                }
                Step {
                    number: 2
                    title: qsTr("Help and bug reports")
                    text: qsTr("Ask questions, report problems, and chat with other ChoutesOS users on the ChoutesOS Discord server.")
                    action: qsTr("Join")
                    onTriggered: backend.openUrl("https://discord.gg/nYdsKv7Fra")
                }
                Step {
                    number: 3
                    title: qsTr("Support ChoutesOS")
                    text: qsTr("ChoutesOS is free. Donations help its development.")
                    action: qsTr("Donate")
                    onTriggered: backend.openUrl("https://sociabuzz.com/choutesos/donate")
                }
                Step {
                    number: 4
                    title: qsTr("About ChoutesOS")
                    text: qsTr("Why ChoutesOS exists, where it is made, and the version you use.")
                    action: qsTr("About")
                    onTriggered: backend.openApp("about")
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
