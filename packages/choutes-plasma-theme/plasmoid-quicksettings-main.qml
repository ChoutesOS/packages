/*
    Quick Settings of the ChoutesOS taskbar (pack 322, ChoutesOS 27 design). On the taskbar: the network and volume
    icons. A click opens the tiles of the pictures, each one doing something real:
      Network (Ethernet or Wi-Fi): networking on or off (NetworkManager, nmcli); the arrow opens the network settings.
      Night light: KWin's own Night Light shortcut.   Accessibility: Settings > Accessibility.
      Project: the screen layout chooser of KScreen (Meta+P).   Do not disturb: Plasma's own setting.
    Below: the volume of the speakers (PipeWire through pactl) and, on a laptop, the screen brightness (PowerDevil).
    At the bottom: Personalization and Settings.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support
import org.kde.notificationmanager as NotificationManager

PlasmoidItem {
    id: qs
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: i18n("Quick Settings")
    toolTipSubText: qs.netText + (qs.volume >= 0 ? "  ·  " + i18n("Volume %1%", qs.volume) : "")

    readonly property color accent: "#8B5CF6"
    readonly property color text: Kirigami.Theme.textColor
    property int volume: -1
    property bool muted: false
    property string netKind: ""          // ethernet, wifi or ""
    property bool netOn: true
    property string netText: ""
    property int brightness: -1
    property int brightnessMax: 0
    property bool nightLight: false
    property int battery: -1            // percent; -1: no battery (a desktop PC)
    property bool charging: false
    property date now: new Date()
    readonly property bool dnd: notificationSettings.notificationsInhibitedUntil > qs.now

    NotificationManager.Settings { id: notificationSettings }

    // Commands, and their answers.
    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => {
            var out = String(data.stdout || "");
            if (source.indexOf("get-sink-volume") >= 0) {
                var m = out.match(/(\d+)%/);
                if (m)
                    qs.volume = parseInt(m[1]);
            } else if (source.indexOf("get-sink-mute") >= 0) {
                qs.muted = out.indexOf("yes") >= 0;
            } else if (source.indexOf("nmcli -t") >= 0) {
                var lines = out.trim().split("\n");
                qs.netKind = "";
                qs.netText = i18n("Not connected");
                for (var i = 0; i < lines.length; i++) {
                    var f = lines[i].split(":");
                    if (f.length >= 3 && f[2] === "connected" && (f[1] === "ethernet" || f[1] === "wifi")) {
                        qs.netKind = f[1];
                        qs.netText = f[1] === "wifi" ? (f[3] || i18n("Wi-Fi")) : i18n("Ethernet");
                        break;
                    }
                }
            } else if (source.indexOf("nmcli networking") === 0 && source.indexOf(" on") < 0 && source.indexOf(" off") < 0) {
                qs.netOn = out.trim() !== "disabled";
            } else if (source.indexOf("power_supply") >= 0) {
                var b = out.trim().split("\n");
                qs.battery = b.length > 0 && b[0] !== "" ? parseInt(b[0]) : -1;
                qs.charging = out.indexOf("Charging") >= 0 || out.indexOf("Full") >= 0;
            } else if (source.indexOf("brightnessMax") >= 0) {
                qs.brightnessMax = parseInt(out.trim()) || 0;
            } else if (source.indexOf(".brightness") >= 0 && source.indexOf("setBrightness") < 0) {
                qs.brightness = parseInt(out.trim());
            }
            disconnectSource(source);
        }
        function run(command) { connectSource(command) }
    }
    readonly property string brightnessCall: "qdbus6 org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement/Actions/BrightnessControl org.kde.Solid.PowerManagement.Actions.BrightnessControl"
    function refresh() {
        shell.run("pactl get-sink-volume @DEFAULT_SINK@");
        shell.run("pactl get-sink-mute @DEFAULT_SINK@");
        shell.run("nmcli -t -f DEVICE,TYPE,STATE,CONNECTION device");
        shell.run("nmcli networking");
        shell.run(qs.brightnessCall + ".brightnessMax");
        shell.run(qs.brightnessCall + ".brightness");
        shell.run("cat /sys/class/power_supply/BAT*/capacity /sys/class/power_supply/BAT*/status 2>/dev/null");
    }
    Timer {
        interval: 5000
        repeat: true
        running: true
        triggeredOnStart: true
        onTriggered: { qs.now = new Date(); qs.refresh(); }
    }
    function act(command) {
        shell.run(command);
        refreshSoon.restart();
    }
    Timer { id: refreshSoon; interval: 700; onTriggered: qs.refresh() }

    readonly property string volumeIcon: qs.muted || qs.volume === 0 ? "audio-volume-muted"
                                         : qs.volume < 34 ? "audio-volume-low" : qs.volume < 67 ? "audio-volume-medium" : "audio-volume-high"
    readonly property string netIcon: !qs.netOn ? "network-offline" : qs.netKind === "wifi" ? "network-wireless"
                                      : qs.netKind === "ethernet" ? "network-wired" : "network-disconnect"

    compactRepresentation: Item {
        Layout.minimumWidth: icons.implicitWidth + 16
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 3
            anchors.bottomMargin: 3
            radius: 10
            color: area.containsMouse || qs.expanded ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
        }
        Row {
            id: icons
            anchors.centerIn: parent
            spacing: 8
            Kirigami.Icon { width: 18; height: 18; source: qs.netIcon; color: qs.text; isMask: true }
            Kirigami.Icon { width: 18; height: 18; source: qs.volumeIcon; color: qs.text; isMask: true; visible: qs.volume >= 0 }
            Kirigami.Icon {
                width: 18
                height: 18
                visible: qs.battery >= 0
                source: "battery-" + (qs.battery >= 90 ? "100" : qs.battery >= 70 ? "080" : qs.battery >= 50 ? "060" : qs.battery >= 30 ? "040" : qs.battery >= 10 ? "020" : "000") + (qs.charging ? "-charging" : "")
                color: qs.text
                isMask: true
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: qs.expanded = !qs.expanded
            onWheel: (wheel) => {
                if (qs.volume < 0)
                    return;
                qs.act("pactl set-sink-volume @DEFAULT_SINK@ " + (wheel.angleDelta.y > 0 ? "+5%" : "-5%"));
            }
        }
    }

    fullRepresentation: Item {
        id: panel
        Layout.preferredWidth: Kirigami.Units.gridUnit * 18
        Layout.preferredHeight: column.implicitHeight + footer.height + 24
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight

        component Tile: Column {
            id: tile
            property string iconName
            property string label
            property bool on: false
            property bool split: false
            signal toggled()
            signal more()
            spacing: 6
            width: (panel.width - 24 - 2 * 8) / 3
            Rectangle {
                width: parent.width
                height: 34
                radius: 10
                color: tile.on ? (tileArea.containsMouse ? "#7C3AED" : qs.accent) : (tileArea.containsMouse ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(1, 1, 1, 0.08))
                Kirigami.Icon {
                    anchors.centerIn: parent
                    anchors.horizontalCenterOffset: tile.split ? -10 : 0
                    width: 16
                    height: 16
                    source: tile.iconName
                    color: tile.on ? "#FFFFFF" : qs.text
                    isMask: true
                }
                MouseArea { id: tileArea; anchors.fill: parent; anchors.rightMargin: tile.split ? 28 : 0; hoverEnabled: true; onClicked: tile.toggled() }
                Rectangle { visible: tile.split; x: parent.width - 28; y: 7; width: 1; height: parent.height - 14; color: Qt.rgba(1, 1, 1, 0.35) }
                Text {
                    visible: tile.split
                    x: parent.width - 20
                    anchors.verticalCenter: parent.verticalCenter
                    text: "›"
                    color: tile.on ? "#FFFFFF" : qs.text
                    font.pixelSize: 16
                    MouseArea { anchors.fill: parent; anchors.margins: -8; onClicked: tile.more() }
                }
            }
            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: tile.label
                elide: Text.ElideRight
                color: qs.text
                font.pixelSize: 11
            }
        }
        component Slider: Item {
            id: sl
            property string iconName
            property int value: 0
            property int maximum: 100
            signal moved(int value)
            width: panel.width - 24
            height: 30
            Kirigami.Icon { id: slIcon; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: sl.iconName; color: qs.text; isMask: true }
            Controls.Slider {
                anchors.left: slIcon.right
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                from: 0
                to: sl.maximum
                stepSize: 1
                value: sl.value
                onMoved: sl.moved(Math.round(value))
            }
        }

        Column {
            id: column
            x: 12
            y: 14
            spacing: 14
            Grid {
                columns: 3
                columnSpacing: 8
                rowSpacing: 12
                Tile {
                    iconName: qs.netIcon
                    label: qs.netKind === "wifi" ? i18n("Wi-Fi") : i18n("Ethernet")
                    on: qs.netOn && qs.netKind !== ""
                    split: true
                    onToggled: qs.act("nmcli networking " + (qs.netOn ? "off" : "on"))
                    onMore: { qs.expanded = false; qs.act("choutesos-settings network"); }
                }
                Tile {
                    iconName: "redshift-status-on"
                    label: i18n("Night light")
                    on: qs.nightLight
                    onToggled: {
                        qs.nightLight = !qs.nightLight;
                        qs.act("qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut \"Toggle Night Color\"");
                    }
                }
                Tile {
                    iconName: "preferences-desktop-accessibility"
                    label: i18n("Accessibility")
                    onToggled: { qs.expanded = false; qs.act("choutesos-settings accessibility"); }
                }
                Tile {
                    iconName: "video-display"
                    label: i18n("Project")
                    onToggled: { qs.expanded = false; qs.act("qdbus6 org.kde.kscreen.osdService /org/kde/kscreen/osdService org.kde.kscreen.osdService.showActionSelector"); }
                }
                Tile {
                    iconName: qs.dnd ? "notifications-disabled" : "notifications"
                    label: i18n("Do not disturb")
                    on: qs.dnd
                    onToggled: {
                        var until = new Date();
                        if (qs.dnd)
                            until.setFullYear(until.getFullYear() - 1);
                        else
                            until.setFullYear(until.getFullYear() + 1);
                        notificationSettings.notificationsInhibitedUntil = until;
                        notificationSettings.save();
                        qs.now = new Date();
                    }
                }
            }
            Slider {
                visible: qs.volume >= 0
                iconName: qs.volumeIcon
                value: qs.volume
                maximum: 100
                onMoved: (v) => { qs.volume = v; qs.act("pactl set-sink-volume @DEFAULT_SINK@ " + v + "%"); }
            }
            Slider {
                visible: qs.brightnessMax > 0 && qs.brightness >= 0
                iconName: "brightness-high"
                value: qs.brightness
                maximum: qs.brightnessMax
                onMoved: (v) => { qs.brightness = v; qs.act(qs.brightnessCall + ".setBrightness " + v); }
            }
        }
        Rectangle {
            id: footer
            anchors.bottom: parent.bottom
            width: parent.width
            height: 44
            color: Qt.rgba(0, 0, 0, 0.18)
            Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.08) }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Repeater {
                    model: [{ "icon": "document-edit", "cmd": "choutesos-settings personalization" }, { "icon": "configure", "cmd": "choutesos-settings" }]
                    Rectangle {
                        required property var modelData
                        width: 30
                        height: 30
                        radius: 10
                        color: footArea.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
                        Kirigami.Icon { anchors.centerIn: parent; width: 16; height: 16; source: modelData.icon; color: qs.text; isMask: true }
                        MouseArea { id: footArea; anchors.fill: parent; hoverEnabled: true; onClicked: { qs.expanded = false; qs.act(modelData.cmd); } }
                    }
                }
            }
        }
    }
}
