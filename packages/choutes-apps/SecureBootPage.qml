/*
    Settings > Secure Boot (directive v12 §43.9 to §43.15): the state of Secure Boot on this computer and of
    ChoutesOS, and the one-time preparation: a Machine Owner Key made on this computer (it never leaves it),
    GRUB and the kernels signed with it, the shim of Microsoft in front of GRUB, and the key handed to the
    firmware for enrolment at the next start (blue MOK screen, with a one-time password shown here). The
    ChoutesOS kernels and their NVIDIA drivers have signed modules already. Secure Boot stays optional.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls

Rectangle {
    id: root
    anchors.fill: parent
    color: theme.c.bg
    property string title: qsTr("Secure Boot")

    readonly property var info: JSON.parse(backend.secureBootInfo || "{}")
    readonly property bool loaded: info.uefi !== undefined
    readonly property bool working: backend.task === "secureboot"
    readonly property bool sbOn: info.secureboot === "on"
    readonly property bool prepared: info.enrolled === "1" && info.shim === "1" && info.kernels_unsigned === "0"
    readonly property bool pending: info.pending === "1"

    Component.onCompleted: backend.refreshSecureBoot()

    component Card: Rectangle {
        width: parent ? parent.width : 0
        radius: 18
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
    }
    component SbState: Row {
        id: st
        property bool good
        property string label
        property string detail
        width: parent ? parent.width : 0
        spacing: 12
        ChoutesIconTile { glyph: st.good ? "check" : "dot"; tone: st.good ? "success" : "neutral"; size: 34 }
        Column {
            width: st.width - 46
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text { width: parent.width; text: st.label; color: theme.c.text; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold; wrapMode: Text.WordWrap }
            Text { width: parent.width; visible: st.detail !== ""; text: st.detail; color: theme.c.textMuted; font.family: "Inter"; font.pixelSize: 12; wrapMode: Text.WordWrap }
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
            spacing: 20

            Row {
                spacing: 16
                ChoutesIconTile { glyph: "shield"; tone: "accent"; size: 56 }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    Text { text: qsTr("Secure Boot"); color: theme.c.text; font.family: "Inter"; font.pixelSize: 28; font.weight: Font.Bold }
                    Text {
                        width: content.width - 80
                        text: !root.loaded ? qsTr("Reading the firmware…")
                              : !root.info.uefi ? qsTr("This computer starts in BIOS (legacy) mode: Secure Boot does not apply.")
                              : root.sbOn ? qsTr("Secure Boot is on, and ChoutesOS starts with it.")
                              : root.prepared ? qsTr("ChoutesOS is ready for Secure Boot. You can turn it on in the firmware settings.")
                              : qsTr("Secure Boot is off. ChoutesOS works with or without it.")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 14
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Card {
                visible: root.loaded && !!root.info.uefi
                height: states.height + 36
                Column {
                    id: states
                    x: 18
                    y: 18
                    width: parent.width - 36
                    spacing: 14
                    SbState { good: root.sbOn; label: root.sbOn ? qsTr("Secure Boot is on in the firmware") : qsTr("Secure Boot is off in the firmware") }
                    SbState { good: root.info.key === "1"; label: root.info.key === "1" ? qsTr("This computer has its own ChoutesOS key") : qsTr("No key yet")
                            detail: qsTr("Made on this computer when it is prepared; it never leaves it.") }
                    SbState { good: root.info.enrolled === "1"
                            label: root.info.enrolled === "1" ? qsTr("The firmware trusts the key") : root.pending ? qsTr("The key waits for the next start") : qsTr("The firmware does not know the key yet") }
                    SbState { good: root.info.shim === "1"; label: root.info.shim === "1" ? qsTr("The signed start program (shim and GRUB) is installed") : qsTr("The signed start program is not installed yet") }
                    SbState { good: root.info.kernels_unsigned === "0" && root.info.kernels !== "0"
                            label: qsTr("%1 of %2 kernels signed").arg(Number(root.info.kernels || 0) - Number(root.info.kernels_unsigned || 0)).arg(root.info.kernels || 0)
                            detail: qsTr("The kernels are signed again after every update; the modules of the ChoutesOS kernels and their NVIDIA drivers are signed when they are built.") }
                }
            }

            // After the preparation: what the blue screen at the next start asks for.
            Card {
                visible: root.pending
                height: steps.height + 36
                color: theme.c.accentSoft
                border.color: theme.c.accentSoftBorder
                Column {
                    id: steps
                    x: 18
                    y: 18
                    width: parent.width - 36
                    spacing: 10
                    Text { text: qsTr("At the next start"); color: theme.c.text; font.family: "Inter"; font.pixelSize: 16; font.weight: Font.DemiBold }
                    Text {
                        width: parent.width
                        text: qsTr("A blue screen (Shim UEFI key management) appears. Press a key within 10 seconds, then choose:\n1. Enroll MOK\n2. Continue\n3. Yes\n4. Type the password below (the numbers only)\n5. Reboot\nThen turn on Secure Boot in the firmware settings, if it is off.")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 14
                        lineHeight: 1.3
                        wrapMode: Text.WordWrap
                    }
                    Rectangle {
                        visible: (root.info.password || "") !== ""
                        width: pw.implicitWidth + 40
                        height: 52
                        radius: 14
                        color: theme.c.surface
                        border.width: 1
                        border.color: theme.c.accent
                        Text {
                            id: pw
                            anchors.centerIn: parent
                            text: root.info.password || ""
                            color: theme.c.text
                            font.family: "monospace"
                            font.pixelSize: 26
                            font.weight: Font.Bold
                            font.letterSpacing: 4
                        }
                    }
                }
            }

            Row {
                spacing: 12
                visible: root.loaded && !!root.info.uefi
                ChoutesButton {
                    visible: !root.prepared && !root.pending
                    active: !root.working
                    primary: true
                    glyph: "shield"
                    label: qsTr("Prepare for Secure Boot")
                    onActivated: backend.prepareSecureBoot()
                }
                ChoutesButton {
                    visible: root.pending
                    primary: true
                    glyph: "refresh"
                    label: qsTr("Restart now")
                    onActivated: backend.restartComputer()
                }
                ChoutesButton {
                    glyph: "refresh"
                    label: qsTr("Check again")
                    active: !root.working
                    onActivated: backend.refreshSecureBoot()
                }
            }

            Card {
                visible: root.working || backend.taskResult !== ""
                height: taskText.implicitHeight + 32
                Text {
                    id: taskText
                    x: 18
                    y: 16
                    width: parent.width - 36
                    text: root.working ? backend.taskStatus : backend.taskResult.replace(/^(ok|error): /, "")
                    color: theme.c.textMuted
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            Text {
                width: parent.width
                text: qsTr("Secure Boot needs the keys of Microsoft in the firmware (most computers have them). The installation medium itself starts only with Secure Boot off.")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }
}
