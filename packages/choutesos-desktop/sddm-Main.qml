// Login screen of Choutes Project (SDDM, Qt 6).
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#101216"

    readonly property color accent: config.accent || "#3d7eff"
    readonly property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property string userName: userList.currentItem ? userList.currentItem.login : userModel.lastUser
    property bool busy: false

    Image {
        anchors.fill: parent
        source: config.background ? "file://" + config.background : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        smooth: true
    }
    Rectangle { anchors.fill: parent; color: "#000000"; opacity: 0.35 }

    Column {
        anchors.top: parent.top
        anchors.topMargin: root.height * 0.12
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2
        Text {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            color: "white"
            font.family: "Inter"
            font.pixelSize: Math.round(root.height * 0.085)
            font.weight: Font.Light
            text: Qt.formatTime(new Date(), "HH:mm")
        }
        Text {
            id: day
            anchors.horizontalCenter: parent.horizontalCenter
            color: "#e6e8ee"
            font.family: "Inter"
            font.pixelSize: Math.round(root.height * 0.022)
            text: Qt.formatDate(new Date(), "dddd, d MMMM")
        }
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: { clock.text = Qt.formatTime(new Date(), "HH:mm"); day.text = Qt.formatDate(new Date(), "dddd, d MMMM") }
        }
    }

    Rectangle {
        id: card
        width: 380
        height: content.implicitHeight + 48
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.height * 0.08
        radius: 18
        color: Qt.rgba(0.08, 0.09, 0.11, 0.78)
        border.color: Qt.rgba(1, 1, 1, 0.08)

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 24
            spacing: 14

            ListView {
                id: userList
                Layout.fillWidth: true
                Layout.preferredHeight: 116
                orientation: ListView.Horizontal
                model: userModel
                currentIndex: root.userIndex
                clip: true
                interactive: count > 1
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: width / 2 - 54
                preferredHighlightEnd: width / 2 + 54
                delegate: Item {
                    property string login: model.name
                    width: 108; height: 116
                    opacity: ListView.isCurrentItem ? 1 : 0.5
                    Rectangle {
                        id: avatar
                        width: 76; height: 76; radius: 38
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: root.accent
                        Text {
                            anchors.centerIn: parent
                            color: "white"; font.family: "Inter"; font.pixelSize: 32; font.weight: Font.DemiBold
                            text: (model.realName || model.name || "?").charAt(0).toUpperCase()
                            visible: !face.visible
                        }
                        Image {
                            id: face
                            anchors.fill: parent; anchors.margins: 2
                            source: model.icon ? "file://" + model.icon : ""
                            visible: status === Image.Ready && model.icon && model.icon.indexOf(".face") >= 0
                            fillMode: Image.PreserveAspectCrop
                        }
                    }
                    Text {
                        anchors.top: avatar.bottom; anchors.topMargin: 8
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight
                        color: "white"; font.family: "Inter"; font.pixelSize: 15; font.weight: Font.Medium
                        text: model.realName || model.name
                    }
                    MouseArea { anchors.fill: parent; onClicked: { userList.currentIndex = index; password.forceActiveFocus() } }
                }
            }

            TextField {
                id: password
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                echoMode: TextInput.Password
                placeholderText: "Password"
                placeholderTextColor: "#9aa1ad"
                color: "white"
                font.family: "Inter"; font.pixelSize: 15
                leftPadding: 14; rightPadding: 14
                focus: true
                enabled: !root.busy
                background: Rectangle {
                    radius: 10
                    color: Qt.rgba(1, 1, 1, 0.08)
                    border.color: password.activeFocus ? root.accent : Qt.rgba(1, 1, 1, 0.12)
                    border.width: password.activeFocus ? 2 : 1
                }
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
            }

            Button {
                id: loginButton
                Layout.fillWidth: true
                Layout.preferredHeight: 44
                enabled: !root.busy
                onClicked: root.login()
                contentItem: Text {
                    text: root.busy ? "Signing in…" : "Sign in"
                    color: "white"; font.family: "Inter"; font.pixelSize: 15; font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle { radius: 10; color: loginButton.down ? Qt.darker(root.accent, 1.2) : root.accent }
            }

            Text {
                id: message
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: "#ffb4b4"; font.family: "Inter"; font.pixelSize: 13
                text: ""
                visible: text.length > 0
            }
        }
    }

    Row {
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: 24
        spacing: 10
        Repeater {
            model: [
                { label: "Restart", action: "reboot", show: sddm.canReboot },
                { label: "Shut down", action: "poweroff", show: sddm.canPowerOff }
            ]
            delegate: Button {
                visible: modelData.show
                onClicked: modelData.action === "reboot" ? sddm.reboot() : sddm.powerOff()
                contentItem: Text {
                    text: modelData.label; color: "white"; font.family: "Inter"; font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle { implicitWidth: 112; implicitHeight: 38; radius: 10; color: parent.down ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.12) }
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: 28
        color: "#d6d9e0"; font.family: "Inter"; font.pixelSize: 14
        text: "Choutes Project"
    }

    function login() {
        if (root.busy) return
        message.text = ""
        root.busy = true
        sddm.login(root.userName, password.text, root.sessionIndex)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false
            password.text = ""
            message.text = "The password is not correct. Try again."
            password.forceActiveFocus()
        }
        function onLoginSucceeded() { message.text = "" }
    }

    Component.onCompleted: password.forceActiveFocus()
}
