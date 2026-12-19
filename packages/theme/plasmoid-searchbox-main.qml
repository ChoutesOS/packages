/*
    The search box of the ChoutesOS taskbar (pack 321, in the ChoutesOS 27 design): a rounded field
    with a magnifier and "Search". A click (or Alt+Space, KRunner's own shortcut) opens KRunner, which finds
    apps, settings, files and more; nothing is searched by this widget itself.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    // VBUG-10: no generic Plasma entries (Configure, Show Alternatives) in the right-click menu of a ChoutesOS widget,
    // also while the panel is unlocked; Plasma shows them again when the lock changes, so hide them every time.
    function hideGenericActions() {
        ["configure", "alternatives"].forEach(name => { const a = Plasmoid.internalAction(name); if (a) a.visible = false; });
    }
    Component.onCompleted: hideGenericActions()
    Connections {
        target: Plasmoid
        function onImmutabilityChanged() { hideGenericActions() }
    }
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    toolTipMainText: i18n("Search")
    toolTipSubText: i18n("Apps, settings and files")

    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function run(command) { connectSource(command) }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 9
        Layout.preferredWidth: Kirigami.Units.gridUnit * 12
        Layout.maximumWidth: Kirigami.Units.gridUnit * 14
        Layout.fillHeight: true

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 2
            anchors.rightMargin: 2
            height: Math.min(parent.height - 10, 32)
            radius: height / 2
            color: area.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(1, 1, 1, 0.08)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.10)
            Kirigami.Icon {
                id: glass
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                source: "search"
                color: Kirigami.Theme.textColor
                isMask: true
            }
            Text {
                anchors.left: glass.right
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: i18n("Search")
                color: Kirigami.Theme.textColor
                opacity: 0.75
                font.pixelSize: 13
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: shell.run("krunner")
        }
    }
}
