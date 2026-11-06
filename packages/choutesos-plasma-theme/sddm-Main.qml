/*
    ChoutesOS login screen (SDDM greeter theme, Qt 6).
    Clock and date, a login card with the user picture, password field, Caps Lock warning,
    user and session choice, and Sleep, Restart, and Shut Down. Colours of ChoutesOS Dark.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#0B0912"

    // Colours of ChoutesOS Dark.
    readonly property color accent: "#7C46F3"
    readonly property color accentHover: "#8A5AF6"
    readonly property color accentText: "#C4ABFF"
    readonly property color text: "#F4F2FA"
    readonly property color textMuted: "#C9C4DA"
    readonly property color textFaint: "#8F89A6"
    readonly property color card: "#EB161320"
    readonly property color field: "#B30F0D16"
    readonly property color border: "#3A3452"
    readonly property color danger: "#FF8A99"
    readonly property color warning: "#F6CC77"

    function setting(key, fallback) {
        var value = "";
        if (typeof config !== "undefined" && config) {
            if (typeof config.stringValue === "function")
                value = config.stringValue(key);
            else if (config[key] !== undefined)
                value = config[key];
        }
        return value ? String(value) : fallback;
    }

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property var currentUser: users.count > 0 && userIndex < users.count ? users.itemAt(userIndex) : null
    readonly property string userName: currentUser ? currentUser.userName : ""
    readonly property string sessionName: sessions.count > 0 && sessionIndex < sessions.count && sessions.itemAt(sessionIndex)
                                          ? sessions.itemAt(sessionIndex).sessionName : ""
    property bool failed: false
    property bool busy: false

    function login() {
        if (root.busy || root.userName === "")
            return;
        root.busy = true;
        root.failed = false;
        sddm.login(root.userName, password.text, root.sessionIndex);
    }

    // Users and sessions, read from the models of SDDM.
    Repeater {
        id: users
        model: userModel
        Item {
            required property string name
            required property string realName
            required property string icon
            readonly property string userName: name
            readonly property string displayName: realName !== "" ? realName : name
            readonly property string picture: icon
        }
    }
    Repeater {
        id: sessions
        model: sessionModel
        Item {
            required property string name
            readonly property string sessionName: name
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            root.failed = true;
            password.text = "";
            password.forceActiveFocus();
            shake.restart();
        }
        function onLoginSucceeded() {
            fadeOut.start();
        }
    }

    // Background: the ChoutesOS contour lines without the logo (background.jpg), or the
    // picture chosen in System Settings; darkened towards the bottom.
    Image {
        anchors.fill: parent
        source: root.setting("background", "background.jpg")
        sourceSize.width: root.width
        sourceSize.height: root.height
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        smooth: true
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#330B0912" }
            GradientStop { position: 0.6; color: "#590B0912" }
            GradientStop { position: 1.0; color: "#B30B0912" }
        }
    }
    // Top bar: ChoutesOS logo, host name, keyboard layout.
    Image {
        id: logo
        x: 48
        y: 40
        height: 34
        width: 170
        source: root.setting("logo", "/usr/share/choutesos/logo/choutesos-horizontal-white.svg")
        sourceSize.height: 68
        fillMode: Image.PreserveAspectFit
        horizontalAlignment: Image.AlignLeft
        smooth: true
    }
    Row {
        anchors.right: parent.right
        anchors.rightMargin: 48
        anchors.verticalCenter: logo.verticalCenter
        spacing: 18
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            visible: layoutName.text !== ""
            Glyph { anchors.verticalCenter: parent.verticalCenter; name: "keyboard"; size: 18; color: root.textMuted }
            Text {
                id: layoutName
                anchors.verticalCenter: parent.verticalCenter
                text: {
                    if (typeof keyboard === "undefined" || !keyboard || !keyboard.layouts || keyboard.layouts.length < 2)
                        return "";
                    var layout = keyboard.layouts[keyboard.currentLayout];
                    return layout && layout.shortName ? String(layout.shortName).toUpperCase() : "";
                }
                color: root.textMuted
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: typeof sddm !== "undefined" && sddm.hostName ? sddm.hostName : ""
            color: root.textFaint
            font.family: "Inter"
            font.pixelSize: 13
        }
    }

    // Clock and date.
    Column {
        id: clock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: loginCard.top
        anchors.bottomMargin: 44
        spacing: 4
        property date now: new Date()
        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clock.now = new Date()
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.now, "HH:mm")
            color: root.text
            font.family: "Inter"
            font.pixelSize: 96
            font.weight: Font.Light
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM yyyy")
            color: root.textMuted
            font.family: "Inter"
            font.pixelSize: 18
        }
    }

    // Login card.
    Rectangle {
        id: loginCard
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: 70
        width: 420
        height: cardColumn.implicitHeight + 64
        radius: 26
        color: root.card
        border.width: 1
        border.color: root.border
        transform: Translate { id: shakeShift }

        SequentialAnimation {
            id: shake
            NumberAnimation { target: shakeShift; property: "x"; to: -12; duration: 50 }
            NumberAnimation { target: shakeShift; property: "x"; to: 12; duration: 70 }
            NumberAnimation { target: shakeShift; property: "x"; to: -8; duration: 60 }
            NumberAnimation { target: shakeShift; property: "x"; to: 6; duration: 60 }
            NumberAnimation { target: shakeShift; property: "x"; to: 0; duration: 50 }
        }

        Column {
            id: cardColumn
            anchors.horizontalCenter: parent.horizontalCenter
            y: 32
            width: parent.width - 64
            spacing: 18

            // User picture: the picture of the account, or its first letter.
            Item {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 96
                height: 96
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#8A5AF6" }
                        GradientStop { position: 1.0; color: "#5B24D6" }
                    }
                }
                Text {
                    anchors.centerIn: parent
                    visible: !avatar.loaded
                    text: root.currentUser ? root.currentUser.displayName.charAt(0).toUpperCase() : ""
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 40
                    font.weight: Font.DemiBold
                }
                // The picture of the account, drawn in a circle. The stock face of SDDM is not
                // used; the first letter of the name is shown instead.
                Canvas {
                    id: avatar
                    anchors.fill: parent
                    anchors.margins: 3
                    readonly property string picture: {
                        var p = root.currentUser ? root.currentUser.picture : "";
                        if (p === "" || p.indexOf("/usr/share/sddm/faces/") === 0) return "";
                        return p.indexOf("file://") === 0 ? p : "file://" + p;
                    }
                    property bool loaded: false
                    onPictureChanged: {
                        loaded = false;
                        if (picture !== "") {
                            if (isImageLoaded(picture)) { loaded = true; requestPaint(); }
                            else loadImage(picture);
                        } else {
                            requestPaint();
                        }
                    }
                    onImageLoaded: {
                        loaded = picture !== "" && isImageLoaded(picture) && !isImageError(picture);
                        requestPaint();
                    }
                    onPaint: {
                        var c = getContext("2d");
                        c.reset();
                        if (!loaded) return;
                        c.save();
                        c.beginPath();
                        c.arc(width / 2, height / 2, width / 2, 0, Math.PI * 2);
                        c.closePath();
                        c.clip();
                        c.drawImage(picture, 0, 0, width, height);
                        c.restore();
                    }
                    Component.onCompleted: {
                        if (picture === "") return;
                        if (isImageLoaded(picture)) { loaded = true; requestPaint(); }
                        else loadImage(picture);
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: width / 2
                    color: "transparent"
                    border.width: 2
                    border.color: "#4DFFFFFF"
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.currentUser ? root.currentUser.displayName : qsTr("Welcome")
                color: root.text
                font.family: "Inter"
                font.pixelSize: 22
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            // Password field with the login button.
            Rectangle {
                width: parent.width
                height: 52
                radius: 14
                color: root.field
                border.width: password.activeFocus ? 2 : 1
                border.color: root.failed ? root.danger : password.activeFocus ? root.accent : root.border
                Behavior on border.color { ColorAnimation { duration: 150 } }

                TextInput {
                    id: password
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.right: reveal.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    echoMode: reveal.shown ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "●"
                    color: root.text
                    selectionColor: root.accent
                    font.family: "Inter"
                    font.pixelSize: 16
                    focus: true
                    clip: true
                    enabled: !root.busy
                    onTextChanged: if (text !== "") root.failed = false
                    Keys.onReturnPressed: root.login()
                    Keys.onEnterPressed: root.login()
                    Keys.onEscapePressed: text = ""
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: password.text === ""
                        text: qsTr("Password")
                        color: root.textFaint
                        font: password.font
                    }
                }
                // Show or hide the password.
                Item {
                    id: reveal
                    property bool shown: false
                    anchors.right: go.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    visible: password.text !== ""
                    Glyph {
                        anchors.centerIn: parent
                        name: reveal.shown ? "eyeOff" : "eye"
                        size: 18
                        color: revealArea.containsMouse ? root.text : root.textFaint
                    }
                    MouseArea {
                        id: revealArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { reveal.shown = !reveal.shown; password.forceActiveFocus(); }
                    }
                }
                Rectangle {
                    id: go
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 40
                    height: 40
                    radius: 11
                    color: goArea.pressed ? "#6A33E0" : goArea.containsMouse ? root.accentHover : root.accent
                    opacity: root.busy ? 0.6 : 1
                    Behavior on color { ColorAnimation { duration: 120 } }
                    Glyph {
                        anchors.centerIn: parent
                        name: "arrowRight"
                        size: 18
                        lineWidth: 2.4
                        color: "#FFFFFF"
                    }
                    MouseArea {
                        id: goArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.login()
                    }
                }
            }

            // Wrong password or Caps Lock.
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                visible: root.failed || capsOn
                readonly property bool capsOn: typeof keyboard !== "undefined" && keyboard && keyboard.capsLock
                Glyph {
                    anchors.verticalCenter: parent.verticalCenter
                    name: "alert"
                    size: 15
                    color: root.failed ? root.danger : root.warning
                }
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.failed ? qsTr("Wrong password. Try again.") : qsTr("Caps Lock is on")
                    color: root.failed ? root.danger : root.warning
                    font.family: "Inter"
                    font.pixelSize: 13
                    font.weight: Font.Medium
                }
            }

            // Other accounts.
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                visible: users.count > 1
                Repeater {
                    model: users.count
                    Rectangle {
                        required property int index
                        readonly property var account: users.itemAt(index)
                        width: 36
                        height: 36
                        radius: 18
                        color: index === root.userIndex ? root.accent : "#33FFFFFF"
                        border.width: chipArea.containsMouse ? 2 : 0
                        border.color: root.accentText
                        Text {
                            anchors.centerIn: parent
                            text: parent.account ? parent.account.displayName.charAt(0).toUpperCase() : ""
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                        }
                        MouseArea {
                            id: chipArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.userIndex = parent.index;
                                root.failed = false;
                                password.text = "";
                                password.forceActiveFocus();
                            }
                        }
                    }
                }
            }

            // Session: opens a list of the installed desktops.
            Rectangle {
                id: sessionButton
                anchors.horizontalCenter: parent.horizontalCenter
                width: sessionRow.implicitWidth + 28
                height: 34
                radius: 17
                color: sessionArea.containsMouse || sessionList.visible ? "#26FFFFFF" : "transparent"
                visible: sessions.count > 0
                Row {
                    id: sessionRow
                    anchors.centerIn: parent
                    spacing: 8
                    Glyph { anchors.verticalCenter: parent.verticalCenter; name: "monitor"; size: 15; color: root.textMuted }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.sessionName
                        color: root.textMuted
                        font.family: "Inter"
                        font.pixelSize: 13
                    }
                    Glyph {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "chevronDown"
                        size: 14
                        color: root.textMuted
                        visible: sessions.count > 1
                    }
                }
                MouseArea {
                    id: sessionArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: sessions.count > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: if (sessions.count > 1) sessionList.visible = !sessionList.visible
                }
            }
        }
    }

    // List of sessions, above everything else.
    Rectangle {
        id: sessionList
        visible: false
        anchors.horizontalCenter: loginCard.horizontalCenter
        y: loginCard.y + loginCard.height + 8
        width: 300
        height: sessionColumn.implicitHeight + 12
        radius: 14
        color: "#F2161320"
        border.width: 1
        border.color: root.border
        z: 10
        Column {
            id: sessionColumn
            x: 6
            y: 6
            width: parent.width - 12
            Repeater {
                model: sessions.count
                Rectangle {
                    required property int index
                    width: sessionColumn.width
                    height: 38
                    radius: 10
                    color: index === root.sessionIndex ? "#337C46F3" : itemArea.containsMouse ? "#1AFFFFFF" : "transparent"
                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 24
                        text: sessions.itemAt(parent.index) ? sessions.itemAt(parent.index).sessionName : ""
                        color: root.text
                        font.family: "Inter"
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                    MouseArea {
                        id: itemArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.sessionIndex = parent.index;
                            sessionList.visible = false;
                            password.forceActiveFocus();
                        }
                    }
                }
            }
        }
    }

    // Sleep, Restart, Shut Down.
    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 44
        spacing: 14
        Repeater {
            model: [
                { glyph: "moon", label: qsTr("Sleep"), action: "suspend" },
                { glyph: "restart", label: qsTr("Restart"), action: "reboot" },
                { glyph: "power", label: qsTr("Shut Down"), action: "powerOff" }
            ]
            Rectangle {
                id: powerButton
                required property var modelData
                readonly property bool allowed: modelData.action === "suspend" ? sddm.canSuspend
                                              : modelData.action === "reboot" ? sddm.canReboot : sddm.canPowerOff
                visible: allowed
                width: 104
                height: 74
                radius: 16
                color: powerArea.pressed ? "#33FFFFFF" : powerArea.containsMouse ? "#26FFFFFF" : "#14FFFFFF"
                border.width: 1
                border.color: powerArea.containsMouse ? "#4DFFFFFF" : "#1FFFFFFF"
                Behavior on color { ColorAnimation { duration: 120 } }
                Column {
                    anchors.centerIn: parent
                    spacing: 8
                    Glyph {
                        anchors.horizontalCenter: parent.horizontalCenter
                        name: powerButton.modelData.glyph
                        size: 22
                        color: root.text
                    }
                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: powerButton.modelData.label
                        color: root.textMuted
                        font.family: "Inter"
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }
                }
                MouseArea {
                    id: powerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (powerButton.modelData.action === "suspend") sddm.suspend();
                        else if (powerButton.modelData.action === "reboot") sddm.reboot();
                        else sddm.powerOff();
                    }
                }
            }
        }
    }

    // Fades to black when the session starts.
    Rectangle {
        id: curtain
        anchors.fill: parent
        color: "#000000"
        opacity: 0
        NumberAnimation { id: fadeOut; target: curtain; property: "opacity"; to: 1; duration: 400 }
    }

    // A click outside the session list closes it.
    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: { sessionList.visible = false; password.forceActiveFocus(); }
    }

    Component.onCompleted: password.forceActiveFocus()
}
