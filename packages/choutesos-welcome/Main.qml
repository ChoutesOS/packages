/*
    ChoutesOS Welcome: first steps for new users and the Drivers & Hardware overview.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 1000
    height: 680
    minimumWidth: 880
    minimumHeight: 600
    visible: true
    color: "#15131F"
    title: page === 1 ? qsTr("Drivers & Hardware") : qsTr("Welcome to ChoutesOS")

    readonly property var pageNames: ["welcome", "drivers", "updates", "apps", "gaming", "help"]
    readonly property var pageTitles: [qsTr("Welcome"), qsTr("Drivers & hardware"), qsTr("Updates"),
                                       qsTr("Applications"), qsTr("Gaming"), qsTr("Get help")]
    property int page: Math.max(0, pageNames.indexOf(backend.startPage))
    readonly property var sections: backend.hardware === "" ? [] : JSON.parse(backend.hardware)
    readonly property var applications: JSON.parse(backend.applications)
    readonly property var recommendations: JSON.parse(backend.recommendations)

    readonly property color accent: "#9660F8"
    readonly property color textNormal: "#EEECF6"
    readonly property color textMuted: "#B4AFC8"

    // Buttons in the style of the Plasma buttons, as in the installer.
    component Btn: Rectangle {
        id: btn
        property string label
        property string iconName
        property bool primary: false
        signal activated()
        implicitWidth: Math.max(96, row.implicitWidth + 28)
        implicitHeight: 34
        width: implicitWidth
        height: implicitHeight
        radius: 6
        color: area.pressed ? "#3A2A66" : (area.containsMouse ? "#2E2A3D" : (primary ? "#2B2342" : "#232030"))
        border.width: 1
        border.color: primary || area.containsMouse ? "#9660F8" : "#3E3954"
        Row {
            id: row
            anchors.centerIn: parent
            spacing: 8
            Kirigami.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                source: btn.iconName
                visible: btn.iconName !== ""
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: btn.label
                color: "#EEECF6"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: btn.primary ? Font.DemiBold : Font.Normal
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: btn.activated()
        }
    }

    component Heading: Text {
        width: parent ? parent.width : 0
        color: "#FFFFFF"
        font.family: "Inter"
        font.pixelSize: 26
        font.weight: Font.DemiBold
        wrapMode: Text.WordWrap
    }

    component Body: Text {
        width: parent ? parent.width : 0
        color: "#B4AFC8"
        font.family: "Inter"
        font.pixelSize: 14
        lineHeight: 1.25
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
        height: Math.max(72, stepColumn.implicitHeight + 32)
        radius: 14
        color: "#1A1726"
        border.width: 1
        border.color: "#2E2843"
        Rectangle {
            id: badge
            x: 18
            y: 18
            width: 30
            height: 30
            radius: 15
            color: "#3A2A66"
            Text {
                anchors.centerIn: parent
                text: step.number
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
        }
        Column {
            id: stepColumn
            anchors.left: badge.right
            anchors.leftMargin: 16
            anchors.right: stepButton.visible ? stepButton.left : parent.right
            anchors.rightMargin: 16
            y: 16
            spacing: 4
            Text {
                width: parent.width
                text: step.title
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                text: step.text
                color: "#B4AFC8"
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
                textFormat: Text.StyledText
            }
        }
        Btn {
            id: stepButton
            anchors.right: parent.right
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            visible: step.action !== ""
            label: step.action
            iconName: step.actionIcon
            onActivated: step.triggered()
        }
    }

    // Sidebar with the ChoutesOS logo and the pages.
    Rectangle {
        id: sidebar
        width: 230
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#120D20" }
            GradientStop { position: 1.0; color: "#0B0912" }
        }
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.right: parent.right
            width: 1
            color: "#221D33"
        }
        Image {
            id: logo
            anchors.top: parent.top
            anchors.topMargin: 30
            anchors.horizontalCenter: parent.horizontalCenter
            width: 170
            height: 43
            source: "file:///usr/share/choutesos/logo/choutesos-horizontal-white.png"
            sourceSize.width: 340
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }
        Column {
            anchors.top: logo.bottom
            anchors.topMargin: 36
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 4
            Repeater {
                model: root.pageTitles
                Rectangle {
                    width: parent.width
                    height: 40
                    radius: 10
                    color: index === root.page ? "#3A2A66" : (navArea.containsMouse ? "#1E1A2C" : "transparent")
                    Rectangle {
                        visible: index === root.page
                        width: 3
                        height: 18
                        radius: 2
                        anchors.verticalCenter: parent.verticalCenter
                        color: root.accent
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.leftMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        color: index === root.page ? "#FFFFFF" : "#B4AFC8"
                        font.family: "Inter"
                        font.pixelSize: 14
                        font.weight: index === root.page ? Font.DemiBold : Font.Normal
                    }
                    MouseArea {
                        id: navArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.page = index
                    }
                }
            }
        }
    }

    // Page content.
    Flickable {
        id: flick
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: footer.top
        contentHeight: pages.height + 72
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Item {
            id: pages
            x: 40
            y: 36
            width: flick.width - 80
            height: [welcomePage, driversPage, updatesPage, appsPage, gamingPage, helpPage][root.page].height

            // 1. Welcome
            Column {
                id: welcomePage
                width: parent.width
                visible: root.page === 0
                spacing: 18
                Heading { text: qsTr("Welcome to ChoutesOS") }
                Body {
                    text: qsTr("Your computer is ready. This window guides you through the first steps: check your drivers, keep the system up to date, find your applications, and get the most out of your games.")
                }
                Step {
                    number: 1
                    title: qsTr("Check your drivers")
                    text: qsTr("See which drivers your processor, graphics, network, and audio use.")
                    action: qsTr("Open")
                    actionIcon: "go-next"
                    onTriggered: root.page = 1
                }
                Step {
                    number: 2
                    title: qsTr("Install updates")
                    text: qsTr("Get the latest fixes for the system and your applications.")
                    action: qsTr("Open")
                    actionIcon: "go-next"
                    onTriggered: root.page = 2
                }
                Step {
                    number: 3
                    title: qsTr("Open your applications")
                    text: qsTr("Steam, Bazaar, Prism Launcher, Spotify, and more are already installed.")
                    action: qsTr("Open")
                    actionIcon: "go-next"
                    onTriggered: root.page = 3
                }
                Step {
                    number: 4
                    title: qsTr("Set up gaming")
                    text: qsTr("Proton, GameMode, and MangoHud in a few steps.")
                    action: qsTr("Open")
                    actionIcon: "go-next"
                    onTriggered: root.page = 4
                }
            }

            // 2. Drivers & hardware
            Column {
                id: driversPage
                width: parent.width
                visible: root.page === 1
                spacing: 16
                Heading { text: qsTr("Drivers & hardware") }
                Body {
                    text: qsTr("ChoutesOS includes the drivers for AMD, Intel, and NVIDIA graphics and for most network, audio, and printing devices. If your computer needs anything more, it is listed under Recommended and installed with one click. A green dot means the device works with its driver.")
                }
                Row {
                    spacing: 10
                    Btn {
                        label: qsTr("Check again")
                        iconName: "view-refresh"
                        onActivated: backend.refresh()
                    }
                    Btn {
                        label: qsTr("Open Info Center")
                        iconName: "hwinfo"
                        onActivated: backend.launch("org.kde.kinfocenter")
                    }
                }
                // Drivers that this computer still needs, installed with one click.
                Column {
                    width: driversPage.width
                    spacing: 8
                    visible: root.sections.length > 0
                    Text {
                        text: qsTr("Recommended")
                        color: root.accent
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1
                        font.capitalization: Font.AllUppercase
                    }
                    Rectangle {
                        width: parent.width
                        height: recColumn.implicitHeight
                        radius: 14
                        color: "#1A1726"
                        border.width: 1
                        border.color: root.recommendations.length > 0 ? "#5C4B22" : "#2F6B45"
                        Column {
                            id: recColumn
                            width: parent.width

                            Item {
                                visible: root.recommendations.length === 0
                                width: recColumn.width
                                height: 64
                                Rectangle {
                                    id: allDot
                                    x: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 10
                                    height: 10
                                    radius: 5
                                    color: "#43C57A"
                                }
                                Column {
                                    anchors.left: allDot.right
                                    anchors.leftMargin: 14
                                    anchors.right: parent.right
                                    anchors.rightMargin: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 2
                                    Text {
                                        text: qsTr("All drivers are installed")
                                        color: "#FFFFFF"
                                        font.family: "Inter"
                                        font.pixelSize: 14
                                        font.weight: Font.DemiBold
                                    }
                                    Text {
                                        width: parent.width
                                        text: qsTr("Your hardware works with the drivers that come with ChoutesOS.")
                                        color: root.textMuted
                                        font.family: "Inter"
                                        font.pixelSize: 13
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }

                            Repeater {
                                id: recRepeater
                                model: root.recommendations
                                Item {
                                    width: recColumn.width
                                    height: Math.max(72, recText.implicitHeight + 28)
                                    Rectangle {
                                        id: recDot
                                        x: 18
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 10
                                        height: 10
                                        radius: 5
                                        color: modelData.action === "help" ? "#7FA7F5" : "#F2B84B"
                                    }
                                    Column {
                                        id: recText
                                        anchors.left: recDot.right
                                        anchors.leftMargin: 14
                                        anchors.right: recButton.left
                                        anchors.rightMargin: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 2
                                        Text {
                                            width: parent.width
                                            text: modelData.title
                                            color: "#FFFFFF"
                                            font.family: "Inter"
                                            font.pixelSize: 14
                                            font.weight: Font.DemiBold
                                            wrapMode: Text.WordWrap
                                        }
                                        Text {
                                            width: parent.width
                                            text: modelData.text
                                            color: root.textMuted
                                            font.family: "Inter"
                                            font.pixelSize: 13
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                    Btn {
                                        id: recButton
                                        anchors.right: parent.right
                                        anchors.rightMargin: 18
                                        anchors.verticalCenter: parent.verticalCenter
                                        readonly property bool help: modelData.action === "help"
                                        primary: !help
                                        opacity: help || backend.installing === "" ? 1 : 0.5
                                        label: help ? qsTr("Get help")
                                               : (backend.installing === modelData.id ? qsTr("Installing…") : qsTr("Install"))
                                        iconName: help ? "help-contents" : "download"
                                        onActivated: {
                                            if (help) {
                                                backend.openUrl("https://discord.gg/nYdsKv7Fra");
                                            } else if (backend.installing === "") {
                                                backend.install(modelData.id);
                                            }
                                        }
                                    }
                                    Rectangle {
                                        anchors.bottom: parent.bottom
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.leftMargin: 18
                                        anchors.rightMargin: 18
                                        height: 1
                                        color: "#262138"
                                        visible: index < recRepeater.count - 1 || backend.installing !== ""
                                    }
                                }
                            }

                            // Progress of an installation.
                            Item {
                                visible: backend.installing !== ""
                                width: recColumn.width
                                height: 56
                                Controls.BusyIndicator {
                                    id: busy
                                    x: 10
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 32
                                    height: 32
                                    running: parent.visible
                                }
                                Text {
                                    anchors.left: busy.right
                                    anchors.leftMargin: 10
                                    anchors.right: parent.right
                                    anchors.rightMargin: 18
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: backend.installStatus
                                    color: root.textMuted
                                    font.family: "Inter"
                                    font.pixelSize: 13
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                    // Result of the last installation.
                    Text {
                        visible: backend.installResult !== ""
                        width: parent.width
                        readonly property bool ok: backend.installResult.indexOf("ok: ") === 0
                        text: backend.installResult.replace(/^(ok|error): /, "")
                              + (ok && backend.restartNeeded ? " " + qsTr("Restart the computer to finish.") : "")
                        color: ok ? "#43C57A" : "#F2B84B"
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                }

                Text {
                    visible: root.sections.length === 0
                    text: qsTr("Checking your hardware…")
                    color: root.textMuted
                    font.family: "Inter"
                    font.pixelSize: 14
                }
                Repeater {
                    model: root.sections
                    Column {
                        width: driversPage.width
                        spacing: 8
                        Text {
                            text: modelData.title
                            color: root.accent
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            font.letterSpacing: 1
                            font.capitalization: Font.AllUppercase
                        }
                        Rectangle {
                            width: parent.width
                            height: itemColumn.implicitHeight
                            radius: 14
                            color: "#1A1726"
                            border.width: 1
                            border.color: "#2E2843"
                            Column {
                                id: itemColumn
                                width: parent.width
                                Repeater {
                                    id: itemsRepeater
                                    model: modelData.items
                                    Item {
                                        width: itemColumn.width
                                        height: Math.max(56, itemText.implicitHeight + 24)
                                        Rectangle {
                                            id: dot
                                            x: 18
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 10
                                            height: 10
                                            radius: 5
                                            color: modelData.status === "ok" ? "#43C57A"
                                                 : (modelData.status === "warn" ? "#F2B84B" : "#7FA7F5")
                                        }
                                        Column {
                                            id: itemText
                                            anchors.left: dot.right
                                            anchors.leftMargin: 14
                                            anchors.right: parent.right
                                            anchors.rightMargin: 18
                                            anchors.verticalCenter: parent.verticalCenter
                                            spacing: 2
                                            Text {
                                                width: parent.width
                                                text: modelData.title
                                                color: "#FFFFFF"
                                                font.family: "Inter"
                                                font.pixelSize: 14
                                                font.weight: Font.DemiBold
                                                wrapMode: Text.WordWrap
                                            }
                                            Text {
                                                width: parent.width
                                                text: modelData.value
                                                color: root.textMuted
                                                font.family: "Inter"
                                                font.pixelSize: 13
                                                wrapMode: Text.WordWrap
                                            }
                                        }
                                        Rectangle {
                                            anchors.bottom: parent.bottom
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.leftMargin: 18
                                            anchors.rightMargin: 18
                                            height: 1
                                            color: "#262138"
                                            visible: index < itemsRepeater.count - 1
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 3. Updates
            Column {
                id: updatesPage
                width: parent.width
                visible: root.page === 2
                spacing: 16
                Heading { text: qsTr("Keep ChoutesOS up to date") }
                Body {
                    text: qsTr("Updates bring new features, security fixes, and new versions of the ChoutesOS desktop. You never need to download ChoutesOS again to stay current.")
                }
                Step {
                    number: 1
                    title: qsTr("Update the system")
                    text: qsTr("Installs the newest packages with pacman. A window opens and asks for your password.")
                    action: qsTr("Update now")
                    actionIcon: "system-software-update"
                    onTriggered: backend.launch("choutesos-update")
                }
                Step {
                    number: 2
                    title: qsTr("Update your applications")
                    text: qsTr("Bazaar updates the Flatpak applications, such as Spotify and Prism Launcher.")
                    action: qsTr("Open Bazaar")
                    actionIcon: "system-software-install"
                    onTriggered: backend.launch("io.github.kolunmi.Bazaar")
                }
                Step {
                    number: 3
                    title: qsTr("Undo an update if needed")
                    text: qsTr("On Btrfs, a snapshot is saved before and after every system update. Btrfs Assistant restores an earlier state.")
                    action: qsTr("Snapshots")
                    actionIcon: "document-revert"
                    onTriggered: backend.launch("btrfs-assistant")
                }
            }

            // 4. Applications
            Column {
                id: appsPage
                width: parent.width
                visible: root.page === 3
                spacing: 16
                Heading { text: qsTr("Your applications") }
                Body { text: qsTr("These applications are installed. Click one to open it. Find more in Bazaar.") }
                Flow {
                    width: parent.width
                    spacing: 12
                    Repeater {
                        model: root.applications
                        Rectangle {
                            width: (appsPage.width - 24) / 3
                            height: 76
                            radius: 14
                            color: appArea.containsMouse ? "#221D33" : "#1A1726"
                            border.width: 1
                            border.color: appArea.containsMouse ? root.accent : "#2E2843"
                            Kirigami.Icon {
                                id: appIcon
                                x: 16
                                anchors.verticalCenter: parent.verticalCenter
                                width: 40
                                height: 40
                                source: modelData.icon
                            }
                            Column {
                                anchors.left: appIcon.right
                                anchors.leftMargin: 14
                                anchors.right: parent.right
                                anchors.rightMargin: 12
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 2
                                Text {
                                    width: parent.width
                                    text: modelData.name
                                    color: "#FFFFFF"
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Text {
                                    width: parent.width
                                    text: modelData.comment
                                    color: root.textMuted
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
                                onClicked: backend.launch(modelData.id)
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
                spacing: 16
                Heading { text: qsTr("Set up gaming") }
                Body { text: qsTr("ChoutesOS is ready for games. These steps get the best results.") }
                Step {
                    number: 1
                    title: qsTr("Play Windows games on Steam")
                    text: qsTr("In Steam, open <b>Steam → Settings → Compatibility</b> and turn on <b>Enable Steam Play for all other titles</b>.")
                    action: qsTr("Open Steam")
                    actionIcon: "go-next"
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
                    actionIcon: "go-next"
                    onTriggered: backend.launch("com.vysp3r.ProtonPlus")
                }
                Step {
                    number: 4
                    title: qsTr("Games outside Steam")
                    text: qsTr("Faugus Launcher runs Windows games from other stores. Prism Launcher is for Minecraft, Sober for Roblox.")
                    action: qsTr("Open Faugus")
                    actionIcon: "go-next"
                    onTriggered: backend.launch("io.github.Faugus.faugus-launcher")
                }
            }

            // 6. Get help
            Column {
                id: helpPage
                width: parent.width
                visible: root.page === 5
                spacing: 16
                Heading { text: qsTr("Get help") }
                Body { text: qsTr("Questions, problems, or ideas? The ChoutesOS community on Discord is here to help.") }
                Step {
                    number: 1
                    title: qsTr("ChoutesOS website")
                    text: "choutes.com"
                    action: qsTr("Visit")
                    actionIcon: "internet-web-browser"
                    onTriggered: backend.openUrl("https://choutes.com")
                }
                Step {
                    number: 2
                    title: qsTr("Help and bug reports")
                    text: qsTr("Ask questions, report problems, and chat with other ChoutesOS users on the ChoutesOS Discord server.")
                    action: qsTr("Join")
                    actionIcon: "user-group-new"
                    onTriggered: backend.openUrl("https://discord.gg/nYdsKv7Fra")
                }
                Step {
                    number: 3
                    title: qsTr("Support ChoutesOS")
                    text: qsTr("ChoutesOS is free. Donations help its development.")
                    action: qsTr("Donate")
                    actionIcon: "emblem-favorite"
                    onTriggered: backend.openUrl("https://sociabuzz.com/choutesos/donate")
                }
            }
        }
    }

    // Footer: show at login, Back, Next / Finish.
    Rectangle {
        id: footer
        anchors.left: sidebar.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 64
        color: "#15131F"
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 1
            color: "#241F35"
        }
        Row {
            anchors.left: parent.left
            anchors.leftMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Rectangle {
                id: box
                width: 18
                height: 18
                radius: 4
                anchors.verticalCenter: parent.verticalCenter
                color: backend.showAtLogin ? "#5B18E5" : "transparent"
                border.width: 1
                border.color: backend.showAtLogin ? "#7C46F3" : "#4A4361"
                Canvas {
                    anchors.fill: parent
                    visible: backend.showAtLogin
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        c.strokeStyle = "#FFFFFF";
                        c.lineWidth = 2;
                        c.beginPath();
                        c.moveTo(4, 9.5); c.lineTo(7.5, 13); c.lineTo(14, 5.5);
                        c.stroke();
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Show this window at login")
                color: root.textMuted
                font.family: "Inter"
                font.pixelSize: 13
            }
        }
        MouseArea {
            x: 24
            width: 240
            height: parent.height
            cursorShape: Qt.PointingHandCursor
            onClicked: backend.showAtLogin = !backend.showAtLogin
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10
            Btn {
                label: qsTr("Back")
                iconName: "go-previous"
                visible: root.page > 0
                onActivated: root.page = root.page - 1
            }
            Btn {
                label: root.page < root.pageTitles.length - 1 ? qsTr("Next") : qsTr("Finish")
                iconName: root.page < root.pageTitles.length - 1 ? "go-next" : "dialog-ok"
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

    onPageChanged: flick.contentY = 0
}
