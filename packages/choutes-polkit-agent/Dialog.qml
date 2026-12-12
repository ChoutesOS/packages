/*
    ChoutesOS authentication dialog (the window of choutes-polkit-agent; ChoutesOS 27 design). "Administrator access
    needed": the question, what asks (the polkit action, its publisher, the program), "Show more details", the user
    whose password polkit wants, the password field, Yes and No. The answer goes to polkit (auth.submit); polkit
    checks it with PAM. Escape or No cancels.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami

Window {
    id: win
    width: 420
    height: card.height
    visible: false
    color: "transparent"
    flags: Qt.Dialog | Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint
    title: qsTr("Administrator access needed")
    property bool details: false

    onVisibleChanged: {
        if (visible) {
            win.details = false;
            win.x = Math.round((Screen.width - win.width) / 2);
            win.y = Math.round((Screen.height - card.height) / 2);
            password.forceActiveFocus();
        }
    }
    Connections {
        target: auth
        function onClearField() { password.text = ""; }
    }
    function accept() {
        if (!auth.waiting)
            return;
        auth.submit(password.text);
        password.text = "";
    }

    Rectangle {
        id: card
        width: win.width
        height: column.implicitHeight + 32 + buttons.height
        radius: 16
        color: "#121219"
        border.width: 1
        border.color: "#2A2A35"
        clip: true

        Column {
            id: column
            x: 16
            y: 16
            width: parent.width - 32
            spacing: 14
            Row {
                spacing: 8
                Kirigami.Icon { width: 16; height: 16; source: "choutesos" }
                Text { text: qsTr("Administrator access needed"); color: "#C9C9D6"; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
            }
            Text {
                width: parent.width
                text: qsTr("Do you want to allow this app to make changes to your device?")
                wrapMode: Text.WordWrap
                color: "#FFFFFF"
                font.family: "Poppins"
                font.pixelSize: 19
                font.weight: Font.DemiBold
            }
            Row {
                width: parent.width
                spacing: 12
                Rectangle {
                    width: 32
                    height: 32
                    radius: 6
                    color: "#8B5CF6"
                    Kirigami.Icon { anchors.centerIn: parent; width: 22; height: 22; source: auth.iconName; color: "#FFFFFF" }
                }
                Column {
                    width: parent.width - 44
                    spacing: 2
                    Text { width: parent.width; text: auth.appName; wrapMode: Text.WordWrap; color: "#FFFFFF"; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Text { width: parent.width; visible: auth.publisher !== ""; text: qsTr("Publisher: %1").arg(auth.publisher); elide: Text.ElideRight; color: "#A2A2B3"; font.pixelSize: 12 }
                    Text { width: parent.width; text: qsTr("File origin: This computer"); color: "#A2A2B3"; font.pixelSize: 12 }
                }
            }
            Text {
                text: win.details ? qsTr("Hide details") : qsTr("Show more details")
                color: moreArea.containsMouse ? "#C4B5FD" : "#FFFFFF"
                font.pixelSize: 13
                font.weight: Font.DemiBold
                MouseArea { id: moreArea; anchors.fill: parent; anchors.margins: -4; hoverEnabled: true; onClicked: win.details = !win.details }
            }
            Rectangle {
                visible: win.details
                width: parent.width
                height: detailText.implicitHeight + 16
                radius: 10
                color: "#0B0B10"
                Text {
                    id: detailText
                    x: 8
                    y: 8
                    width: parent.width - 16
                    wrapMode: Text.WrapAnywhere
                    color: "#C9C9D6"
                    font.family: "monospace"
                    font.pixelSize: 11
                    text: qsTr("Action: %1").arg(auth.actionId) + "\n" + auth.message
                          + (auth.program !== "" ? "\n" + qsTr("Program: %1").arg(auth.program) : "")
                }
            }
            Rectangle { width: parent.width; height: 1; color: "#22222C" }
            Text {
                width: parent.width
                text: auth.prompt !== "" && auth.prompt.toLowerCase().indexOf("password") < 0 ? auth.prompt : qsTr("Enter your password to continue.")
                wrapMode: Text.WordWrap
                color: "#FFFFFF"
                font.pixelSize: 13
            }
            Row {
                spacing: 10
                Rectangle {
                    width: 36
                    height: 36
                    radius: 18
                    color: "#2B2150"
                    clip: true
                    Text {
                        anchors.centerIn: parent
                        visible: !face.visible
                        text: (auth.userName || "?").charAt(0).toUpperCase()
                        color: "#FFFFFF"
                        font.pixelSize: 14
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
                    Text { text: auth.userName; color: "#FFFFFF"; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Text { text: auth.userLogin; color: "#A2A2B3"; font.pixelSize: 12 }
                }
            }
            Rectangle {
                width: parent.width
                height: 36
                radius: 10
                color: "#0B0B10"
                border.width: 1
                border.color: password.activeFocus ? "#8B5CF6" : "#2E2E3A"
                TextInput {
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: auth.echo ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    color: "#FFFFFF"
                    font.pixelSize: 14
                    clip: true
                    onAccepted: win.accept()
                    Keys.onEscapePressed: auth.cancel()
                }
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text === ""
                    text: qsTr("Password")
                    color: "#8A8AA0"
                    font.pixelSize: 14
                }
            }
            Text {
                width: parent.width
                visible: auth.error !== ""
                text: auth.error
                wrapMode: Text.WordWrap
                color: "#FF8A99"
                font.pixelSize: 12
            }
        }
        Rectangle {
            id: buttons
            anchors.bottom: parent.bottom
            width: parent.width
            height: 64
            color: "#0D0D13"
            Row {
                anchors.centerIn: parent
                spacing: 8
                Rectangle {
                    width: (card.width - 32 - 8) / 2
                    height: 32
                    radius: 10
                    opacity: auth.waiting ? 1 : 0.6
                    color: yesArea.containsMouse ? "#7C3AED" : "#8B5CF6"
                    Text { anchors.centerIn: parent; text: qsTr("Yes"); color: "#FFFFFF"; font.pixelSize: 13; font.weight: Font.DemiBold }
                    MouseArea { id: yesArea; anchors.fill: parent; hoverEnabled: true; onClicked: win.accept() }
                }
                Rectangle {
                    width: (card.width - 32 - 8) / 2
                    height: 32
                    radius: 10
                    color: noArea.containsMouse ? "#262632" : "#1C1C26"
                    Text { anchors.centerIn: parent; text: qsTr("No"); color: "#FFFFFF"; font.pixelSize: 13 }
                    MouseArea { id: noArea; anchors.fill: parent; hoverEnabled: true; onClicked: auth.cancel() }
                }
            }
        }
    }
}
