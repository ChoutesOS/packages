/*
    Android Apps: Android applications on ChoutesOS with Waydroid (directive v12 §12.2). The page checks
    what this computer needs first (the binder of the kernel, a Wayland session, graphics Android can
    use) and says what is missing instead of installing something that cannot work. Setting up installs
    Waydroid from the Arch Linux repository and downloads the Android system (LineageOS, about 1 GB, only
    after the user asks for it). Android apps are installed from APK files; they appear in the menu.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import QtQuick.Controls as Controls
import QtQuick.Dialogs

Window {
    id: root
    width: 1000
    height: 740
    minimumWidth: 800
    minimumHeight: 580
    visible: true
    color: theme.c.bg
    title: qsTr("Android Apps")

    ChoutesBackdrop { }

    readonly property var info: JSON.parse(backend.androidInfo || "{}")
    readonly property bool loaded: info.binder !== undefined
    readonly property bool working: backend.task === "android"
    readonly property bool canRun: loaded && info.binder && info.wayland && !info.nvidiaOnly
    readonly property bool ready: loaded && info.installed && info.initialized

    Component.onCompleted: backend.refreshAndroid()

    function chooseApk() {
        if (backend.nativeFilePicker)
            backend.chooseApk();
        else
            picker.open();
    }
    FileDialog {
        id: picker
        title: qsTr("Choose an Android app (APK)")
        nameFilters: [qsTr("Android apps (*.apk)")]
        onAccepted: backend.installApk(selectedFile.toString())
    }

    component Card: Rectangle {
        width: parent ? parent.width : 0
        radius: 18
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
    }
    component Check: Row {
        id: check
        property bool good
        property string label
        property string detail
        width: parent ? parent.width : 0
        spacing: 12
        ChoutesIconTile {
            glyph: check.good ? "check" : "alert"
            tone: check.good ? "success" : "warning"
            size: 34
        }
        Column {
            width: check.width - 46
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            Text {
                width: parent.width
                text: check.label
                color: theme.c.text
                font.family: "Inter"
                font.pixelSize: 14
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }
            Text {
                width: parent.width
                visible: check.detail !== ""
                text: check.detail
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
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

            Item {
                width: parent.width
                height: 40
                ChoutesSettingsButton {
                    anchors.right: parent.right
                    appTitle: qsTr("Android Apps")
                }
            }

            Rectangle {
                width: parent.width
                height: 150
                radius: 24
                clip: true
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#0F5132" }
                    GradientStop { position: 1.0; color: "#1FA463" }
                }
                Rectangle {
                    x: parent.width - 200
                    y: -80
                    width: 280
                    height: 280
                    radius: 140
                    color: "#FFFFFF"
                    opacity: 0.07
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
                            name: "apps"
                            size: 38
                            color: "#FFFFFF"
                        }
                    }
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 6
                        Text {
                            text: qsTr("Android Apps")
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 26
                            font.weight: Font.Bold
                        }
                        Text {
                            width: content.width - 170
                            text: !root.loaded ? qsTr("Checking this computer…")
                                  : root.ready ? (root.info.running ? qsTr("Android is running.") : qsTr("Android is ready. Start it, then add apps."))
                                  : root.canRun ? qsTr("This computer can run Android apps. Set it up once.")
                                  : qsTr("Android apps cannot run on this computer yet; see below.")
                            color: "#DFF7EA"
                            font.family: "Inter"
                            font.pixelSize: 14
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // What this computer needs.
            Card {
                visible: root.loaded
                height: checks.height + 36
                Column {
                    id: checks
                    x: 18
                    y: 18
                    width: parent.width - 36
                    spacing: 14
                    Text {
                        text: qsTr("What Android needs")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }
                    Check {
                        good: !!root.info.binder
                        label: root.info.binder ? qsTr("The kernel has Android binder") : qsTr("The kernel has no Android binder")
                        detail: root.info.binder ? "" : qsTr("Start ChoutesOS Modern or ChoutesOS LTS (Settings > Kernel); both have it.")
                    }
                    Check {
                        good: !!root.info.wayland
                        label: root.info.wayland ? qsTr("Wayland session") : qsTr("This is an X11 session")
                        detail: root.info.wayland ? "" : qsTr("Android runs only in the Wayland session. Choose Plasma (Wayland) on the login screen.")
                    }
                    Check {
                        good: !root.info.nvidiaOnly
                        label: root.info.nvidiaOnly ? qsTr("Only NVIDIA graphics") : qsTr("Graphics that Android can use")
                        detail: root.info.nvidiaOnly ? qsTr("Waydroid cannot use NVIDIA graphics. Android would draw without the graphics card, which is slow; it is not offered.") : ""
                    }
                    Check {
                        good: !!root.info.installed
                        label: root.info.installed ? qsTr("Waydroid %1 is installed").arg(root.info.version || "") : qsTr("Waydroid is not installed")
                        detail: root.info.installed ? "" : qsTr("Waydroid runs Android in a container. It comes from the Arch Linux repository.")
                    }
                    Check {
                        good: !!root.info.initialized
                        label: root.info.initialized ? qsTr("The Android system is downloaded") : qsTr("The Android system is not downloaded yet")
                        detail: root.info.initialized ? "" : qsTr("LineageOS for Waydroid, about 1 GB, from the Waydroid project. Without Google apps.")
                    }
                }
            }

            Row {
                spacing: 12
                visible: root.loaded
                ChoutesButton {
                    visible: !root.ready
                    active: root.canRun && !root.working
                    primary: true
                    glyph: "download"
                    label: root.info.installed ? qsTr("Download Android") : qsTr("Set Up Android Apps")
                    onActivated: backend.setupAndroid()
                }
                ChoutesButton {
                    visible: root.ready
                    active: !root.working
                    primary: true
                    glyph: "rocket"
                    label: root.info.running ? qsTr("Show Android") : qsTr("Start Android")
                    onActivated: backend.startAndroid()
                }
                ChoutesButton {
                    visible: root.ready
                    active: !root.working
                    glyph: "package"
                    label: qsTr("Install an APK…")
                    onActivated: root.chooseApk()
                }
                ChoutesButton {
                    glyph: "refresh"
                    label: qsTr("Check again")
                    active: !root.working
                    onActivated: backend.refreshAndroid()
                }
            }

            // The running task (password, download, installation).
            Card {
                visible: root.working || backend.taskResult !== "" && backend.taskResult.indexOf("android") >= 0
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

            // The installed Android apps.
            Card {
                visible: root.ready
                height: apps.height + 36
                Column {
                    id: apps
                    x: 18
                    y: 18
                    width: parent.width - 36
                    spacing: 10
                    Text {
                        text: qsTr("Android apps on this computer")
                        color: theme.c.text
                        font.family: "Inter"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }
                    Text {
                        visible: (root.info.apps || []).length === 0
                        width: parent.width
                        text: root.info.running ? qsTr("No apps yet. Install an APK, for example F-Droid, the free app store for Android.")
                                                : qsTr("Start Android to see its apps.")
                        color: theme.c.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                    Repeater {
                        model: root.info.apps || []
                        delegate: Rectangle {
                            id: appRow
                            required property var modelData
                            width: apps.width
                            height: 56
                            radius: 14
                            color: theme.c.surfaceAlt
                            ChoutesIconTile {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                glyph: "apps"
                                size: 36
                            }
                            Column {
                                x: 58
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 58 - 230
                                Text {
                                    width: parent.width
                                    text: appRow.modelData.name
                                    elide: Text.ElideRight
                                    color: theme.c.text
                                    font.family: "Inter"
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                }
                                Text {
                                    width: parent.width
                                    text: appRow.modelData.id
                                    elide: Text.ElideRight
                                    color: theme.c.textFaint
                                    font.family: "Inter"
                                    font.pixelSize: 11
                                }
                            }
                            Row {
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 8
                                ChoutesButton {
                                    compact: true
                                    label: qsTr("Open")
                                    active: !root.working
                                    onActivated: backend.openAndroidApp(appRow.modelData.id)
                                }
                                ChoutesButton {
                                    compact: true
                                    label: qsTr("Remove")
                                    active: !root.working
                                    onActivated: backend.removeAndroidApp(appRow.modelData.id)
                                }
                            }
                        }
                    }
                }
            }

            Text {
                width: parent.width
                text: qsTr("Waydroid runs a full Android system next to ChoutesOS. Apps that need Google services, or that refuse to run in a container (some banking and game apps), may not work.")
                color: theme.c.textFaint
                font.family: "Inter"
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }
    }
}
