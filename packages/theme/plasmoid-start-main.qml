/*
    ChoutesOS Menu (pack 326, the owner's design). On the left island of the taskbar: the ChoutesOS logo (no text) and
    the search box "Search apps, files, settings". The logo opens the Menu: the category rail (Pinned, All apps, Games,
    Work, Recent, System), the local account with the power button, the pinned apps (drag to reorder), the recent
    files and the search field at the bottom. The search box opens the Menu ready to type. Every list comes from
    Plasma's own launcher models (the same as Kickoff): installed apps, pinned apps, recent files, power actions.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: start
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

    // "pinned", "all", "games", "work", "recent", "system"; the search shows while text is typed
    property string page: "pinned"
    property string query: ""
    property bool searchFirst: false
    // Pack 339: commands of the right-click menu and the power menu.
    P5Support.DataSource {
        id: shell
        engine: "executable"
        connectedSources: []
        onNewData: (source, data) => disconnectSource(source)
        function run(command) { connectSource(command) }
    }
    function run(command) { start.expanded = false; shell.run(command); }
    // B18/B36: right-click on the ChoutesOS logo: the ChoutesOS menu (the generic Plasma entries are hidden for
    // locked panels, pack 338).
    Plasmoid.contextualActions: [
        PlasmaCore.Action { text: i18n("Settings"); icon.name: "configure"; onTriggered: start.run("choutesos-settings") },
        PlasmaCore.Action { text: i18n("Task Manager"); icon.name: "choutesos-task-manager"; onTriggered: start.run("choutesos-taskmanager") },
        PlasmaCore.Action { text: i18n("Files"); icon.name: "choutesos-files"; onTriggered: start.run("dolphin") },
        PlasmaCore.Action { text: i18n("Terminal"); icon.name: "choutesos-terminal"; onTriggered: start.run("konsole") },
        PlasmaCore.Action { text: i18n("Lock"); icon.name: "system-lock-screen"; onTriggered: start.run("loginctl lock-session") },
        PlasmaCore.Action { text: i18n("Sign out"); icon.name: "system-log-out"; onTriggered: start.run("/usr/lib/choutes/transition logout") },
        PlasmaCore.Action { text: i18n("Restart"); icon.name: "system-reboot"; onTriggered: start.run("/usr/lib/choutes/transition reboot") },
        PlasmaCore.Action { text: i18n("Shut down"); icon.name: "system-shutdown"; onTriggered: start.run("/usr/lib/choutes/transition shutdown") }
    ]

    Plasmoid.icon: "choutesos"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    activationTogglesExpanded: true
    toolTipMainText: i18n("Menu")
    toolTipSubText: ""

    onExpandedChanged: {
        if (!expanded) {
            start.query = "";
            start.page = "pinned";
            start.searchFirst = false;
        }
    }
    function openMenu(withSearch) {
        start.searchFirst = withSearch;
        start.page = "pinned";
        start.expanded = true;
    }
    function remember(text) {
        var t = String(text || "").trim();
        if (t.length < 2)
            return;
        var list = (Plasmoid.configuration.recentSearches || []).filter(function (s) { return s !== t; });
        list.unshift(t);
        Plasmoid.configuration.recentSearches = list.slice(0, 5);
    }

    // ---- Plasma's launcher models (as in Kickoff) ---------------------------------------------------------------
    property Kicker.RootModel rootModel: Kicker.RootModel {
        autoPopulate: false
        appletInterface: start
        flat: true
        sorted: true
        showSeparators: false
        showAllApps: true
        showAllAppsCategorized: false
        showTopLevelItems: false
        showRecentApps: false
        showRecentDocs: false
        showPowerSession: false
        showFavoritesPlaceholder: false
        Component.onCompleted: {
            favoritesModel.initForClient("org.kde.plasma.kickoff.favorites.instance-" + Plasmoid.id);
            if (!Plasmoid.configuration.favoritesPortedToKAstats) {
                if (favoritesModel.count < 1)
                    favoritesModel.portOldFavorites(Plasmoid.configuration.favorites);
                Plasmoid.configuration.favoritesPortedToKAstats = true;
            }
            rootModel.refresh();
        }
    }
    property Kicker.RunnerModel runnerModel: Kicker.RunnerModel {
        query: start.query
        appletInterface: start
        mergeResults: true
        favoritesModel: start.rootModel.favoritesModel
    }
    property Kicker.RecentUsageModel recentModel: Kicker.RecentUsageModel {
        favoritesModel: start.rootModel.favoritesModel
    }
    property Kicker.RecentUsageModel recentDocsModel: Kicker.RecentUsageModel {
        shownItems: Kicker.RecentUsageModel.OnlyDocs
        favoritesModel: start.rootModel.favoritesModel
    }
    property Kicker.SystemModel systemModel: Kicker.SystemModel {
        favoritesModel: start.rootModel.favoritesModel
    }

    // ---- On the taskbar: the logo and the search box ----------------------------------------------------------
    compactRepresentation: Item {
        id: compact
        readonly property real boxWidth: Kirigami.Units.gridUnit * 12
        Layout.minimumWidth: button.width + 8 + boxWidth + 4
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Rectangle {
            id: button
            x: 2
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(parent.height - 8, 40)
            height: width
            radius: 12
            color: buttonArea.containsMouse || (start.expanded && !start.searchFirst)
                   ? Qt.rgba(139 / 255, 92 / 255, 246 / 255, 0.28) : Qt.rgba(139 / 255, 92 / 255, 246 / 255, 0.16)
            border.width: 1
            border.color: Qt.rgba(139 / 255, 92 / 255, 246 / 255, 0.35)
            Behavior on color { ColorAnimation { duration: 120 } }
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.round(parent.height * 0.62)
                height: width
                source: Qt.resolvedUrl("logo.svg")   // pack 327: the logo comes with the widget
            }
            MouseArea {
                id: buttonArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (start.expanded)
                        start.expanded = false;
                    else
                        start.openMenu(false);
                }
            }
        }
        Rectangle {
            id: box
            anchors.left: button.right
            anchors.leftMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: compact.boxWidth
            height: Math.min(parent.height - 8, 36)
            radius: 12
            color: boxArea.containsMouse ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.06)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.09)
            Kirigami.Icon {
                id: glass
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 15
                height: 15
                source: "search"
                color: Kirigami.Theme.textColor
                isMask: true
                opacity: 0.8
                // B17/B50: the magnifier answers the pointer.
                scale: boxArea.pressed ? 0.86 : boxArea.containsMouse ? 1.14 : 1
                rotation: boxArea.containsMouse ? -12 : 0
                Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack } }
                Behavior on rotation { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
            }
            Text {
                anchors.left: glass.right
                anchors.leftMargin: 9
                anchors.right: parent.right
                anchors.rightMargin: 10
                anchors.verticalCenter: parent.verticalCenter
                text: i18n("Search apps, files, settings")
                elide: Text.ElideRight
                color: Kirigami.Theme.textColor
                opacity: 0.7
                font.pixelSize: 13
            }
            MouseArea {
                id: boxArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (start.expanded && start.searchFirst)
                        start.expanded = false;
                    else
                        start.openMenu(true);
                }
            }
        }
    }

    fullRepresentation: StartPopup {
        startApplet: start
    }
}
