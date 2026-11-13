// Settings of Choutes Project.
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Window

ApplicationWindow {
    id: win
    width: 1040
    height: 700
    minimumWidth: 820
    minimumHeight: 560
    visible: true
    title: "Settings"

    readonly property bool dark: backend.values.theme !== "light"
    readonly property var accents: ({ blue: "#3d7eff", teal: "#14a6a0", green: "#2fa35a", orange: "#e8792b",
                                      red: "#e0474c", pink: "#d9468f", purple: "#7c5cf0", graphite: "#7a8394" })
    readonly property color accent: accents[backend.values.accent] || "#3d7eff"
    readonly property color bg: dark ? "#16181d" : "#f3f4f6"
    readonly property color side: dark ? "#1b1e24" : "#e9ebef"
    readonly property color card: dark ? "#1f2229" : "#ffffff"
    readonly property color line: dark ? "#2c3039" : "#dcdfe4"
    readonly property color fg: dark ? "#eceef3" : "#1b1d22"
    readonly property color dim: dark ? "#9aa1ad" : "#5f6672"
    property int page: startPage
    property var info: ({})

    color: bg
    font.family: "Inter"
    font.pixelSize: 14

    readonly property var pages: [
        { title: "Appearance", text: "Theme, colours, and layout", tint: "#3d7eff", mark: "A" },
        { title: "Wallpaper", text: "Pictures for the desktop", tint: "#14a6a0", mark: "W" },
        { title: "Display", text: "Resolution and refresh rate", tint: "#e8792b", mark: "D" },
        { title: "Devices", text: "Sound, network, Bluetooth, printers", tint: "#2fa35a", mark: "N" },
        { title: "System Update", text: "Updates of the system", tint: "#d9468f", mark: "U" },
        { title: "About", text: "This computer", tint: "#7a8394", mark: "i" }
    ]

    component Card: Rectangle {
        default property alias body: inner.data
        Layout.fillWidth: true
        implicitHeight: inner.implicitHeight + 36
        radius: 14
        color: win.card
        border.color: win.line
        ColumnLayout { id: inner; anchors.fill: parent; anchors.margins: 18; spacing: 12 }
    }
    component Heading: Label { color: win.fg; font.pixelSize: 15; font.weight: Font.DemiBold }
    component Note: Label { color: win.dim; wrapMode: Text.WordWrap; Layout.fillWidth: true }
    component Action: Button {
        id: b
        property bool primary: false
        contentItem: Label {
            text: b.text; color: b.primary ? "white" : win.fg; font.weight: Font.Medium
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            implicitWidth: 120; implicitHeight: 38; radius: 10
            color: b.primary ? (b.down ? Qt.darker(win.accent, 1.15) : win.accent)
                             : (b.down ? win.line : (b.hovered ? Qt.lighter(win.card, win.dark ? 1.25 : 0.96) : win.card))
            border.color: b.primary ? "transparent" : win.line
        }
    }
    component Choice: Rectangle {
        id: c
        property string label
        property bool selected: false
        property alias preview: previewSlot.data
        signal picked()
        Layout.preferredWidth: 180
        Layout.preferredHeight: 150
        radius: 14
        color: win.card
        border.color: selected ? win.accent : win.line
        border.width: selected ? 2 : 1
        Item { id: previewSlot; anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 12; height: 92 }
        Label { anchors.bottom: parent.bottom; anchors.bottomMargin: 12; anchors.horizontalCenter: parent.horizontalCenter; text: c.label; color: win.fg; font.weight: c.selected ? Font.DemiBold : Font.Normal }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: c.picked() }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillHeight: true
            Layout.preferredWidth: 260
            color: win.side
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 14
                spacing: 4
                Label { text: "Settings"; color: win.fg; font.pixelSize: 22; font.weight: Font.Bold; Layout.margins: 8; Layout.bottomMargin: 14 }
                Repeater {
                    model: win.pages
                    delegate: Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 54
                        radius: 10
                        color: win.page === index ? (win.dark ? "#262a33" : "#ffffff") : (ma.containsMouse ? (win.dark ? "#20232a" : "#f1f2f5") : "transparent")
                        RowLayout {
                            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10; spacing: 12
                            Rectangle {
                                width: 32; height: 32; radius: 9; color: modelData.tint
                                Label { anchors.centerIn: parent; text: modelData.mark; color: "white"; font.weight: Font.Bold; font.pixelSize: 15 }
                            }
                            ColumnLayout {
                                spacing: 0; Layout.fillWidth: true
                                Label { text: modelData.title; color: win.fg; font.weight: Font.Medium }
                                Label { text: modelData.text; color: win.dim; font.pixelSize: 12; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                        }
                        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.page = index }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }

        ScrollView {
            id: scroller
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: scroller.availableWidth
                spacing: 16
                Item { implicitHeight: 12 }
                Label {
                    Layout.leftMargin: 32
                    text: win.pages[win.page].title; color: win.fg; font.pixelSize: 26; font.weight: Font.Bold
                }

                // ----- Appearance
                ColumnLayout {
                    visible: win.page === 0
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 16
                    Card {
                        Heading { text: "Theme" }
                        RowLayout {
                            spacing: 14
                            Repeater {
                                model: [{ id: "dark", label: "Dark" }, { id: "light", label: "Light" }]
                                delegate: Choice {
                                    label: modelData.label
                                    selected: backend.values.theme === modelData.id
                                    onPicked: backend.set("theme", modelData.id)
                                    preview: Rectangle {
                                        anchors.fill: parent; radius: 8
                                        color: modelData.id === "dark" ? "#16181d" : "#f3f4f6"
                                        border.color: win.line
                                        Rectangle { x: 14; y: 14; width: parent.width * 0.55; height: 46; radius: 6; color: modelData.id === "dark" ? "#262a33" : "#ffffff" }
                                        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 14; radius: 4; color: modelData.id === "dark" ? "#0f1014" : "#e2e4e8" }
                                        Rectangle { x: 20; y: 22; width: 26; height: 6; radius: 3; color: win.accent }
                                    }
                                }
                            }
                        }
                    }
                    Card {
                        Heading { text: "Accent colour" }
                        Flow {
                            Layout.fillWidth: true; spacing: 12
                            Repeater {
                                model: ["blue", "teal", "green", "orange", "red", "pink", "purple", "graphite"]
                                delegate: Rectangle {
                                    width: 38; height: 38; radius: 19; color: win.accents[modelData]
                                    border.color: win.fg; border.width: backend.values.accent === modelData ? 3 : 0
                                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.set("accent", modelData) }
                                    ToolTip.visible: hov.hovered; ToolTip.text: modelData.charAt(0).toUpperCase() + modelData.slice(1)
                                    HoverHandler { id: hov }
                                }
                            }
                        }
                    }
                    Card {
                        Heading { text: "Layout" }
                        Note { text: "Where the menu, the open windows, and the clock are." }
                        Flow {
                            Layout.fillWidth: true; spacing: 14
                            Repeater {
                                model: [{ id: "windows11", label: "Centred bar" }, { id: "windows10", label: "Classic bar" },
                                        { id: "macos", label: "Top bar and dock" }, { id: "cosmic", label: "Clock bar and dock" }]
                                delegate: Choice {
                                    label: modelData.label
                                    selected: backend.values.layout === modelData.id
                                    onPicked: backend.set("layout", modelData.id)
                                    preview: Rectangle {
                                        anchors.fill: parent; radius: 8; color: win.dark ? "#2a2f3a" : "#dfe3ea"
                                        Rectangle { visible: modelData.id === "macos" || modelData.id === "cosmic"; width: parent.width; height: 10; radius: 3; color: win.dark ? "#111318" : "#ffffff" }
                                        Rectangle { visible: modelData.id === "cosmic"; anchors.horizontalCenter: parent.horizontalCenter; y: 3; width: 22; height: 4; radius: 2; color: win.accent }
                                        Rectangle {
                                            anchors.bottom: parent.bottom; anchors.bottomMargin: modelData.id.indexOf("windows") === 0 ? 0 : 6
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            width: modelData.id.indexOf("windows") === 0 ? parent.width : parent.width * 0.55
                                            height: 14; radius: modelData.id.indexOf("windows") === 0 ? 3 : 7
                                            color: win.dark ? "#111318" : "#ffffff"
                                            Row {
                                                anchors.verticalCenter: parent.verticalCenter
                                                x: modelData.id === "windows10" ? 4 : (parent.width - width) / 2
                                                spacing: 3
                                                Repeater { model: 5; Rectangle { width: 8; height: 8; radius: 2; color: index === 0 ? win.accent : win.dim } }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Card {
                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 2
                                Heading { text: "Animations" }
                                Note { text: "Windows open and close with a short animation. Turn off on slow computers." }
                            }
                            Switch {
                                checked: backend.values.animations !== "false"
                                onToggled: backend.set("animations", checked ? "true" : "false")
                            }
                        }
                        RowLayout {
                            Layout.fillWidth: true
                            ColumnLayout {
                                Layout.fillWidth: true; spacing: 2
                                Heading { text: "Text size" }
                                Note { text: "The size of the text of the desktop and the applications." }
                            }
                            SpinBox {
                                from: 8; to: 16
                                value: parseInt(backend.values.font_size || "10")
                                onValueModified: backend.set("font_size", String(value))
                            }
                        }
                    }
                }

                // ----- Wallpaper
                ColumnLayout {
                    visible: win.page === 1
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 16
                    Note { text: "Pictures for the " + (win.dark ? "dark" : "light") + " theme. Every picture has a dark and a light version." }
                    GridLayout {
                        Layout.fillWidth: true
                        columns: Math.max(2, Math.floor((scroller.availableWidth - 64) / 230))
                        columnSpacing: 14; rowSpacing: 14
                        Repeater {
                            model: win.page === 1 ? backend.wallpapers(backend.values.theme) : []
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: width * 9 / 16
                                radius: 12; clip: true; color: win.card
                                border.color: backend.values.wallpaper === modelData ? win.accent : win.line
                                border.width: backend.values.wallpaper === modelData ? 3 : 1
                                Image {
                                    anchors.fill: parent; anchors.margins: 3
                                    source: "file://" + modelData
                                    sourceSize.width: 400
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectCrop
                                }
                                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: backend.set("wallpaper", modelData) }
                            }
                        }
                    }
                }

                // ----- Display
                ColumnLayout {
                    visible: win.page === 2
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 16
                    Repeater {
                        model: backend.screens
                        delegate: Card {
                            id: screenCard
                            property var screen: modelData
                            property var sizes: screen.modes.map(function (m) { return m.size })
                            property int sizeIndex: Math.max(0, screen.modes.findIndex(function (m) { return m.current }))
                            Heading { text: screen.name + (screen.primary ? "  ·  main screen" : "") }
                            Note { text: screen.active ? ("Now " + screen.size + " at " + Math.round(parseFloat(screen.rate)) + " Hz") : "Turned off" }
                            RowLayout {
                                spacing: 12
                                ComboBox { id: sizeBox; model: screenCard.sizes; currentIndex: screenCard.sizeIndex; Layout.preferredWidth: 200 }
                                ComboBox {
                                    id: rateBox
                                    Layout.preferredWidth: 140
                                    model: screen.modes.length ? screen.modes[sizeBox.currentIndex].rates.map(function (r) { return Math.round(parseFloat(r)) + " Hz" }) : []
                                }
                                Action {
                                    text: "Apply"; primary: true
                                    onClicked: {
                                        var mode = screen.modes[sizeBox.currentIndex]
                                        var rate = mode.rates[Math.max(0, rateBox.currentIndex)]
                                        var error = backend.applyScreen(screen.name, mode.size, rate)
                                        if (error) { displayError.text = error } else { keep.name = screen.name; keep.size = mode.size; keep.rate = rate; keep.prevSize = screen.size || ""; keep.prevRate = screen.rate || ""; keep.open() }
                                    }
                                }
                            }
                            Note { text: "Is the right resolution missing (for example with a VGA adapter)? Add it here." }
                            RowLayout {
                                spacing: 8
                                SpinBox { id: w; from: 640; to: 7680; stepSize: 8; value: 1920; editable: true }
                                Label { text: "×"; color: win.fg }
                                SpinBox { id: h; from: 480; to: 4320; stepSize: 8; value: 1080; editable: true }
                                SpinBox { id: hz; from: 30; to: 240; value: 60; editable: true }
                                Label { text: "Hz"; color: win.dim }
                                Action { text: "Add"; onClicked: displayError.text = backend.addMode(screen.name, w.value, h.value, hz.value) || "Added and saved." }
                            }
                        }
                    }
                    Note { id: displayError; text: ""; color: "#e0474c"; visible: text.length > 0 }
                    Action { text: "Look again"; onClicked: backend.refreshScreens() }
                }

                // ----- Devices
                ColumnLayout {
                    visible: win.page === 3
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 12
                    Repeater {
                        model: [
                            { title: "Sound", text: "Speakers, headphones, and microphones", cmd: "pavucontrol" },
                            { title: "Network", text: "Wi-Fi, cable, and VPN connections", cmd: "nm-connection-editor" },
                            { title: "Bluetooth", text: "Headphones, mice, keyboards, and controllers", cmd: "blueman-manager" },
                            { title: "Printers", text: "Add and manage printers", cmd: "system-config-printer" },
                            { title: "Drivers", text: "Drivers for graphics, Wi-Fi, and other devices", cmd: "choutesos-driver-manager" },
                            { title: "Disks", text: "Disks, partitions, and USB drives", cmd: "gnome-disks" }
                        ]
                        delegate: Card {
                            RowLayout {
                                Layout.fillWidth: true
                                ColumnLayout { Layout.fillWidth: true; spacing: 2; Heading { text: modelData.title } Note { text: modelData.text } }
                                Action { text: "Open"; onClicked: if (!backend.launch(modelData.cmd)) devNote.text = modelData.title + " is not installed." }
                            }
                        }
                    }
                    Note { id: devNote; text: "" }
                }

                // ----- System Update
                ColumnLayout {
                    visible: win.page === 4
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 16
                    Card {
                        Heading { text: (win.info.name || "Choutes Project") + " " + (win.info.version || "") }
                        Note { text: "Updates of the system are tested before they are released. Light updates install at once; updates of the kernel and the system install at a restart, which you choose: now or later." }
                        RowLayout {
                            spacing: 12
                            Action { text: "Check for updates"; primary: true; onClicked: backend.launch("choutesos-store --app update") }
                            Action { text: "Applications"; onClicked: backend.launch("choutesos-store") }
                        }
                    }
                }

                // ----- About
                ColumnLayout {
                    visible: win.page === 5
                    Layout.leftMargin: 32; Layout.rightMargin: 32; Layout.fillWidth: true; spacing: 16
                    Card {
                        RowLayout {
                            spacing: 18
                            Image { source: "file:///usr/share/icons/hicolor/scalable/apps/choutesos.svg"; sourceSize.width: 72; sourceSize.height: 72 }
                            ColumnLayout {
                                spacing: 2
                                Label { text: win.info.name || "Choutes Project"; color: win.fg; font.pixelSize: 22; font.weight: Font.Bold }
                                Label { text: "Version " + (win.info.version || ""); color: win.dim }
                            }
                        }
                    }
                    Card {
                        GridLayout {
                            columns: 2; columnSpacing: 28; rowSpacing: 10
                            Repeater {
                                model: [
                                    ["Computer", win.info.model || win.info.hostname || ""],
                                    ["Processor", win.info.cpu || ""],
                                    ["Memory", win.info.memory ? backend.size(win.info.memory) : ""],
                                    ["Graphics", win.info.graphics ? win.info.graphics.join("\n") : ""],
                                    ["Disk", win.info.disk_total ? backend.size(win.info.disk_free) + " free of " + backend.size(win.info.disk_total) : ""],
                                    ["Kernel", win.info.kernel || ""],
                                    ["Display server", win.info.session || ""]
                                ]
                                delegate: Item {
                                    Layout.columnSpan: 2; Layout.fillWidth: true
                                    implicitHeight: row.implicitHeight
                                    RowLayout {
                                        id: row; width: parent.width; spacing: 28
                                        Label { text: modelData[0]; color: win.dim; Layout.preferredWidth: 130 }
                                        Label { text: modelData[1]; color: win.fg; wrapMode: Text.WordWrap; Layout.fillWidth: true }
                                    }
                                }
                            }
                        }
                    }
                }
                Item { implicitHeight: 24 }
            }
        }
    }

    Dialog {
        id: keep
        property string name
        property string size
        property string rate
        property string prevSize
        property string prevRate
        property int left: 15
        anchors.centerIn: parent
        modal: true
        title: "Keep this resolution?"
        onOpened: { left = 15; countdown.start() }
        onClosed: countdown.stop()
        Label { text: "The screen goes back to the earlier resolution in " + keep.left + " seconds." }
        footer: DialogButtonBox {
            Button { text: "Keep"; DialogButtonBox.buttonRole: DialogButtonBox.AcceptRole }
            Button { text: "Go back"; DialogButtonBox.buttonRole: DialogButtonBox.RejectRole }
        }
        onAccepted: backend.keepScreen(name, size, rate)
        onRejected: { if (prevSize) backend.applyScreen(name, prevSize, prevRate); backend.refreshScreens() }
        Timer { id: countdown; interval: 1000; repeat: true; onTriggered: { keep.left--; if (keep.left <= 0) keep.reject() } }
    }

    Component.onCompleted: info = backend.about()
}
