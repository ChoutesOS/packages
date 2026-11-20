/*
    Kernel Manager: the Choutes Project kernel (built for newer processors, x86-64-v3) or the
    Choutes Project LTS kernel (long-term support, every 64-bit processor). One kernel is
    installed; switching installs the other, checks it, and removes the one before. A processor
    without x86-64-v3 can only use the LTS kernel.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls

Window {
    id: root
    width: 920
    height: 700
    minimumWidth: 760
    minimumHeight: 560
    visible: true
    color: theme.c.bg
    title: qsTr("Kernel Manager")

    ChoutesBackdrop { }

    readonly property var info: JSON.parse(backend.kernelInfo || "{}")
    readonly property bool loaded: info.running !== undefined
    readonly property bool working: backend.task === "kernel"
    property string asking: ""

    Component.onCompleted: backend.refreshKernel()

    function installedName() {
        var list = root.info.installed || [];
        for (var i = 0; i < list.length; i++)
            if (list[i].name === "linux-choutesproject" || list[i].name === "linux-choutesproject-lts")
                return list[i].name;
        return "";
    }

    Flickable {
        id: flick
        objectName: "page"
        anchors.fill: parent
        contentHeight: content.height + 56
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: Controls.ScrollBar { }

        Column {
            id: content
            x: 36
            y: 32
            width: flick.width - 72
            spacing: 18

            // What runs now.
            Rectangle {
                width: parent.width
                height: 150
                radius: 24
                clip: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#0E3B5C" }
                    GradientStop { position: 1.0; color: "#2563EB" }
                }
                Rectangle {
                    x: parent.width - 200
                    y: -80
                    width: 280
                    height: 280
                    radius: 140
                    color: "#FFFFFF"
                    opacity: 0.06
                }
                Row {
                    x: 28
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 20
                    Rectangle {
                        width: 76
                        height: 76
                        radius: 22
                        color: "#26FFFFFF"
                        ChoutesGlyph {
                            anchors.centerIn: parent
                            name: "kernel"
                            size: 38
                            color: "#FFFFFF"
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Text {
                            text: qsTr("Kernel Manager")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 26
                            font.weight: Font.Bold
                        }
                        Text {
                            text: root.loaded ? qsTr("Running now: %1").arg(root.info.running) : qsTr("Reading the kernels…")
                            color: "#DCE8FF"
                            font.family: "Inter"
                            font.pixelSize: 14
                        }
                        Text {
                            visible: root.loaded
                            text: root.info.v3 ? qsTr("This processor supports both Choutes Project kernels.")
                                               : qsTr("This processor supports the LTS kernel (the other one needs a newer processor).")
                            color: "#DCE8FF"
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                    }
                }
            }

            Rectangle {
                width: parent.width
                visible: root.loaded && !!root.info.secureBoot
                height: visible ? sbText.implicitHeight + 28 : 0
                radius: 14
                color: theme.c.warningSoft
                border.width: 1
                border.color: theme.c.warningBorder
                Text {
                    id: sbText
                    x: 16
                    y: 14
                    width: parent.width - 32
                    text: qsTr("Secure Boot is on. The kernel stays as it is, so that the computer keeps starting. To switch kernels, turn Secure Boot off in the firmware settings first.")
                    color: theme.c.warningText
                    font.family: "Inter"
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            // The two kernels.
            Repeater {
                model: [
                    { id: "choutes", pkg: "linux-choutesproject", name: qsTr("Choutes Project kernel"),
                      text: qsTr("The fastest choice for games and everyday use: built for newer processors (Intel 4th generation, AMD Ryzen, and newer), with a quick response of the desktop."),
                      glyph: "rocket", needsV3: true },
                    { id: "lts", pkg: "linux-choutesproject-lts", name: qsTr("Choutes Project LTS kernel"),
                      text: qsTr("Long-term support: changes less often and works on every 64-bit processor. The safe choice for older computers and when something does not work with the other one."),
                      glyph: "shield", needsV3: false }
                ]
                Rectangle {
                    id: kcard
                    required property var modelData
                    readonly property bool installedHere: root.installedName() === kcard.modelData.pkg
                    readonly property bool running: root.info.pkgbase === kcard.modelData.pkg
                    readonly property bool supported: !kcard.modelData.needsV3 || !!root.info.v3
                    readonly property string version: (root.info.available || {})[kcard.modelData.pkg] || ""
                    width: content.width
                    height: kcol.implicitHeight + 40
                    radius: 20
                    color: theme.c.surface
                    border.width: kcard.installedHere ? 2 : 1
                    border.color: kcard.installedHere ? theme.c.accent : theme.c.border
                    opacity: kcard.supported ? 1 : 0.6
                    ChoutesIconTile {
                        id: kicon
                        x: 20
                        y: 20
                        size: 56
                        glyph: kcard.modelData.glyph
                        tone: kcard.installedHere ? "accent" : "neutral"
                    }
                    Column {
                        id: kcol
                        anchors.left: kicon.right
                        anchors.leftMargin: 16
                        anchors.right: kbutton.left
                        anchors.rightMargin: 16
                        y: 20
                        spacing: 6
                        Row {
                            spacing: 10
                            Text {
                                text: kcard.modelData.name
                                color: theme.c.text
                                font.family: "Inter"
                                font.pixelSize: 17
                                font.weight: Font.Bold
                            }
                            ChoutesBadge {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: kcard.installedHere
                                text: kcard.running ? qsTr("In use") : qsTr("Installed, restart to use")
                                tone: "success"
                            }
                        }
                        Text {
                            width: parent.width
                            text: kcard.modelData.text
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                        Text {
                            text: kcard.version !== "" ? qsTr("Version %1").arg(kcard.version) : qsTr("Version: shown after the next update check")
                            color: theme.c.textFaint
                            font.family: "Inter"
                            font.pixelSize: 12
                        }
                        Text {
                            visible: !kcard.supported
                            width: parent.width
                            text: qsTr("This processor cannot run it (it needs x86-64-v3).")
                            color: theme.c.warningText
                            font.family: "Inter"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                        }
                    }
                    ChoutesButton {
                        id: kbutton
                        anchors.right: parent.right
                        anchors.rightMargin: 20
                        y: 24
                        visible: !kcard.installedHere
                        primary: true
                        glyph: "download"
                        label: qsTr("Switch to this kernel")
                        active: kcard.supported && root.loaded && !root.info.secureBoot && backend.task === ""
                        onActivated: root.asking = kcard.modelData.id
                    }
                }
            }

            // Asked once before switching.
            Rectangle {
                width: parent.width
                visible: root.asking !== ""
                height: visible ? askCol.implicitHeight + 32 : 0
                radius: 16
                color: theme.c.accentSoft
                border.width: 1
                border.color: theme.c.accentSoftBorder
                Column {
                    id: askCol
                    x: 18
                    y: 16
                    width: parent.width - 36
                    spacing: 12
                    Text {
                        width: parent.width
                        text: qsTr("The new kernel is installed and checked first; only then is the kernel of now removed and the boot menu made again. Restart afterwards. This asks for your password.")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                    Row {
                        spacing: 10
                        ChoutesButton {
                            primary: true
                            label: qsTr("Switch now")
                            onActivated: {
                                backend.switchKernel(root.asking);
                                root.asking = "";
                            }
                        }
                        ChoutesButton {
                            label: qsTr("Cancel")
                            onActivated: root.asking = ""
                        }
                    }
                }
            }

            // Progress and result.
            Rectangle {
                width: parent.width
                visible: root.working || backend.taskResult !== ""
                height: visible ? taskCol.implicitHeight + 32 : 0
                radius: 16
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Column {
                    id: taskCol
                    x: 18
                    y: 16
                    width: parent.width - 36
                    spacing: 10
                    Text {
                        width: parent.width
                        text: root.working ? backend.taskStatus
                              : backend.taskResult.replace(/^(ok|error): /, "")
                        color: backend.taskResult.indexOf("error") === 0 && !root.working ? theme.c.dangerText : theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                    ChoutesProgress {
                        visible: root.working
                        width: parent.width
                    }
                    Row {
                        spacing: 10
                        visible: !root.working
                        ChoutesButton {
                            visible: backend.restartNeeded
                            primary: true
                            glyph: "power"
                            label: qsTr("Restart now")
                            onActivated: backend.restartComputer()
                        }
                        ChoutesButton {
                            visible: backend.hasLog
                            compact: true
                            label: qsTr("Copy the log")
                            onActivated: backend.copyLog()
                        }
                    }
                }
            }

            // Every kernel on this computer.
            Rectangle {
                width: parent.width
                height: listCol.implicitHeight + 36
                radius: 18
                color: theme.c.surface
                border.width: 1
                border.color: theme.c.border
                Column {
                    id: listCol
                    x: 20
                    y: 18
                    width: parent.width - 40
                    spacing: 8
                    Text {
                        text: qsTr("Installed kernels")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 15
                        font.weight: Font.Bold
                    }
                    Repeater {
                        model: root.info.installed || []
                        Text {
                            required property var modelData
                            text: modelData.name + "  " + modelData.version
                            color: theme.c.textMuted
                            font.family: "Inter"
                            font.pixelSize: 13
                        }
                    }
                    Text {
                        visible: (root.info.installed || []).length > 1
                        width: parent.width
                        text: qsTr("Other kernels (for example XanMod) are removed by the next update or when you switch here, after the Choutes Project kernel is in place.")
                        color: theme.c.textFaint
                        font.family: "Inter"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
    }
}
