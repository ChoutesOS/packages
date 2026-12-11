/*
    Settings > Overview: this computer and its ChoutesOS at a glance (version, kernel, processor,
    graphics, memory, storage, firmware), the state of the updates, and the settings people open
    most. Every value is read from the system when the page opens (backend.overviewInfo).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: root
    anchors.fill: parent
    color: theme.c.bg

    readonly property var info: JSON.parse(backend.overviewInfo || "{}")
    readonly property bool loaded: info.version !== undefined

    Component.onCompleted: backend.refreshOverview()

    component Fact: Rectangle {
        id: fact
        property string glyph
        property string label
        property string value
        property string detail
        width: (facts.width - facts.spacing) / 2
        height: Math.max(86, factText.implicitHeight + 32)
        radius: 18
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        ChoutesIconTile {
            x: 16
            y: 16
            glyph: fact.glyph
            size: 40
        }
        Column {
            id: factText
            x: 70
            y: 16
            width: parent.width - 86
            spacing: 3
            Text {
                text: fact.label
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
            }
            Text {
                width: parent.width
                text: fact.value === "" ? "—" : fact.value
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 15
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                visible: fact.detail !== ""
                text: fact.detail
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }

    component QuickLink: Rectangle {
        id: tile
        property string glyph
        property string label
        property string target
        width: (quick.width - 2 * quick.spacing) / 3
        height: 64
        radius: 16
        color: tileMouse.containsMouse ? theme.c.surfaceHover : theme.c.surface
        border.width: tile.activeFocus ? 2 : 1
        border.color: tile.activeFocus ? theme.c.accent : theme.c.border
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: label
        Keys.onReturnPressed: settingsHost.show(tile.target)
        Keys.onSpacePressed: settingsHost.show(tile.target)
        ChoutesGlyph {
            x: 18
            anchors.verticalCenter: parent.verticalCenter
            name: tile.glyph
            size: 20
            color: theme.c.accentText
        }
        Text {
            x: 50
            width: parent.width - 80
            anchors.verticalCenter: parent.verticalCenter
            text: tile.label
            elide: Text.ElideRight
            color: theme.c.text
            font.family: "Inter"
            font.pixelSize: 14
            font.weight: Font.DemiBold
        }
        ChoutesGlyph {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            name: "chevronRight"
            size: 16
            color: theme.c.textFaint
        }
        MouseArea {
            id: tileMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: settingsHost.show(tile.target)
        }
    }

    Flickable {
        id: flick
        objectName: "page"
        anchors.fill: parent
        contentHeight: content.height + 64
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 40
            y: 36
            width: Math.min(flick.width - 80, 900)
            spacing: 22

            // The system: the ChoutesOS logo, the version, the name of the computer.
            Rectangle {
                width: parent.width
                height: 172
                radius: 26
                clip: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#2A1458" }
                    GradientStop { position: 1.0; color: "#5B18E5" }
                }
                Rectangle {
                    x: parent.width - 240
                    y: -110
                    width: 340
                    height: 340
                    radius: 170
                    color: "#FFFFFF"
                    opacity: 0.07
                }
                Column {
                    x: 32
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 12
                    Image {
                        source: "file:///usr/share/choutes/logo/choutesos-lockup-white.svg"
                        sourceSize.height: 46
                        height: 46
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                    }
                    Text {
                        text: root.loaded ? qsTr("Version %1").arg(root.info.version) : qsTr("Reading this computer…")
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: 17
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: root.loaded
                        text: [root.info.model, root.info.hostname].filter(function(s) { return !!s; }).join("  ·  ")
                        color: "#E4DAFF"
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                }
            }

            // The updates of the system.
            Rectangle {
                width: parent.width
                height: 76
                radius: 18
                visible: root.loaded
                color: root.info.updates > 0 ? theme.c.accentSoft : theme.c.surface
                border.width: 1
                border.color: root.info.updates > 0 ? theme.c.accentSoftBorder : theme.c.border
                ChoutesIconTile {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    glyph: root.info.updates > 0 ? "download" : "check"
                    tone: root.info.updates > 0 ? "accent" : "success"
                    size: 44
                }
                Column {
                    x: 76
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 76 - 190
                    spacing: 3
                    Text {
                        text: root.info.updates > 0 ? qsTr("%n update(s) ready to install", "", root.info.updates)
                                                    : qsTr("ChoutesOS is up to date")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }
                    Text {
                        text: root.info.checked ? qsTr("Last checked %1").arg(root.info.checked) : qsTr("Not checked yet")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                    }
                }
                ChoutesButton {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    label: qsTr("System Updates")
                    primary: root.info.updates > 0
                    onActivated: settingsHost.show("updates")
                }
            }

            Grid {
                id: facts
                width: parent.width
                columns: 2
                spacing: 14
                visible: root.loaded
                Fact { glyph: "kernel"; label: qsTr("Kernel"); value: root.info.kernelName || ""; detail: root.info.kernel || "" }
                Fact { glyph: "cpu"; label: qsTr("Processor"); value: root.info.cpu || ""; detail: root.info.cpuDetail || "" }
                Fact { glyph: "gpu"; label: qsTr("Graphics"); value: (root.info.gpus || []).join("\n") }
                Fact { glyph: "chip"; label: qsTr("Memory"); value: root.info.memory || "" }
                Fact { glyph: "layers"; label: qsTr("Storage"); value: root.info.storage || ""; detail: root.info.storageDetail || "" }
                Fact { glyph: "shield"; label: qsTr("Firmware"); value: root.info.firmware || ""; detail: root.info.secureBoot || "" }
                Fact { glyph: "monitor"; label: qsTr("Desktop"); value: root.info.desktop || ""; detail: root.info.session || "" }
                Fact { glyph: "info"; label: qsTr("Developer"); value: "Choutes Project"; detail: "choutes.com" }
            }

            Text {
                text: qsTr("Often used")
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 17
                font.weight: Font.DemiBold
            }
            Grid {
                id: quick
                width: parent.width
                columns: 3
                spacing: 12
                QuickLink { glyph: "sparkles"; label: qsTr("Appearance"); target: "appearance" }
                QuickLink { glyph: "monitor"; label: qsTr("Display"); target: "display" }
                QuickLink { glyph: "wifi"; label: qsTr("Network and Internet"); target: "network" }
                QuickLink { glyph: "gpu"; label: qsTr("Hardware and Drivers"); target: "drivers" }
                QuickLink { glyph: "history"; label: qsTr("Restore Points"); target: "restore" }
                QuickLink { glyph: "broom"; label: qsTr("Maintenance"); target: "maintenance" }
            }
        }
    }
}
