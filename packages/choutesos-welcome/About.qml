/*
    About ChoutesOS: why ChoutesOS exists, who makes it, the version, and how to support it.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami

Window {
    id: root
    width: 820
    height: 700
    minimumWidth: 680
    minimumHeight: 560
    visible: true
    color: "#15131F"
    title: qsTr("About ChoutesOS")

    readonly property var info: JSON.parse(backend.systemInfo)

    component Section: Column {
        property string heading
        property string body
        width: parent ? parent.width : 0
        spacing: 8
        Text {
            text: parent.heading
            color: "#A57CFF"
            font.family: "Inter"
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 1.6
            font.capitalization: Font.AllUppercase
        }
        Text {
            width: parent.width
            text: parent.body
            color: "#DCD8EA"
            font.family: "Inter"
            font.pixelSize: 14
            lineHeight: 1.35
            wrapMode: Text.WordWrap
        }
    }

    component Chip: Rectangle {
        property string label
        width: chipText.implicitWidth + 24
        height: 30
        radius: 15
        color: "#211C33"
        border.width: 1
        border.color: "#3A3254"
        Text {
            id: chipText
            anchors.centerIn: parent
            text: parent.label
            color: "#DCD8EA"
            font.family: "Inter"
            font.pixelSize: 12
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
            height: 250
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2A1560" }
                GradientStop { position: 1.0; color: "#15131F" }
            }
            Rectangle {
                anchors.centerIn: logo
                width: 210
                height: 210
                radius: 105
                color: "#335B18E5"
            }
            Image {
                id: logo
                anchors.horizontalCenter: parent.horizontalCenter
                y: 34
                width: 112
                height: 112
                source: "file:///usr/share/icons/hicolor/256x256/apps/choutesos.png"
                sourceSize.width: 224
                sourceSize.height: 224
                smooth: true
            }
            Text {
                id: name
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: logo.bottom
                anchors.topMargin: 16
                text: "ChoutesOS"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 32
                font.weight: Font.Bold
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: name.bottom
                anchors.topMargin: 6
                text: root.info.version !== "" ? qsTr("Version %1").arg(root.info.version) : qsTr("Rolling release")
                color: "#C9B3FF"
                font.family: "Inter"
                font.pixelSize: 14
            }
        }

        Column {
            id: content
            anchors.top: hero.bottom
            anchors.topMargin: 8
            x: 48
            width: flick.width - 96
            spacing: 26

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("A Linux distribution for gaming and everyday computing.")
                color: "#FFFFFF"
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
                body: qsTr("ChoutesOS is created and maintained by Muhammad Wafiq in Malaysia, together with the ChoutesOS community.")
            }

            Column {
                width: parent.width
                spacing: 10
                Text {
                    text: qsTr("Built on")
                    color: "#A57CFF"
                    font.family: "Inter"
                    font.pixelSize: 12
                    font.weight: Font.Bold
                    font.letterSpacing: 1.6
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
                height: supportRow.implicitHeight + 40
                radius: 16
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#3B1A86" }
                    GradientStop { position: 1.0; color: "#221A3A" }
                }
                border.width: 1
                border.color: "#5B3BB0"
                Row {
                    id: supportRow
                    x: 22
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 44
                    spacing: 18
                    Kirigami.Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        height: 36
                        source: "emblem-favorite"
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 36 - donate.width - 36
                        spacing: 4
                        Text {
                            text: qsTr("Support ChoutesOS")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 16
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            text: qsTr("ChoutesOS is free. A donation helps to keep it going.")
                            color: "#DCD8EA"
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
                text: qsTr("ChoutesOS is copyrighted since 2026 by Muhammad Wafiq. The ChoutesOS name, logo, and artwork are trademarks of Muhammad Wafiq. All rights reserved.") + "\n"
                      + qsTr("Linux® is the registered trademark of Linus Torvalds in the U.S. and other countries. Arch Linux, KDE, and Plasma are trademarks of their respective owners.") + "\n"
                      + qsTr("ChoutesOS is an independent project and is not affiliated with Arch Linux. Its source code is licensed under the GNU General Public License, version 3 or later; the ChoutesOS name, logo, and artwork are not covered by that license.")
                color: "#6E6886"
                font.family: "Inter"
                font.pixelSize: 12
                lineHeight: 1.3
                wrapMode: Text.WordWrap
            }
        }
    }

    Rectangle {
        id: footer
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 56
        color: "#1A1726"
        Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: "#2E2843" }
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("Kernel %1").arg(root.info.kernel)
            color: "#8C86A3"
            font.family: "Inter"
            font.pixelSize: 12
        }
        ChoutesButton {
            anchors.right: parent.right
            anchors.rightMargin: 28
            anchors.verticalCenter: parent.verticalCenter
            label: qsTr("Close")
            onActivated: Qt.quit()
        }
    }
}
