/*
    ChoutesOS sign-in screen (SDDM greeter theme, Qt 6; pack 321, in the ChoutesOS 27 design).
    First the lock picture: a large clock at the top, the date under it and "Press a key or click to sign in"
    at the bottom. A key or a click shows the sign-in: the round picture of the user (or the initials) with a
    soft purple light, the name, the password field with an arrow, Caps Lock and wrong-password lines.
    Bottom left: the other users of this PC. Bottom right: the desktop session, accessibility (larger text)
    and power (Sleep, Shut down, Restart). The time format and the user pictures come from each user's
    Plasma settings (choutes-greeter-sync writes them into theme.conf.user). Local accounts only (§39).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#08080C"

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
    property bool otherUser: users.count === 0
    readonly property var currentUser: !otherUser && users.count > 0 && userIndex < users.count ? users.itemAt(userIndex) : null
    readonly property string userName: otherUser ? typedName.text.trim() : (currentUser ? currentUser.userName : "")
    readonly property string sessionName: sessions.count > 0 && sessionIndex < sessions.count && sessions.itemAt(sessionIndex)
                                          ? sessions.itemAt(sessionIndex).sessionName : ""
    property bool failed: false
    property bool busy: false
    property bool largeText: false
    property bool signIn: false
    property string popup: ""

    function userSetting(key, fallback) {
        var own = root.otherUser || root.userName === "" ? "" : root.setting(key + "_" + root.userName, "");
        return own !== "" ? own : root.setting(key, fallback);
    }
    readonly property var timeLocale: {
        var name = userSetting("locale", "");
        return /^[A-Za-z]{2,3}(_[A-Za-z]{2})?([.@][A-Za-z0-9_.@-]+)?$/.test(name) ? Qt.locale(name.split(".")[0].split("@")[0]) : Qt.locale();
    }
    readonly property bool twelveHours: {
        var own = userSetting("clock", "");
        if (own === "12") return true;
        if (own === "24") return false;
        var f = root.timeLocale.timeFormat(Locale.ShortFormat);
        return f.indexOf("AP") >= 0 || f.indexOf("ap") >= 0 || f.indexOf("A") >= 0 || f.indexOf("a") >= 0;
    }
    function clockText(now) {
        var m = now.getMinutes();
        var mm = (m < 10 ? "0" : "") + m;
        if (!root.twelveHours) {
            var h24 = now.getHours();
            return (h24 < 10 ? "0" : "") + h24 + ":" + mm;
        }
        var h = now.getHours() % 12;
        var part = now.getHours() < 12 ? root.timeLocale.amText : root.timeLocale.pmText;
        return (h === 0 ? 12 : h) + ":" + mm + " " + (part !== "" ? part : (now.getHours() < 12 ? "AM" : "PM"));
    }
    function initials(name) {
        var parts = String(name || "").trim().split(/\s+/);
        if (parts.length === 0 || parts[0] === "")
            return "?";
        return (parts[0][0] + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
    }

    readonly property color accent: "#8B5CF6"
    readonly property real fit: Math.max(0.62, Math.min(width / 1920, height / 1080))
    readonly property real u: fit * (largeText ? 1.22 : 1)
    function px(n) { return Math.round(n * root.u); }

    function showSignIn() {
        if (root.signIn)
            return;
        root.signIn = true;
        if (root.otherUser) typedName.forceActiveFocus(); else password.forceActiveFocus();
    }
    function login() {
        if (root.busy)
            return;
        if (root.userName === "") {
            typedName.forceActiveFocus();
            return;
        }
        root.busy = true;
        root.failed = false;
        sddm.login(root.userName, password.text, root.sessionIndex);
    }
    function chooseUser(index) {
        root.otherUser = index < 0;
        if (index >= 0)
            root.userIndex = index;
        root.failed = false;
        password.text = "";
        root.popup = "";
        root.showSignIn();
        if (root.otherUser) typedName.forceActiveFocus(); else password.forceActiveFocus();
    }

    Repeater {
        id: users
        model: userModel
        Item {
            required property string name
            required property string realName
            required property string icon
            readonly property string userName: name
            readonly property string displayName: realName !== "" ? realName : name
            readonly property string picture: root.setting("face_" + name, "") === "custom" ? icon : ""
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
        }
        function onLoginSucceeded() {
            welcome.visible = true;
        }
    }

    // The picture of the sign-in screen: darker while signing in.
    Image {
        id: background
        anchors.fill: parent
        source: root.setting("background", "background.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: root.signIn ? 0.55 : 0.18
        Behavior on opacity { NumberAnimation { duration: 250 } }
    }

    property date now: new Date()
    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.now = new Date()
    }

    // The lock picture: clock and date.
    Column {
        id: clockColumn
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.px(110)
        opacity: root.signIn ? 0 : 1
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.clockText(root.now)
            color: "#FFFFFF"
            font.family: "Poppins"
            font.pixelSize: root.px(120)
            font.weight: Font.DemiBold
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.now.toLocaleDateString(root.timeLocale, "dddd, d MMMM")
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: root.px(22)
        }
    }
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.px(56)
        visible: !root.signIn
        text: qsTr("Press a key or click to sign in")
        color: "#D8D5E2"
        font.family: "Inter"
        font.pixelSize: root.px(15)
    }
    MouseArea {
        anchors.fill: parent
        enabled: !root.signIn
        onClicked: root.showSignIn()
    }
    Item {
        focus: !root.signIn
        Keys.onPressed: (event) => { root.showSignIn(); event.accepted = true; }
    }

    // The sign-in: picture, name and password.
    Column {
        id: card
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -root.px(40)
        spacing: root.px(16)
        opacity: root.signIn ? 1 : 0
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 220 } }

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.px(190)
            height: root.px(190)
            Rectangle {             // the soft purple light
                anchors.centerIn: parent
                width: parent.width
                height: parent.height
                radius: width / 2
                color: "transparent"
                border.width: root.px(10)
                border.color: "#408B5CF6"
            }
            Rectangle {
                anchors.centerIn: parent
                width: root.px(160)
                height: root.px(160)
                radius: width / 2
                color: "#2B2150"
                border.width: root.px(3)
                border.color: "#8B5CF6"
                clip: true
                Text {
                    anchors.centerIn: parent
                    visible: !face.visible
                    text: root.otherUser ? "?" : root.initials(root.currentUser ? root.currentUser.displayName : "")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: root.px(56)
                    font.weight: Font.DemiBold
                }
                Image {
                    id: face
                    anchors.fill: parent
                    visible: status === Image.Ready && !root.otherUser
                    source: root.currentUser ? root.currentUser.picture : ""
                    fillMode: Image.PreserveAspectCrop
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !root.otherUser
            text: root.currentUser ? root.currentUser.displayName : ""
            color: "#FFFFFF"
            font.family: "Poppins"
            font.pixelSize: root.px(30)
            font.weight: Font.DemiBold
        }
        Rectangle {           // user name, for "Other user"
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.otherUser
            width: root.px(320)
            height: root.px(40)
            radius: root.px(10)
            color: "#CC0B0B10"
            border.width: 1
            border.color: typedName.activeFocus ? root.accent : "#3A3A48"
            TextInput {
                id: typedName
                anchors.fill: parent
                anchors.leftMargin: root.px(12)
                anchors.rightMargin: root.px(12)
                verticalAlignment: TextInput.AlignVCenter
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: root.px(15)
                KeyNavigation.tab: password
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: root.px(12)
                anchors.verticalCenter: parent.verticalCenter
                visible: typedName.text === ""
                text: qsTr("User name")
                color: "#9A96A8"
                font.family: "Inter"
                font.pixelSize: root.px(15)
            }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.px(320)
            height: root.px(40)
            radius: root.px(10)
            color: "#CC0B0B10"
            border.width: 1
            border.color: password.activeFocus ? root.accent : "#3A3A48"
            TextInput {
                id: password
                anchors.left: parent.left
                anchors.right: reveal.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.leftMargin: root.px(12)
                verticalAlignment: TextInput.AlignVCenter
                echoMode: reveal.shown ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: root.px(15)
                enabled: !root.busy
                onAccepted: root.login()
                Keys.onEscapePressed: { root.signIn = false; root.popup = ""; }
            }
            Text {
                anchors.left: parent.left
                anchors.leftMargin: root.px(12)
                anchors.verticalCenter: parent.verticalCenter
                visible: password.text === ""
                text: qsTr("Password")
                color: "#9A96A8"
                font.family: "Inter"
                font.pixelSize: root.px(15)
            }
            Item {
                id: reveal
                property bool shown: false
                anchors.right: go.left
                anchors.verticalCenter: parent.verticalCenter
                width: root.px(32)
                height: width
                visible: password.text !== ""
                // B29: show/hide of the password on the login screen.
                Glyph { anchors.centerIn: parent; size: root.px(18); name: reveal.shown ? "eyeOff" : "eye"; color: revealMouse.containsMouse ? "#FFFFFF" : "#9A96A8" }
                MouseArea { id: revealMouse; anchors.fill: parent; hoverEnabled: true; onClicked: { reveal.shown = !reveal.shown; password.forceActiveFocus(); } }
            }
            Rectangle {
                id: go
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.margins: root.px(4)
                width: height
                radius: root.px(3)
                color: goMouse.containsMouse ? "#7C3AED" : "transparent"
                Glyph {
                    anchors.centerIn: parent
                    size: root.px(18)
                    name: "arrowRight"
                    color: "#FFFFFF"
                    opacity: root.busy ? 0.4 : 1
                }
                MouseArea {
                    id: goMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.login()
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.failed
            text: qsTr("The password is incorrect. Try again.")
            color: "#FF8A99"
            font.family: "Inter"
            font.pixelSize: root.px(14)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: typeof keyboard !== "undefined" && keyboard && keyboard.capsLock
            text: qsTr("Caps Lock is on")
            color: "#F6CC77"
            font.family: "Inter"
            font.pixelSize: root.px(13)
        }
    }

    // Bottom left: the users of this PC.
    Column {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: root.px(28)
        spacing: root.px(4)
        visible: root.signIn
        Repeater {
            model: users.count
            delegate: Rectangle {
                width: root.px(230)
                height: root.px(48)
                radius: root.px(10)
                color: index === root.userIndex && !root.otherUser ? "#33FFFFFF" : (userMouse.containsMouse ? "#22FFFFFF" : "transparent")
                Row {
                    x: root.px(8)
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: root.px(10)
                    Rectangle {
                        width: root.px(32)
                        height: width
                        radius: width / 2
                        color: "#2B2150"
                        Text {
                            anchors.centerIn: parent
                            text: users.itemAt(index) ? root.initials(users.itemAt(index).displayName) : ""
                            color: "#FFFFFF"
                            font.family: "Inter"
                            font.pixelSize: root.px(12)
                        }
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: users.itemAt(index) ? users.itemAt(index).displayName : ""
                        color: "#FFFFFF"
                        font.family: "Inter"
                        font.pixelSize: root.px(14)
                    }
                }
                MouseArea {
                    id: userMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.chooseUser(index)
                }
            }
        }
        Rectangle {
            width: root.px(230)
            height: root.px(40)
            radius: root.px(10)
            color: root.otherUser ? "#33FFFFFF" : (otherMouse.containsMouse ? "#22FFFFFF" : "transparent")
            Text {
                x: root.px(14)
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Other user")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: root.px(14)
            }
            MouseArea {
                id: otherMouse
                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.chooseUser(-1)
            }
        }
    }

    // Bottom right: session, accessibility, power.
    component CornerButton: Rectangle {
        id: cb
        property string iconName
        property string kind
        width: root.px(44)
        height: root.px(44)
        radius: root.px(10)
        color: root.popup === kind ? "#40FFFFFF" : (cbMouse.containsMouse ? "#26FFFFFF" : "transparent")
        Glyph {          // the line icons of this theme (Glyph.qml)
            anchors.centerIn: parent
            size: root.px(22)
            name: cb.iconName
            color: "#FFFFFF"
        }
        MouseArea {
            id: cbMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: root.popup = root.popup === cb.kind ? "" : cb.kind
        }
    }
    Row {
        id: corner
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.px(24)
        spacing: root.px(6)
        CornerButton { iconName: "monitor"; kind: "session"; visible: sessions.count > 1 }
        CornerButton { iconName: "accessibility"; kind: "access" }
        CornerButton { iconName: "power"; kind: "power" }
    }

    component PopupRow: Rectangle {
        id: button
        property string label
        property string action: ""
        property bool chosen: false
        signal picked()
        // Restart and Shut down ask first; Sleep and the other rows act at once.
        function activate() {
            if (button.action === "reboot" || button.action === "powerOff")
                confirm.ask(button.action);
            else
                button.picked();
        }
        width: parent ? parent.width : 0
        height: root.px(38)
        radius: root.px(10)
        color: prMouse.containsMouse ? "#1C1C26" : "transparent"
        Text {
            x: root.px(12)
            anchors.verticalCenter: parent.verticalCenter
            text: (button.chosen ? "✓  " : "") + button.label
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: root.px(14)
        }
        MouseArea {
            id: prMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: button.activate()
        }
    }
    Rectangle {
        visible: root.popup !== ""
        anchors.right: corner.right
        anchors.bottom: corner.top
        anchors.bottomMargin: root.px(8)
        width: root.px(250)
        height: popupColumn.implicitHeight + root.px(12)
        radius: root.px(12)
        color: "#F2121219"
        border.width: 1
        border.color: "#2A2A35"
        Column {
            id: popupColumn
            x: root.px(6)
            y: root.px(6)
            width: parent.width - root.px(12)
            Repeater {
                model: root.popup === "session" ? sessions.count : 0
                delegate: PopupRow {
                    label: sessions.itemAt(index) ? sessions.itemAt(index).sessionName : ""
                    chosen: index === root.sessionIndex
                    onPicked: { root.sessionIndex = index; root.popup = ""; }
                }
            }
            PopupRow {
                visible: root.popup === "access"
                label: qsTr("Larger text")
                chosen: root.largeText
                onPicked: root.largeText = !root.largeText
            }
            PopupRow {
                visible: root.popup === "power" && sddm.canSuspend
                label: qsTr("Sleep")
                onPicked: sddm.suspend()
            }
            PopupRow {
                visible: root.popup === "power" && sddm.canPowerOff
                label: qsTr("Shut down")
                action: "powerOff"
            }
            PopupRow {
                visible: root.popup === "power" && sddm.canReboot
                label: qsTr("Restart")
                action: "reboot"
            }
        }
    }

    // Restart or Shut down: asked once more (a wrong click must not end the work of others).
    Rectangle {
        id: confirm
        property string action: ""
        function ask(what) {
            confirm.action = what;
            root.popup = "";
        }
        visible: action !== ""
        anchors.fill: parent
        color: "#B3000000"
        MouseArea { anchors.fill: parent; onClicked: confirm.action = "" }
        Rectangle {
            anchors.centerIn: parent
            width: root.px(380)
            height: confirmColumn.implicitHeight + root.px(48)
            radius: root.px(8)
            color: "#121219"
            border.width: 1
            border.color: "#2A2A35"
            MouseArea { anchors.fill: parent }
            Column {
                id: confirmColumn
                x: root.px(24)
                y: root.px(24)
                width: parent.width - root.px(48)
                spacing: root.px(18)
                Text {
                    width: parent.width
                    text: confirm.action === "reboot" ? qsTr("Restart this PC?") : qsTr("Shut down this PC?")
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: root.px(18)
                    font.weight: Font.DemiBold
                    wrapMode: Text.WordWrap
                }
                Row {
                    anchors.right: parent.right
                    spacing: root.px(8)
                    Repeater {
                        model: [{ "label": qsTr("Cancel"), "go": false },
                                { "label": confirm.action === "reboot" ? qsTr("Restart") : qsTr("Shut down"), "go": true }]
                        delegate: Rectangle {
                            required property var modelData
                            width: Math.max(root.px(110), confirmText.implicitWidth + root.px(28))
                            height: root.px(36)
                            radius: root.px(10)
                            color: modelData.go ? (confirmMouse.containsMouse ? "#7C3AED" : "#8B5CF6")
                                                : (confirmMouse.containsMouse ? "#3A3846" : "#1C1C26")
                            Text {
                                id: confirmText
                                anchors.centerIn: parent
                                text: modelData.label
                                color: "#FFFFFF"
                                font.family: "Inter"
                                font.pixelSize: root.px(14)
                            }
                            MouseArea {
                                id: confirmMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    var what = confirm.action;
                                    confirm.action = "";
                                    if (!modelData.go)
                                        return;
                                    if (what === "reboot")
                                        sddm.reboot();
                                    else if (what === "powerOff")
                                        sddm.powerOff();
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // After a correct password: "Welcome" with a small spinner, as the desktop starts.
    Rectangle {
        id: welcome
        visible: false
        anchors.fill: parent
        color: "#08080C"
        Column {
            anchors.centerIn: parent
            spacing: root.px(12)
            Canvas {
                anchors.horizontalCenter: parent.horizontalCenter
                width: root.px(26)
                height: width
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.lineWidth = 2.4;
                    c.strokeStyle = "#8B5CF6";
                    c.lineCap = "round";
                    c.beginPath(); c.arc(width / 2, height / 2, width / 2 - 2, 0, Math.PI * 1.4); c.stroke();
                }
                RotationAnimation on rotation { running: welcome.visible; loops: Animation.Infinite; from: 0; to: 360; duration: 1000 }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Welcome")
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: root.px(20)
            }
        }
    }
}
