/*
    Task view of the ChoutesOS taskbar (pack 321, in the ChoutesOS 27 design): one button that opens
    KWin's Overview (every window and every desktop, with a search field), as Meta+W does.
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
    toolTipMainText: i18n("Task view")

    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function run(command) { connectSource(command) }
    }

    fullRepresentation: Item {
        Layout.minimumWidth: height
        Layout.preferredWidth: height
        Layout.fillHeight: true
        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width, parent.height) - 6
            height: width
            radius: 4
            color: area.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
            Kirigami.Icon {
                anchors.centerIn: parent
                width: 20
                height: 20
                source: "view-grid"
                color: Kirigami.Theme.textColor
                isMask: true
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: shell.run("qdbus6 org.kde.kglobalaccel /component/kwin org.kde.kglobalaccel.Component.invokeShortcut Overview")
        }
    }
}
