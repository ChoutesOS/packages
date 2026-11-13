// First start of Choutes Project.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: win
    visible: true
    // No window manager runs here: the window covers the screen by itself.
    flags: testMode ? Qt.Window : Qt.FramelessWindowHint
    width: 1280
    height: 800
    color: "#0b0a13"
    title: "Choutes Project"
    font.family: "Inter"
    font.pixelSize: 15

    readonly property color accent: "#3d7eff"
    readonly property color fg: "#eef0f5"
    readonly property color dim: "#a3a9b6"
    readonly property color field: "#1b1d25"
    readonly property color line: "#2f333d"
    property int step: 0
    property string error: ""
    property bool working: false

    Image {
        anchors.fill: parent
        source: "file:///usr/share/backgrounds/choutesos/ChoutesOS-Wallpaper-07-kontur-gelap.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.55
    }

    component Field: TextField {
        id: f
        Layout.fillWidth: true
        Layout.preferredHeight: 46
        color: win.fg
        placeholderTextColor: "#7d8492"
        leftPadding: 14; rightPadding: 14
        selectByMouse: true
        background: Rectangle {
            radius: 10; color: win.field
            border.color: f.activeFocus ? win.accent : win.line
            border.width: f.activeFocus ? 2 : 1
        }
    }
    component Secret: Field {
        id: s
        property bool shown: false
        echoMode: shown ? TextInput.Normal : TextInput.Password
        rightPadding: 64
        Label {
            anchors.right: parent.right; anchors.rightMargin: 14; anchors.verticalCenter: parent.verticalCenter
            text: s.shown ? "Hide" : "Show"; color: win.accent; font.pixelSize: 13; font.weight: Font.Medium
            MouseArea { anchors.fill: parent; anchors.margins: -8; cursorShape: Qt.PointingHandCursor; onClicked: s.shown = !s.shown }
        }
    }
    component Primary: Button {
        id: b
        Layout.preferredWidth: 160
        Layout.preferredHeight: 46
        contentItem: Label { text: b.text; color: "white"; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        background: Rectangle { radius: 10; color: !b.enabled ? "#3a3f4b" : (b.down ? Qt.darker(win.accent, 1.2) : win.accent) }
    }
    component Secondary: Button {
        id: c
        Layout.preferredWidth: 120
        Layout.preferredHeight: 46
        contentItem: Label { text: c.text; color: win.fg; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
        background: Rectangle { radius: 10; color: c.down ? "#2a2e38" : "transparent"; border.color: win.line }
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(560, win.width - 48)
        height: Math.min(content.implicitHeight + 72, win.height - 48)
        radius: 22
        color: Qt.rgba(0.07, 0.075, 0.1, 0.92)
        border.color: Qt.rgba(1, 1, 1, 0.07)

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 36
            spacing: 16

            // Steps
            Row {
                spacing: 8
                Repeater {
                    model: 4
                    Rectangle { width: index === win.step ? 28 : 10; height: 6; radius: 3; color: index <= win.step ? win.accent : win.line; Behavior on width { NumberAnimation { duration: 180 } } }
                }
            }

            // 0. Welcome
            ColumnLayout {
                visible: win.step === 0
                spacing: 14
                Image { source: "file:///usr/share/icons/hicolor/scalable/apps/choutesos.svg"; sourceSize.width: 84; sourceSize.height: 84 }
                Label { text: "Welcome to Choutes Project"; color: win.fg; font.pixelSize: 28; font.weight: Font.Bold }
                Label { text: "A few steps and your computer is ready: your account, the administrator password, and the name of this computer."; color: win.dim; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            }

            // 1. Account
            ColumnLayout {
                visible: win.step === 1
                spacing: 10
                Label { text: "Your account"; color: win.fg; font.pixelSize: 24; font.weight: Font.Bold }
                Label { text: "Your name"; color: win.dim }
                Field {
                    id: fullName
                    placeholderText: "For example Alex Tan"
                    onTextEdited: { if (!userName.edited) userName.text = backend.suggestUsername(text); if (!hostName.edited) hostName.text = (backend.suggestUsername(text) || "choutes") + "-pc" }
                }
                Label { text: "User name"; color: win.dim }
                Field { id: userName; property bool edited: false; placeholderText: "alex"; onTextEdited: edited = true; validator: RegularExpressionValidator { regularExpression: /[a-z_][a-z0-9_-]{0,31}/ } }
                Label { text: "Password"; color: win.dim }
                Secret { id: pass1; placeholderText: "Leave empty to sign in without a password" }
                Secret { id: pass2; placeholderText: "Password again"; visible: pass1.text.length > 0 }
                CheckBox {
                    id: autologin
                    visible: pass1.text.length > 0
                    text: "Sign in automatically"
                    contentItem: Label { text: autologin.text; color: win.fg; leftPadding: autologin.indicator.width + 8; verticalAlignment: Text.AlignVCenter }
                }
            }

            // 2. Administrator
            ColumnLayout {
                visible: win.step === 2
                spacing: 10
                Label { text: "Administrator password"; color: win.fg; font.pixelSize: 24; font.weight: Font.Bold }
                Label { text: "The password of the administrator account (root). It is needed to repair the system; keep it safe."; color: win.dim; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                Secret { id: root1; placeholderText: "Administrator password" }
                Secret { id: root2; placeholderText: "Administrator password again" }
                Label { text: "Computer name"; color: win.dim; Layout.topMargin: 6 }
                Field { id: hostName; property bool edited: false; text: "choutes-pc"; onTextEdited: edited = true }
            }

            // 3. Done
            ColumnLayout {
                visible: win.step === 3
                spacing: 14
                Label { text: "All set, " + (fullName.text.split(" ")[0] || userName.text); color: win.fg; font.pixelSize: 26; font.weight: Font.Bold }
                Label { text: "The computer restarts and checks its system files once. Then your desktop opens."; color: win.dim; wrapMode: Text.WordWrap; Layout.fillWidth: true }
            }

            Label {
                text: win.error
                visible: win.error.length > 0
                color: "#ff9a9a"
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                Secondary { text: "Back"; visible: win.step === 1 || win.step === 2; onClicked: { win.error = ""; win.step-- } }
                Item { Layout.fillWidth: true }
                Primary {
                    text: win.step === 0 ? "Start" : (win.step === 2 ? (win.working ? "Setting up…" : "Finish") : (win.step === 3 ? "Restart" : "Next"))
                    enabled: !win.working
                    onClicked: win.next()
                }
            }
        }
    }

    function next() {
        error = ""
        if (step === 0) { step = 1; fullName.forceActiveFocus(); return }
        if (step === 1) {
            if (fullName.text.trim().length === 0) { error = "Enter your name."; return }
            var e = backend.checkUsername(userName.text)
            if (e) { error = e; return }
            if (pass1.text.length > 0 && pass1.text !== pass2.text) { error = "The two passwords are not the same."; return }
            step = 2; root1.forceActiveFocus(); return
        }
        if (step === 2) {
            if (root1.text.length < 6) { error = "The administrator password needs at least 6 characters."; return }
            if (root1.text !== root2.text) { error = "The two administrator passwords are not the same."; return }
            var h = backend.checkHostname(hostName.text)
            if (h) { error = h; return }
            working = true
            var result = backend.finish(fullName.text.trim(), userName.text, pass1.text, root1.text, hostName.text, autologin.checked)
            working = false
            if (result) { error = result; return }
            step = 3; return
        }
        backend.restart()
    }

    Shortcut { sequences: ["Return", "Enter"]; onActivated: win.next() }

    Component.onCompleted: {
        if (!testMode) { x = 0; y = 0; width = Screen.width; height = Screen.height }
        requestActivate()
    }
}
