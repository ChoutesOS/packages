/*
    About ChoutesOS: why ChoutesOS exists, where it is made, the version, and how to support it.
    Follows the light or dark colours of the system.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 780
    height: 720
    minimumWidth: 680
    minimumHeight: 560
    visible: true
    color: theme.c.bg
    title: qsTr("About ChoutesOS")

    readonly property var info: JSON.parse(backend.systemInfo)

    component Section: Rectangle {
        id: section
        property string heading
        property string body
        width: parent ? parent.width : 0
        height: sectionColumn.implicitHeight + 40
        radius: 16
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        Column {
            id: sectionColumn
            x: 22
            y: 20
            width: parent.width - 44
            spacing: 8
            Text {
                text: section.heading
                color: theme.c.accentText
                font.family: "Inter"
                font.pixelSize: 12
                font.weight: Font.Bold
                font.letterSpacing: 1.2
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
    }

    component Chip: Rectangle {
        id: chip
        property string label
        width: chipText.implicitWidth + 26
        height: 32
        radius: 16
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

    Flickable {
        id: flick
        objectName: "page"    // found by the package check
        anchors.fill: parent
        anchors.bottomMargin: footer.height
        // The page starts below the hero, so the hero counts in the scroll height.
        contentHeight: content.y + content.height + 40
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        // Hero: logo, name, version.
        Rectangle {
            id: hero
            width: parent.width
            height: 270
            gradient: Gradient {
                GradientStop { position: 0.0; color: theme.c.heroTop }
                GradientStop { position: 1.0; color: theme.c.bg }
            }
            Rectangle {
                anchors.centerIn: logo
                width: 200
                height: 200
                radius: 100
                color: theme.c.glow
            }
            Image {
                id: logo
                anchors.horizontalCenter: parent.horizontalCenter
                y: 40
                width: 108
                height: 108
                source: "file:///usr/share/icons/hicolor/256x256/apps/choutesos.png"
                sourceSize.width: 216
                sourceSize.height: 216
                smooth: true
                mipmap: true
                scale: 0.88
                Component.onCompleted: scale = 1
                Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.OutBack } }
            }
            Text {
                id: name
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logo.bottom
                anchors.topMargin: 18
                text: "ChoutesOS"
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 32
                font.weight: Font.Bold
            }
            ChoutesBadge {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: name.bottom
                anchors.topMargin: 10
                text: root.info.version !== "" ? qsTr("Version %1").arg(root.info.version) : qsTr("Rolling release")
            }
        }

        Column {
            id: content
            anchors.top: hero.bottom
            anchors.topMargin: 4
            x: 40
            width: flick.width - 80
            spacing: 16
            opacity: 0
            transform: Translate { id: shift; y: 16 }
            Component.onCompleted: intro.start()
            ParallelAnimation {
                id: intro
                NumberAnimation { target: content; property: "opacity"; to: 1; duration: 420; easing.type: Easing.OutCubic }
                NumberAnimation { target: shift; property: "y"; to: 0; duration: 420; easing.type: Easing.OutCubic }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                bottomPadding: 6
                text: qsTr("A Linux distribution for gaming and everyday computing.")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 17
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }

            Section {
                heading: qsTr("Why ChoutesOS")
                body: qsTr("ChoutesOS was created so that anyone can play their games and do their everyday work on Linux without spending hours setting the system up. It brings the speed and the rolling updates of Arch Linux together with a polished KDE Plasma desktop of its own, a full-screen installer that works without the internet, and the tools for gaming, from Steam and Proton to GameMode and MangoHud, ready from the first start.")
            }
            Section {
                heading: qsTr("Our goals")
                body: qsTr("A fast and stable system on new and older computers, drivers and applications that just work, updates that can be undone, and a desktop with its own identity. ChoutesOS stays free, and its source code is open for everyone.")
            }
            Section {
                heading: qsTr("Made in Malaysia")
                body: qsTr("ChoutesOS is created and maintained in Malaysia, together with the ChoutesOS community.")
            }

            Column {
                width: parent.width
                spacing: 10
                topPadding: 6
                Text {
                    text: qsTr("Built on")
                    color: theme.c.textFaint
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.2
                    font.capitalization: Font.AllUppercase
                }
                Flow {
                    width: parent.width
                    spacing: 8
                    Chip { label: "Arch Linux" }
                    Chip { label: "KDE Plasma" + (root.info.plasma !== "" ? " " + root.info.plasma : "") }
                    Chip { label: "XanMod kernel" }
                    Chip { label: "Calamares" }
                    Chip { label: "Flathub" }
                    Chip { label: "Mesa" }
                }
            }

            // Support the project.
            Rectangle {
                width: parent.width
                height: supportRow.implicitHeight + 44
                radius: 18
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: theme.c.supportStart }
                    GradientStop { position: 1.0; color: theme.c.supportEnd }
                }
                border.width: 1
                border.color: theme.c.accentSoftBorder
                Row {
                    id: supportRow
                    x: 22
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 44
                    spacing: 18
                    ChoutesIconTile {
                        anchors.verticalCenter: parent.verticalCenter
                        size: 46
                        tone: "accent"
                        iconName: "emblem-favorite"
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 46 - donate.width - 36
                        spacing: 4
                        Text {
                            text: qsTr("Support ChoutesOS")
                            color: theme.c.text
                            font.family: "Inter"
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: qsTr("ChoutesOS is free. A donation helps to keep it going.")
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                    }
                    ChoutesButton {
                        id: donate
                        anchors.verticalCenter: parent.verticalCenter
                        primary: true
                        label: qsTr("Donate")
                        iconName: "emblem-favorite"
                        onActivated: backend.openUrl("https://sociabuzz.com/choutesos/donate")
                    }
                }
            }

            Flow {
                width: parent.width
                spacing: 10
                ChoutesButton {
                    label: "choutes.com"
                    iconName: "internet-web-browser"
                    onActivated: backend.openUrl("https://choutes.com")
                }
                ChoutesButton {
                    label: qsTr("Discord")
                    iconName: "user-group-new"
                    onActivated: backend.openUrl("https://discord.gg/nYdsKv7Fra")
                }
                ChoutesButton {
                    label: "GitHub"
                    iconName: "vcs-normal"
                    onActivated: backend.openUrl("https://github.com/ChoutesOS")
                }
            }

            Text {
                width: parent.width
                topPadding: 4
                text: qsTr("ChoutesOS is copyrighted since 2026 by the ChoutesOS project. The ChoutesOS name, logo, and artwork are trademarks of the ChoutesOS project. All rights reserved.") + "\n"
                      + qsTr("Linux® is the registered trademark of Linus Torvalds in the U.S. and other countries. Arch Linux, KDE, and Plasma are trademarks of their respective owners.") + "\n"
                      + qsTr("ChoutesOS is an independent project and is not affiliated with Arch Linux. Its source code is licensed under the GNU General Public License, version 3 or later; the ChoutesOS name, logo, and artwork are not covered by that license.")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 11
                lineHeight: 1.35
                wrapMode: Text.WordWrap
            }
        }
    }

    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 64
        color: theme.c.surface
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: theme.c.divider }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 32
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Kernel %1").arg(root.info.kernel)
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
