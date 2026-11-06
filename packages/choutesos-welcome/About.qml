/*
    About ChoutesOS: the version and this computer, why ChoutesOS exists, how to support it,
    and the legal notices, on four tabs. Follows the light or dark colours of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 860
    height: 600
    minimumWidth: 760
    minimumHeight: 540
    visible: true
    color: theme.c.bg
    title: qsTr("About ChoutesOS")

    readonly property var info: JSON.parse(backend.systemInfo)
    // 0 Overview, 1 Project, 2 Support, 3 Legal
    property int tab: 0
    readonly property var tabs: [qsTr("Overview"), qsTr("Project"), qsTr("Support"), qsTr("Legal")]

    // One line of the system information: name on the left, value on the right.
    component InfoLine: Item {
        id: infoLine
        property string label
        property string value
        property bool last: false
        width: parent ? parent.width : 0
        height: 46
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            text: infoLine.label
            color: theme.c.textMuted
            font.family: "Inter"
            font.pixelSize: 13
        }
        Text {
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, parent.width * 0.62)
            horizontalAlignment: Text.AlignRight
            text: infoLine.value
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
            elide: Text.ElideRight
        }
        Rectangle {
            visible: !infoLine.last
            anchors.bottom: parent.bottom
            x: 18
            width: parent.width - 36
            height: 1
            color: theme.c.divider
        }
    }

    // A block of text with a heading.
    component Section: Column {
        id: section
        property string heading
        property string body
        width: parent ? parent.width : 0
        spacing: 6
        Text {
            text: section.heading
            color: theme.c.accentText
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 1.1
            font.capitalization: Font.AllUppercase
        }
        Text {
            width: parent.width
            text: section.body
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 14
            lineHeight: 1.35
            wrapMode: Text.WordWrap
        }
    }

    component Chip: Rectangle {
        id: chip
        property string label
        width: chipText.implicitWidth + 24
        height: 30
        radius: 15
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        Text {
            id: chipText
            anchors.centerIn: parent
            text: chip.label
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    // Left: the logo, the name, and the version.
    Rectangle {
        id: side
        width: 290
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        gradient: Gradient {
            GradientStop { position: 0.0; color: theme.c.heroTop }
            GradientStop { position: 1.0; color: theme.c.sidebar }
        }
        Rectangle { anchors.right: parent.right; width: 1; height: parent.height; color: theme.c.divider }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.14)
            width: parent.width - 48
            spacing: 14
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 150
                height: 150
                Rectangle {
                    anchors.centerIn: parent
                    width: 150
                    height: 150
                    radius: 75
                    color: theme.c.glow
                }
                Image {
                    id: logo
                    anchors.centerIn: parent
                    width: 112
                    height: 112
                    source: "file:///usr/share/icons/hicolor/256x256/apps/choutesos.png"
                    sourceSize.width: 224
                    sourceSize.height: 224
                    smooth: true
                    mipmap: true
                    scale: 0.9
                    Component.onCompleted: scale = 1
                    Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.OutBack } }
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "ChoutesOS"
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 30
                font.weight: Font.Bold
            }
            ChoutesBadge {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.info.version !== "" ? qsTr("Version %1").arg(root.info.version) : qsTr("Rolling release")
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("For gaming and everyday computing")
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }

        // Links.
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 26
            spacing: 10
            Repeater {
                model: [
                    { glyph: "globe", url: "https://choutes.com", tip: "choutes.com" },
                    { glyph: "users", url: "https://discord.gg/nYdsKv7Fra", tip: "Discord" },
                    { glyph: "code", url: "https://github.com/ChoutesOS", tip: "GitHub" },
                    { glyph: "heart", url: "https://sociabuzz.com/choutesos/donate", tip: qsTr("Donate") }
                ]
                Rectangle {
                    id: link
                    required property var modelData
                    width: 40
                    height: 40
                    radius: 12
                    color: linkArea.containsMouse ? theme.c.surfaceHover : theme.c.surface
                    border.width: 1
                    border.color: linkArea.containsMouse ? theme.c.accentSoftBorder : theme.c.border
                    Behavior on color { ColorAnimation { duration: 120 } }
                    ChoutesGlyph {
                        anchors.centerIn: parent
                        size: 18
                        name: link.modelData.glyph
                        color: linkArea.containsMouse ? theme.c.accentText : theme.c.textMuted
                    }
                    MouseArea {
                        id: linkArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: backend.openUrl(link.modelData.url)
                    }
                    Controls.ToolTip.visible: linkArea.containsMouse
                    Controls.ToolTip.text: link.modelData.tip
                    Controls.ToolTip.delay: 500
                }
            }
        }
    }

    // Right: the tabs.
    Item {
        id: main
        anchors.left: side.right
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: footer.top

        Rectangle {
            id: tabBar
            x: 32
            y: 24
            width: tabRow.width + 8
            height: 38
            radius: 19
            color: theme.c.surface
            border.width: 1
            border.color: theme.c.border
            Row {
                id: tabRow
                x: 4
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: root.tabs
                    Rectangle {
                        id: tabItem
                        required property string modelData
                        required property int index
                        readonly property bool current: tabItem.index === root.tab
                        width: tabText.implicitWidth + 30
                        height: 30
                        radius: 15
                        color: tabItem.current ? theme.c.accent : tabArea.containsMouse ? theme.c.surfaceHover : "transparent"
                        Behavior on color { ColorAnimation { duration: 140 } }
                        Text {
                            id: tabText
                            anchors.centerIn: parent
                            text: tabItem.modelData
                            color: tabItem.current ? theme.c.onAccent : theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: tabArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.tab = tabItem.index; flick.contentY = 0; }
                        }
                    }
                }
            }
        }

        Flickable {
            id: flick
            objectName: "page"    // found by the package check
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: tabBar.bottom
            anchors.topMargin: 18
            anchors.bottom: parent.bottom
            contentHeight: pages.height + 28
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: Controls.ScrollBar { }

            Item {
                id: pages
                x: 32
                width: flick.width - 64
                height: [overview, project, support, legal][root.tab].height

                // Overview: the version and this computer.
                Column {
                    id: overview
                    width: parent.width
                    visible: root.tab === 0
                    spacing: 16
                    Text {
                        width: parent.width
                        text: qsTr("This computer")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 20
                        font.weight: Font.Bold
                    }
                    Rectangle {
                        width: parent.width
                        height: infoColumn.height
                        radius: 14
                        color: theme.c.surface
                        border.width: 1
                        border.color: theme.c.border
                        Column {
                            id: infoColumn
                            width: parent.width
                            InfoLine { label: qsTr("Version"); value: root.info.version !== "" ? "ChoutesOS " + root.info.version : "ChoutesOS" }
                            InfoLine { label: qsTr("Desktop"); value: "KDE Plasma" + (root.info.plasma !== "" ? " " + root.info.plasma : "") }
                            InfoLine { label: qsTr("Kernel"); value: root.info.kernel || "" }
                            InfoLine { label: qsTr("Processor"); value: root.info.cpu || qsTr("Unknown") }
                            InfoLine { label: qsTr("Graphics"); value: root.info.gpu || qsTr("Unknown") }
                            InfoLine { label: qsTr("Memory"); value: root.info.memory || qsTr("Unknown"); last: true }
                        }
                    }
                    Text {
                        width: parent.width
                        text: qsTr("ChoutesOS is updated through the App Store. A new version of ChoutesOS arrives as a normal update; you never need to install it again.")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                        lineHeight: 1.3
                        wrapMode: Text.WordWrap
                    }
                    Row {
                        spacing: 10
                        ChoutesButton {
                            label: qsTr("App Store")
                            glyph: "store"
                            onActivated: backend.openApp("store")
                        }
                        ChoutesButton {
                            label: qsTr("Driver Manager")
                            glyph: "cpu"
                            onActivated: backend.openApp("drivers")
                        }
                    }
                }

                // Project: why ChoutesOS exists.
                Column {
                    id: project
                    width: parent.width
                    visible: root.tab === 1
                    spacing: 20
                    Section {
                        heading: qsTr("Why ChoutesOS")
                        body: qsTr("ChoutesOS was created so that anyone can play their games and do their everyday work on Linux without spending hours setting the system up. It brings the speed of a rolling release together with a polished KDE Plasma desktop of its own, a full-screen installer that works without the internet, and the tools for gaming, from Steam and Proton to GameMode and MangoHud, ready from the first start.")
                    }
                    Section {
                        heading: qsTr("Our goals")
                        body: qsTr("A fast and stable system on new and older computers, drivers and applications that just work, updates that can be undone, and a desktop with its own identity. ChoutesOS is free to download and use.")
                    }
                    Section {
                        heading: qsTr("Made in Malaysia")
                        body: qsTr("ChoutesOS is created and maintained in Malaysia, together with the ChoutesOS community.")
                    }
                    Column {
                        width: parent.width
                        spacing: 10
                        Text {
                            text: qsTr("Built on")
                            color: theme.c.accentText
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.Bold
                            font.letterSpacing: 1.1
                            font.capitalization: Font.AllUppercase
                        }
                        Flow {
                            width: parent.width
                            spacing: 8
                            Chip { label: "Arch Linux" }
                            Chip { label: "KDE Plasma" }
                            Chip { label: "XanMod" }
                            Chip { label: "Calamares" }
                            Chip { label: "Flathub" }
                            Chip { label: "Mesa" }
                        }
                    }
                }

                // Support: donate and the community.
                Column {
                    id: support
                    width: parent.width
                    visible: root.tab === 2
                    spacing: 16
                    Rectangle {
                        width: parent.width
                        height: supportColumn.implicitHeight + 48
                        radius: 18
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: theme.c.supportStart }
                            GradientStop { position: 1.0; color: theme.c.supportEnd }
                        }
                        border.width: 1
                        border.color: theme.c.accentSoftBorder
                        Column {
                            id: supportColumn
                            x: 24
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 48
                            spacing: 10
                            ChoutesIconTile {
                                size: 46
                                tone: "accent"
                                glyph: "heart"
                            }
                            Text {
                                text: qsTr("Support ChoutesOS")
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 18
                                font.weight: Font.Bold
                            }
                            Text {
                                width: parent.width
                                text: qsTr("ChoutesOS is free and made in our free time. A donation pays for the work on new versions and helps to keep ChoutesOS going.")
                                color: theme.c.textMuted
                                font.family: "Inter"
                                font.pixelSize: 13
                                lineHeight: 1.3
                                wrapMode: Text.WordWrap
                            }
                            ChoutesButton {
                                primary: true
                                label: qsTr("Donate")
                                glyph: "heart"
                                onActivated: backend.openUrl("https://sociabuzz.com/choutesos/donate")
                            }
                        }
                    }
                    Section {
                        heading: qsTr("Help and community")
                        body: qsTr("Questions, bug reports, and ideas are welcome on the ChoutesOS Discord server. When you report a problem, run choutesos-diag in Konsole and attach the file choutesos-diag.txt from your home folder.")
                    }
                    Row {
                        spacing: 10
                        ChoutesButton {
                            label: qsTr("Discord")
                            glyph: "users"
                            onActivated: backend.openUrl("https://discord.gg/nYdsKv7Fra")
                        }
                        ChoutesButton {
                            label: "choutes.com"
                            glyph: "globe"
                            onActivated: backend.openUrl("https://choutes.com")
                        }
                    }
                }

                // Legal notices.
                Column {
                    id: legal
                    width: parent.width
                    visible: root.tab === 3
                    spacing: 16
                    Section {
                        heading: qsTr("Copyright")
                        body: qsTr("© 2026 ChoutesOS. All rights reserved. ChoutesOS and the ChoutesOS logo are trademarks of ChoutesOS.")
                    }
                    Section {
                        heading: qsTr("Licenses")
                        body: qsTr("The source code of ChoutesOS is licensed under the GNU General Public License, version 3 or later. The ChoutesOS name, logo, and artwork are not covered by that license. Every other part of the system keeps the license of its own project.")
                    }
                    Section {
                        heading: qsTr("Trademarks")
                        body: qsTr("Linux® is the registered trademark of Linus Torvalds in the U.S. and other countries. Arch Linux, KDE, and Plasma are trademarks of their respective owners. ChoutesOS is an independent project and is not affiliated with Arch Linux.")
                    }
                }
            }
        }
    }

    Rectangle {
        id: footer
        anchors.left: side.right
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 64
        color: theme.c.surface
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: theme.c.divider }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            text: "© 2026 ChoutesOS"
            color: theme.c.textFaint
            font.family: "Inter"
            font.pixelSize: 12
        }
        ChoutesButton {
            anchors.right: parent.right
            anchors.rightMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Close")
            onActivated: Qt.quit()
        }
    }
}
