/*
    ChoutesOS authentication dialog (the window of choutes-polkit-agent; the design of choutes.com). A card in the
    middle of the screen: the ChoutesOS logo, "Allow changes to this computer?", what asks for it (the polkit
    message and, on request, the action and the program), the user whose password is needed, the password with an
    eye to show it, Cancel and Allow. The answer goes to polkit (auth.submit), which checks it with PAM. Escape or
    Cancel cancels. Only QtQuick is used, so the dialog always loads.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window

Window {
    id: win
    width: 460
    height: card.height + 48
    visible: false
    color: "transparent"
    flags: Qt.Dialog | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    title: qsTr("Allow changes")
    property bool details: false
    property bool shown: false

    onVisibleChanged: {
        if (visible) {
            win.details = false;
            win.shown = false;
            win.x = Math.round((Screen.width - win.width) / 2);
            win.y = Math.round((Screen.height - win.height) / 2);
            password.forceActiveFocus();
            appear.restart();
        }
    }
    Connections {
        target: auth
        function onClearField() { password.text = ""; }
    }
    function accept() {
        if (!auth.waiting || password.text === "")
            return;
        auth.submit(password.text);
        password.text = "";
    }

    component Glyph: Canvas {
        id: glyph
        property string kind: "lock"
        property color tint: "#FFFFFF"
        width: 20
        height: 20
        onKindChanged: requestPaint()
        onTintChanged: requestPaint()
        onPaint: {
            var c = getContext("2d");
            c.reset();
            c.scale(width / 24, height / 24);
            c.strokeStyle = tint;
            c.fillStyle = tint;
            c.lineWidth = 1.8;
            c.lineCap = "round";
            c.lineJoin = "round";
            if (kind === "lock") {
                c.beginPath(); c.roundedRect(5, 10.5, 14, 10, 2, 2); c.stroke();
                c.beginPath(); c.arc(12, 10.5, 4, Math.PI, 0); c.stroke();
                c.beginPath(); c.arc(12, 15.5, 1.3, 0, Math.PI * 2); c.fill();
            } else if (kind === "eye" || kind === "eye-off") {
                c.beginPath(); c.moveTo(2.5, 12); c.quadraticCurveTo(12, 3, 21.5, 12); c.quadraticCurveTo(12, 21, 2.5, 12); c.stroke();
                c.beginPath(); c.arc(12, 12, 3, 0, Math.PI * 2); c.stroke();
                if (kind === "eye-off") { c.beginPath(); c.moveTo(5, 19); c.lineTo(19, 5); c.stroke(); }
            } else if (kind === "chevron") {
                c.beginPath(); c.moveTo(8, 10); c.lineTo(12, 14); c.lineTo(16, 10); c.stroke();
            }
        }
    }
    component Button: Rectangle {
        id: button
        property string label
        property bool primary: false
        signal activated()
        height: 44
        radius: 12
        color: primary ? (area.pressed ? "#6D28D9" : (area.containsMouse ? "#9D74F8" : "#8B5CF6"))
                       : (area.containsMouse ? "#24242F" : "#1A1A24")
        border.width: primary ? 0 : 1
        border.color: "#2A2A36"
        Text { anchors.centerIn: parent; text: button.label; color: "#FFFFFF"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.activated() }
    }

    Rectangle {
        id: card
        x: 24
        y: 24
        width: win.width - 48
        height: column.implicitHeight + 56
        radius: 20
        color: "#121219"
        border.width: 1
        border.color: "#2A2A36"
        opacity: 0
        scale: 0.97
        ParallelAnimation {
            id: appear
            NumberAnimation { target: card; property: "opacity"; from: 0; to: 1; duration: 160; easing.type: Easing.OutCubic }
            NumberAnimation { target: card; property: "scale"; from: 0.97; to: 1; duration: 180; easing.type: Easing.OutCubic }
        }
        // The light of choutes.com at the top of the card.
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 1
            height: 120
            radius: 19
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#2A1C52" }
                GradientStop { position: 1.0; color: "#00121219" }
            }
        }

        Column {
            id: column
            x: 28
            y: 28
            width: parent.width - 56
            spacing: 18

            Row {
                spacing: 14
                Rectangle {
                    width: 52
                    height: 52
                    radius: 16
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#9D74F8" }
                        GradientStop { position: 1.0; color: "#5B3DF5" }
                    }
                    Glyph { anchors.centerIn: parent; width: 26; height: 26; kind: "lock" }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 2
                    Row {
                        spacing: 6
                        Image {
                            width: 14
                            height: 14
                            anchors.verticalCenter: parent.verticalCenter
                            source: "file:///usr/share/icons/hicolor/scalable/apps/choutes.svg"
                            sourceSize.width: 28
                            sourceSize.height: 28
                        }
                        Text { text: qsTr("ChoutesOS"); color: "#B79CFF"; font.family: "Inter"; font.pixelSize: 12; font.weight: Font.DemiBold }
                    }
                    Text { text: qsTr("Allow changes to this computer?"); color: "#F3F3F7"; font.family: "Poppins"; font.pixelSize: 19; font.weight: Font.DemiBold }
                }
            }

            Text {
                width: parent.width
                text: auth.message !== "" ? auth.message : qsTr("An app wants to make a change that needs your password.")
                color: "#C9C9D6"
                font.family: "Inter"
                font.pixelSize: 14
                lineHeight: 1.3
                wrapMode: Text.WordWrap
            }

            Rectangle {
                width: parent.width
                height: detailColumn.implicitHeight + 24
                radius: 14
                color: "#17171F"
                border.width: 1
                border.color: "#22222D"
                Column {
                    id: detailColumn
                    x: 14
                    y: 12
                    width: parent.width - 28
                    spacing: 8
                    Item {
                        width: parent.width
                        height: 22
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: auth.appName !== "" ? auth.appName : qsTr("System change")
                            color: "#F3F3F7"
                            font.family: "Inter"
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            width: parent.width - more.width - 8
                        }
                        Row {
                            id: more
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Text { text: win.details ? qsTr("Less") : qsTr("Details"); color: moreArea.containsMouse ? "#C4B5FD" : "#A78BFA"; font.family: "Inter"; font.pixelSize: 12; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter }
                            Glyph { width: 16; height: 16; kind: "chevron"; tint: "#A78BFA"; rotation: win.details ? 180 : 0; anchors.verticalCenter: parent.verticalCenter }
                        }
                        MouseArea { id: moreArea; anchors.fill: more; anchors.margins: -6; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.details = !win.details }
                    }
                    Text {
                        visible: win.details
                        width: parent.width
                        wrapMode: Text.WrapAnywhere
                        color: "#A2A2B3"
                        font.family: "monospace"
                        font.pixelSize: 11
                        lineHeight: 1.3
                        text: qsTr("Action: %1").arg(auth.actionId)
                              + (auth.publisher !== "" ? "\n" + qsTr("From: %1").arg(auth.publisher) : "")
                              + (auth.program !== "" ? "\n" + qsTr("Program: %1").arg(auth.program) : "")
                    }
                }
            }

            Row {
                spacing: 12
                Rectangle {
                    width: 40
                    height: 40
                    radius: 20
                    clip: true
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: "#9D74F8" }
                        GradientStop { position: 1.0; color: "#3B4CE6" }
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: !face.visible
                        text: (auth.userName || "?").charAt(0).toUpperCase()
                        color: "#FFFFFF"
                        font.family: "Poppins"
                        font.pixelSize: 16
                        font.weight: Font.DemiBold
                    }
                    Image {
                        id: face
                        anchors.fill: parent
                        visible: status === Image.Ready
                        source: auth.userPicture !== "" ? "file://" + auth.userPicture : ""
                        fillMode: Image.PreserveAspectCrop
                    }
                }
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1
                    Text { text: auth.userName; color: "#F3F3F7"; font.family: "Inter"; font.pixelSize: 14; font.weight: Font.DemiBold }
                    Text { text: auth.userLogin !== "" ? qsTr("Administrator · %1").arg(auth.userLogin) : qsTr("Administrator"); color: "#8A8AA0"; font.family: "Inter"; font.pixelSize: 12 }
                }
            }

            Rectangle {
                width: parent.width
                height: 48
                radius: 12
                color: "#17171F"
                border.width: password.activeFocus || auth.error !== "" ? 2 : 1
                border.color: auth.error !== "" ? "#F87171" : (password.activeFocus ? "#8B5CF6" : "#2A2A36")
                TextInput {
                    id: password
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.right: eye.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    echoMode: auth.echo || win.shown ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    color: "#FFFFFF"
                    font.family: "Inter"
                    font.pixelSize: 15
                    clip: true
                    selectByMouse: true
                    onAccepted: win.accept()
                    Keys.onEscapePressed: auth.cancel()
                }
                Text {
                    anchors.left: password.left
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === ""
                    text: auth.prompt !== "" && auth.prompt.toLowerCase().indexOf("password") < 0 ? auth.prompt : qsTr("Password")
                    color: "#6E6E84"
                    font.family: "Inter"
                    font.pixelSize: 15
                }
                Rectangle {
                    id: eye
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: 32
                    height: 32
                    radius: 8
                    visible: !auth.echo
                    color: eyeArea.containsMouse ? "#24242F" : "transparent"
                    Glyph { anchors.centerIn: parent; width: 18; height: 18; kind: win.shown ? "eye-off" : "eye"; tint: "#A2A2B3" }
                    MouseArea { id: eyeArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.shown = !win.shown }
                }
            }
            Text {
                width: parent.width
                visible: auth.error !== ""
                text: auth.error
                wrapMode: Text.WordWrap
                color: "#F87171"
                font.family: "Inter"
                font.pixelSize: 13
            }

            Row {
                width: parent.width
                spacing: 10
                Button {
                    width: (parent.width - 10) / 2
                    label: qsTr("Cancel")
                    onActivated: auth.cancel()
                }
                Button {
                    width: (parent.width - 10) / 2
                    primary: true
                    label: qsTr("Allow")
                    opacity: auth.waiting && password.text !== "" ? 1 : 0.5
                    onActivated: win.accept()
                }
            }
        }
    }
}
