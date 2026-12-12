/*
    ChoutesOS Start (pack 322, ChoutesOS 27 design). On the taskbar: the ChoutesOS Start button and the search box
    ("Search" in the Windows 11 style, "Type here to search" in the Windows 10 style). The Start button opens Start:
    Windows 11 style: a search field, Pinned (with All apps), Recommended (the recent files and apps of this user),
    and the user with Settings, Files and Power at the bottom; Windows 10 style: the alphabetical list of all apps
    on the left and the pinned apps as tiles (Productivity, Explore). The search box opens the search: Top apps and
    Recent searches, then the results of KRunner while typing (apps, settings, files). Every list comes from
    Plasma's own launcher models (the same as Kickoff): installed apps, pinned apps, recent files, power actions.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: start

    readonly property bool win10: Plasmoid.configuration.style === "win10"
    // "home" (Pinned/Recommended or the tiles), "all" (All apps), "search"
    property string page: "home"
    property string query: ""

    Plasmoid.icon: "choutesos"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    activationTogglesExpanded: true
    toolTipMainText: i18n("Start")
    toolTipSubText: ""

    onExpandedChanged: {
        if (!expanded) {
            start.query = "";
            start.page = "home";
        }
    }
    function openAt(which) {
        start.page = which;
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
    property Kicker.SystemModel systemModel: Kicker.SystemModel {
        favoritesModel: start.rootModel.favoritesModel
    }

    // ---- On the taskbar --------------------------------------------------------------------------------------
    compactRepresentation: Item {
        id: compact
        readonly property real boxWidth: start.win10 ? Kirigami.Units.gridUnit * 18 : Kirigami.Units.gridUnit * 13
        Layout.minimumWidth: button.width + 6 + boxWidth
        Layout.preferredWidth: Layout.minimumWidth
        Layout.maximumWidth: Layout.minimumWidth
        Layout.fillHeight: true

        Rectangle {
            id: button
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: start.win10 ? parent.height : Math.min(parent.height - 4, 40)
            height: start.win10 ? parent.height : width
            radius: start.win10 ? 0 : 10
            color: buttonArea.containsMouse || (start.expanded && start.page !== "search")
                   ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
            Kirigami.Icon {
                anchors.centerIn: parent
                width: Math.round(parent.height * 0.68)
                height: width
                source: "choutesos"
            }
            MouseArea {
                id: buttonArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (start.expanded && start.page !== "search")
                        start.expanded = false;
                    else
                        start.openAt("home");
                }
            }
        }
        Rectangle {
            id: box
            anchors.left: button.right
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            width: compact.boxWidth
            height: start.win10 ? parent.height : Math.min(parent.height - 8, 32)
            radius: start.win10 ? 0 : height / 2
            color: boxArea.containsMouse ? Qt.rgba(1, 1, 1, 0.13) : Qt.rgba(1, 1, 1, 0.08)
            border.width: start.win10 ? 0 : 1
            border.color: Qt.rgba(1, 1, 1, 0.10)
            Kirigami.Icon {
                id: glass
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                source: "search"
                color: Kirigami.Theme.textColor
                isMask: true
            }
            Text {
                anchors.left: glass.right
                anchors.leftMargin: 9
                anchors.verticalCenter: parent.verticalCenter
                text: start.win10 ? i18n("Type here to search") : i18n("Search")
                color: Kirigami.Theme.textColor
                opacity: 0.75
                font.pixelSize: 13
            }
            MouseArea {
                id: boxArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (start.expanded && start.page === "search")
                        start.expanded = false;
                    else
                        start.openAt("search");
                }
            }
        }
    }

    fullRepresentation: StartPopup {
        startApplet: start
    }
}
