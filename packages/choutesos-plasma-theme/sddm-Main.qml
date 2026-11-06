/*
    ChoutesOS login screen (SDDM greeter theme, Qt 6).
    Clock and date in the time format of the chosen user (12 or 24 hours, as set in Plasma),
    a greeting, a frosted glass login card with the user picture, password, Caps Lock and
    wrong-password warnings, user and session choice, keyboard layout, and Sleep, Restart,
    and Shut Down. Short animations show what happens: the screen appears, the login is
    checked, a wrong password, the session starts.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Shapes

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
    readonly property color textMuted: "#CDC8DE"
    readonly property color textFaint: "#948EAB"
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

    readonly property string background: setting("background", "background.jpg")
    readonly property bool ownBackground: background === "background.jpg"

    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    readonly property var currentUser: users.count > 0 && userIndex < users.count ? users.itemAt(userIndex) : null
    readonly property string userName: currentUser ? currentUser.userName : ""
    readonly property string sessionName: sessions.count > 0 && sessionIndex < sessions.count && sessions.itemAt(sessionIndex)
                                          ? sessions.itemAt(sessionIndex).sessionName : ""
    property bool failed: false
    property bool busy: false

    // 12 or 24 hours: the setting of the chosen user in Plasma, copied by ChoutesOS into the
    // configuration of this theme (clock_USER); otherwise the format of the system language.
    readonly property bool twelveHours: {
        var own = root.setting("clock_" + root.userName, root.setting("clockFormat", ""));
        if (own === "12") return true;
        if (own === "24") return false;
        var f = Qt.locale().timeFormat(Locale.ShortFormat);
        return f.indexOf("AP") >= 0 || f.indexOf("ap") >= 0 || f.indexOf("A") >= 0 || f.indexOf("a") >= 0;
    }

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
            leave.start();
        }
    }

    // Background: the ChoutesOS contour lines without the logo, or the picture chosen in
    // System Settings. Two soft purple lights drift slowly behind everything.
    Image {
        id: wallpaper
        anchors.fill: parent
        source: root.background
        sourceSize.width: root.width
        sourceSize.height: root.height
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }
    Image {
        id: lightA
        source: "glow.png"
        width: root.width * 0.55
        height: width
        x: -width * 0.25
        y: -height * 0.3
        opacity: 0.9
        SequentialAnimation on x {
            loops: Animation.Infinite
            NumberAnimation { to: -lightA.width * 0.05; duration: 18000; easing.type: Easing.InOutSine }
            NumberAnimation { to: -lightA.width * 0.25; duration: 18000; easing.type: Easing.InOutSine }
        }
    }
    Image {
        id: lightB
        source: "glow.png"
        width: root.width * 0.6
        height: width
        x: root.width - width * 0.7
        y: root.height - height * 0.6
        opacity: 0.7
        SequentialAnimation on y {
            loops: Animation.Infinite
            NumberAnimation { to: root.height - lightB.height * 0.75; duration: 22000; easing.type: Easing.InOutSine }
            NumberAnimation { to: root.height - lightB.height * 0.6; duration: 22000; easing.type: Easing.InOutSine }
        }
    }
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#260B0912" }
            GradientStop { position: 0.6; color: "#4D0B0912" }
            GradientStop { position: 1.0; color: "#B30B0912" }
        }
    }

    // Everything below appears with a short animation.
    Item {
        id: stage
        anchors.fill: parent

        // Top bar: ChoutesOS logo and host name.
        Item {
            id: topBar
            x: 48
            y: 36
            width: parent.width - 96
            height: 40
            opacity: 0
            Image {
                id: logo
                anchors.verticalCenter: parent.verticalCenter
                height: 32
                width: 170
                source: root.setting("logo", "/usr/share/choutesos/logo/choutesos-horizontal-white.svg")
                sourceSize.height: 64
                fillMode: Image.PreserveAspectFit
                horizontalAlignment: Image.AlignLeft
                smooth: true
            }
            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: typeof sddm !== "undefined" && sddm.hostName ? sddm.hostName : ""
                color: root.textFaint
                font.family: "Inter"
                font.pixelSize: 13
                font.letterSpacing: 0.4
            }
        }

        // Clock and date.
        Column {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(parent.height * 0.13)
            spacing: 2
            opacity: 0
            property date now: new Date()
            transform: Translate { id: clockShift; y: -18 }
            Timer {
                interval: 1000
                running: true
                repeat: true
                onTriggered: clock.now = new Date()
            }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 10
                Text {
                    id: time
                    text: Qt.formatTime(clock.now, root.twelveHours ? "h:mm" : "HH:mm")
                    color: root.text
                    font.family: "Inter"
                    font.pixelSize: 112
                    font.weight: Font.Light
                    font.letterSpacing: -2
                }
                Text {
                    anchors.baseline: time.baseline
                    visible: root.twelveHours
                    text: Qt.formatTime(clock.now, "AP")
                    color: root.textMuted
                    font.family: "Inter"
                    font.pixelSize: 30
                    font.weight: Font.Medium
                }
            }
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: clock.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM yyyy")
                color: root.textMuted
                font.family: "Inter"
                font.pixelSize: 19
                font.letterSpacing: 0.3
            }
        }

        // Login card: frosted glass over the background.
        Item {
            id: loginCard
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(clock.y + clock.height + Math.max(40, parent.height * 0.05))
            width: 440
            height: cardColumn.implicitHeight + 72
            opacity: 0
            scale: 0.96
            transform: Translate { id: shakeShift }

            // The blurred background behind the card, cut to its rounded corners. With a
            // background chosen in System Settings, the card is a plain dark glass.
            Image { id: blurSource; source: "background-blur.jpg"; visible: false }
            Canvas {
                id: glass
                anchors.fill: parent
                readonly property string picture: Qt.resolvedUrl("background-blur.jpg")
                Component.onCompleted: loadImage(picture)
                onImageLoaded: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    var c = getContext("2d");
                    c.reset();
                    c.beginPath();
                    c.roundedRect(0, 0, width, height, 28, 28);
                    c.closePath();
                    c.clip();
                    var iw = blurSource.implicitWidth, ih = blurSource.implicitHeight;
                    if (root.ownBackground && isImageLoaded(picture) && iw > 0 && ih > 0) {
                        var s = Math.max(root.width / iw, root.height / ih);
                        var ox = (root.width - iw * s) / 2, oy = (root.height - ih * s) / 2;
                        c.drawImage(picture, (loginCard.x - ox) / s, (loginCard.y - oy) / s, width / s, height / s,
                                    0, 0, width, height);
                        c.fillStyle = "rgba(19, 17, 27, 0.55)";
                    } else {
                        c.fillStyle = "rgba(19, 17, 27, 0.88)";
                    }
                    c.fillRect(0, 0, width, height);
                    // A light from the top: the glass catches the light of the room.
                    var g = c.createLinearGradient(0, 0, 0, height);
                    g.addColorStop(0, "rgba(255, 255, 255, 0.07)");
                    g.addColorStop(0.4, "rgba(255, 255, 255, 0.0)");
                    c.fillStyle = g;
                    c.fillRect(0, 0, width, height);
                }
                Connections {
                    target: blurSource
                    function onStatusChanged() { glass.requestPaint(); }
                }
                Connections {
                    target: loginCard
                    function onXChanged() { glass.requestPaint(); }
                    function onYChanged() { glass.requestPaint(); }
                }
                Connections {
                    target: root
                    function onWidthChanged() { glass.requestPaint(); }
                    function onHeightChanged() { glass.requestPaint(); }
                }
            }
            Rectangle {
                anchors.fill: parent
                radius: 28
                color: "transparent"
                border.width: 1
                border.color: root.failed ? "#80FF8A99" : "#33FFFFFF"
                Behavior on border.color { ColorAnimation { duration: 200 } }
            }

            SequentialAnimation {
                id: shake
                NumberAnimation { target: shakeShift; property: "x"; to: -14; duration: 50 }
                NumberAnimation { target: shakeShift; property: "x"; to: 12; duration: 70 }
                NumberAnimation { target: shakeShift; property: "x"; to: -8; duration: 60 }
                NumberAnimation { target: shakeShift; property: "x"; to: 5; duration: 60 }
                NumberAnimation { target: shakeShift; property: "x"; to: 0; duration: 50 }
            }

            Column {
                id: cardColumn
                anchors.horizontalCenter: parent.horizontalCenter
                y: 36
                width: parent.width - 72
                spacing: 16

                // User picture with a ring in the ChoutesOS colours; it turns while the
                // password is checked.
                Item {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 108
                    height: 108
                    Shape {
                        id: ring
                        anchors.fill: parent
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeColor: "transparent"
                            strokeWidth: -1
                            fillRule: ShapePath.OddEvenFill
                            fillGradient: ConicalGradient {
                                centerX: 54
                                centerY: 54
                                angle: 90
                                GradientStop { position: 0.0; color: "#C4ABFF" }
                                GradientStop { position: 0.35; color: "#7C46F3" }
                                GradientStop { position: 0.7; color: "#3B2A8F" }
                                GradientStop { position: 1.0; color: "#C4ABFF" }
                            }
                            PathSvg { path: "M 54 0 A 54 54 0 1 1 53.99 0 Z M 54 4 A 50 50 0 1 0 54.01 4 Z" }
                        }
                        RotationAnimator on rotation {
                            from: 0
                            to: 360
                            duration: 1200
                            loops: Animation.Infinite
                            running: root.busy
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        anchors.margins: 7
                        radius: width / 2
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#8A5AF6" }
                            GradientStop { position: 1.0; color: "#4A1FB8" }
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
                    // The picture of the account, drawn in a circle. The stock face of SDDM is
                    // not used; the first letter of the name is shown instead.
                    Canvas {
                        id: avatar
                        anchors.fill: parent
                        anchors.margins: 7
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
                }

                Column {
                    width: parent.width
                    spacing: 4
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: {
                            var h = clock.now.getHours();
                            return h < 5 ? qsTr("Good night") : h < 12 ? qsTr("Good morning")
                                 : h < 18 ? qsTr("Good afternoon") : qsTr("Good evening");
                        }
                        color: root.accentText
                        font.family: "Inter"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        font.letterSpacing: 1.2
                        font.capitalization: Font.AllUppercase
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: root.currentUser ? root.currentUser.displayName : qsTr("Welcome")
                        color: root.text
                        font.family: "Inter"
                        font.pixelSize: 26
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                }

                // Password field with the login button.
                Rectangle {
                    id: field
                    width: parent.width
                    height: 54
                    radius: 16
                    color: password.activeFocus ? "#99100D18" : "#73100D18"
                    border.width: password.activeFocus || root.failed ? 2 : 1
                    border.color: root.failed ? root.danger : password.activeFocus ? root.accent : "#33FFFFFF"
                    Behavior on border.color { ColorAnimation { duration: 160 } }
                    Behavior on color { ColorAnimation { duration: 160 } }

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
                            text: root.busy ? qsTr("Signing in…") : qsTr("Enter your password")
                            color: root.textFaint
                            font: password.font
                        }
                    }
                    // Show or hide the password.
                    Item {
                        id: reveal
                        property bool shown: false
                        anchors.right: go.left
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        width: 34
                        height: 34
                        opacity: password.text !== "" ? 1 : 0
                        visible: opacity > 0
                        Behavior on opacity { NumberAnimation { duration: 150 } }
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
                        anchors.rightMargin: 7
                        anchors.verticalCenter: parent.verticalCenter
                        width: 40
                        height: 40
                        radius: 12
                        color: goArea.pressed ? "#6A33E0" : goArea.containsMouse ? root.accentHover : root.accent
                        scale: goArea.pressed ? 0.94 : 1
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on scale { NumberAnimation { duration: 90 } }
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
                Item {
                    width: parent.width
                    height: 20
                    readonly property bool capsOn: typeof keyboard !== "undefined" && keyboard && keyboard.capsLock
                    opacity: root.failed || capsOn ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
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
                }

                // Other accounts.
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 10
                    visible: users.count > 1
                    Repeater {
                        model: users.count
                        Rectangle {
                            id: chip
                            required property int index
                            readonly property var account: users.itemAt(index)
                            width: 38
                            height: 38
                            radius: 19
                            color: index === root.userIndex ? root.accent : "#26FFFFFF"
                            border.width: 2
                            border.color: chipArea.containsMouse ? root.accentText : "transparent"
                            scale: chipArea.containsMouse ? 1.08 : 1
                            Behavior on scale { NumberAnimation { duration: 120 } }
                            Behavior on color { ColorAnimation { duration: 160 } }
                            Text {
                                anchors.centerIn: parent
                                text: chip.account ? chip.account.displayName.charAt(0).toUpperCase() : ""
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
                                    root.userIndex = chip.index;
                                    root.failed = false;
                                    password.text = "";
                                    password.forceActiveFocus();
                                }
                            }
                        }
                    }
                }
            }
        }

        // Bottom left: session and keyboard layout.
        Row {
            id: bottomLeft
            x: 40
            y: parent.height - height - 36
            spacing: 10
            opacity: 0
            Pill {
                id: sessionPill
                glyph: "monitor"
                label: root.sessionName
                chevron: sessions.count > 1
                visible: sessions.count > 0
                onClicked: if (sessions.count > 1) sessionList.visible = !sessionList.visible
            }
            Pill {
                glyph: "keyboard"
                label: {
                    if (typeof keyboard === "undefined" || !keyboard || !keyboard.layouts || keyboard.layouts.length < 1)
                        return "";
                    var layout = keyboard.layouts[keyboard.currentLayout];
                    return layout && layout.shortName ? String(layout.shortName).toUpperCase() : "";
                }
                visible: label !== ""
                chevron: false
            }
        }

        // Bottom right: Sleep, Restart, Shut Down.
        Row {
            id: bottomRight
            x: parent.width - width - 40
            y: parent.height - height - 36
            spacing: 12
            opacity: 0
            Repeater {
                model: [
                    { glyph: "moon", label: qsTr("Sleep"), action: "suspend" },
                    { glyph: "restart", label: qsTr("Restart"), action: "reboot" },
                    { glyph: "power", label: qsTr("Shut Down"), action: "powerOff" }
                ]
                Item {
                    id: powerButton
                    required property var modelData
                    readonly property bool allowed: modelData.action === "suspend" ? sddm.canSuspend
                                                  : modelData.action === "reboot" ? sddm.canReboot : sddm.canPowerOff
                    visible: allowed
                    width: 52
                    height: 52
                    // Name of the button, shown above it while the pointer is on it.
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: powerArea.containsMouse ? -40 : -32
                        width: tipText.implicitWidth + 20
                        height: 28
                        radius: 8
                        color: "#E6161320"
                        border.width: 1
                        border.color: "#33FFFFFF"
                        opacity: powerArea.containsMouse ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 140 } }
                        Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                        Text {
                            id: tipText
                            anchors.centerIn: parent
                            text: powerButton.modelData.label
                            color: root.text
                            font.family: "Inter"
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                    }
                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: powerArea.pressed ? "#40FFFFFF" : powerArea.containsMouse ? "#2EFFFFFF" : "#17FFFFFF"
                        border.width: 1
                        border.color: powerArea.containsMouse ? "#59FFFFFF" : "#26FFFFFF"
                        scale: powerArea.pressed ? 0.94 : 1
                        Behavior on color { ColorAnimation { duration: 120 } }
                        Behavior on scale { NumberAnimation { duration: 90 } }
                        Glyph {
                            anchors.centerIn: parent
                            name: powerButton.modelData.glyph
                            size: 21
                            color: root.text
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

        // List of sessions, above the session button.
        Rectangle {
            id: sessionList
            visible: false
            x: bottomLeft.x
            y: bottomLeft.y - height - 10
            width: 300
            height: sessionColumn.implicitHeight + 12
            radius: 14
            color: "#F2161320"
            border.width: 1
            border.color: "#33FFFFFF"
            z: 10
            Column {
                id: sessionColumn
                x: 6
                y: 6
                width: parent.width - 12
                Repeater {
                    model: sessions.count
                    Rectangle {
                        id: sessionItem
                        required property int index
                        width: sessionColumn.width
                        height: 38
                        radius: 10
                        color: index === root.sessionIndex ? "#337C46F3" : itemArea.containsMouse ? "#1AFFFFFF" : "transparent"
                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 24
                            text: sessions.itemAt(sessionItem.index) ? sessions.itemAt(sessionItem.index).sessionName : ""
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
                                root.sessionIndex = sessionItem.index;
                                sessionList.visible = false;
                                password.forceActiveFocus();
                            }
                        }
                    }
                }
            }
        }
    }

    // A pill button at the bottom: icon, text, and a small arrow when it opens a list.
    component Pill: Rectangle {
        id: pill
        property string glyph
        property string label
        property bool chevron: false
        signal clicked()
        width: pillRow.implicitWidth + 28
        height: 38
        radius: 19
        color: pillArea.containsMouse ? "#2EFFFFFF" : "#17FFFFFF"
        border.width: 1
        border.color: "#26FFFFFF"
        Behavior on color { ColorAnimation { duration: 120 } }
        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: 8
            Glyph { anchors.verticalCenter: parent.verticalCenter; name: pill.glyph; size: 15; color: "#CDC8DE" }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: pill.label
                color: "#CDC8DE"
                font.family: "Inter"
                font.pixelSize: 13
                font.weight: Font.Medium
            }
            Glyph { anchors.verticalCenter: parent.verticalCenter; name: "chevronDown"; size: 13; color: "#CDC8DE"; visible: pill.chevron }
        }
        MouseArea {
            id: pillArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: pill.chevron ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: pill.clicked()
        }
    }

    // The screen appears: the clock comes down, the card grows in, the bars fade in.
    ParallelAnimation {
        id: enter
        NumberAnimation { target: topBar; property: "opacity"; to: 1; duration: 500; easing.type: Easing.OutCubic }
        NumberAnimation { target: clock; property: "opacity"; to: 1; duration: 600; easing.type: Easing.OutCubic }
        NumberAnimation { target: clockShift; property: "y"; to: 0; duration: 700; easing.type: Easing.OutCubic }
        SequentialAnimation {
            PauseAnimation { duration: 120 }
            ParallelAnimation {
                NumberAnimation { target: loginCard; property: "opacity"; to: 1; duration: 500; easing.type: Easing.OutCubic }
                NumberAnimation { target: loginCard; property: "scale"; to: 1; duration: 600; easing.type: Easing.OutBack }
            }
        }
        SequentialAnimation {
            PauseAnimation { duration: 300 }
            ParallelAnimation {
                NumberAnimation { target: bottomLeft; property: "opacity"; to: 1; duration: 500 }
                NumberAnimation { target: bottomRight; property: "opacity"; to: 1; duration: 500 }
            }
        }
    }

    // The session starts: the card shrinks away and the screen fades to black.
    ParallelAnimation {
        id: leave
        NumberAnimation { target: loginCard; property: "scale"; to: 0.92; duration: 350; easing.type: Easing.InCubic }
        NumberAnimation { target: stage; property: "opacity"; to: 0; duration: 350 }
        NumberAnimation { target: curtain; property: "opacity"; to: 1; duration: 500 }
    }
    Rectangle {
        id: curtain
        anchors.fill: parent
        color: "#000000"
        opacity: 0
    }

    // A click outside the session list closes it.
    MouseArea {
        anchors.fill: parent
        z: -1
        onClicked: { sessionList.visible = false; password.forceActiveFocus(); }
    }

    Component.onCompleted: {
        password.forceActiveFocus();
        enter.start();
    }
}
