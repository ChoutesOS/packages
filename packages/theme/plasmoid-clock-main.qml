/*
    The clock of the ChoutesOS taskbar (pack 322, ChoutesOS 27 design): the time over the date, and the bell. A click
    opens the panel of the pictures: Notifications (the notifications of Plasma, Clear all, Do not disturb on the
    bell), the calendar of the month (with the day and the month to go back and forth), Today, and the Focus timer:
    Focus turns on Do not disturb for the chosen minutes (Plasma's own setting, so the popups stay away until then).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as Controls
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NotificationManager

PlasmoidItem {
    id: clock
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
    property date now: new Date()
    property int focusMinutes: 30

    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: compactRepresentation
    toolTipMainText: Qt.locale().toString(clock.now, "dddd, d MMMM yyyy")
    toolTipSubText: ""

    readonly property color accent: "#8B5CF6"
    readonly property color text: Kirigami.Theme.textColor
    readonly property color muted: Qt.rgba(text.r, text.g, text.b, 0.62)
    readonly property bool dnd: notificationSettings.notificationsInhibitedUntil > clock.now

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: clock.now = new Date()
    }
    NotificationManager.Settings { id: notificationSettings }
    NotificationManager.Notifications {
        id: notifications
        showExpired: true
        showDismissed: true
        showJobs: false
        groupMode: NotificationManager.Notifications.GroupDisabled
        sortMode: NotificationManager.Notifications.SortByDate
    }
    function setDnd(minutes) {
        var until = new Date();
        if (minutes > 0)
            until.setMinutes(until.getMinutes() + minutes);
        else
            until.setFullYear(until.getFullYear() - 1);
        notificationSettings.notificationsInhibitedUntil = until;
        notificationSettings.save();
    }

    compactRepresentation: Item {
        Layout.minimumWidth: timeColumn.implicitWidth + bell.width + 24
        Layout.preferredWidth: Layout.minimumWidth
        Layout.fillHeight: true
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: 3
            anchors.bottomMargin: 3
            radius: 10
            color: area.containsMouse || clock.expanded ? Qt.rgba(1, 1, 1, 0.10) : "transparent"
        }
        Column {
            id: timeColumn
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            Text {
                anchors.right: parent.right
                text: Qt.locale().toString(clock.now, Qt.locale().timeFormat(Locale.ShortFormat))
                color: clock.text
                font.pixelSize: 12
            }
            Text {
                anchors.right: parent.right
                text: Qt.locale().toString(clock.now, Qt.locale().dateFormat(Locale.ShortFormat))
                color: clock.text
                font.pixelSize: 12
            }
        }
        Item {
            id: bell
            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: 22
            height: 22
            Kirigami.Icon {
                anchors.fill: parent
                source: clock.dnd ? "notifications-disabled" : "notifications"
                color: clock.text
                isMask: true
            }
            Rectangle {
                visible: notifications.unreadNotificationsCount > 0
                anchors.right: parent.right
                anchors.top: parent.top
                width: 8
                height: 8
                radius: 10
                color: clock.accent
            }
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: clock.expanded = !clock.expanded
        }
    }

    fullRepresentation: Item {
        id: panel
        Layout.preferredWidth: Kirigami.Units.gridUnit * 20
        Layout.preferredHeight: notesCard.height + calendarCard.height + 12
        Layout.minimumWidth: Layout.preferredWidth
        Layout.minimumHeight: Layout.preferredHeight
        property date shown: new Date(clock.now.getFullYear(), clock.now.getMonth(), 1)
        property bool showMonth: true

        component Card: Rectangle {
            radius: 8
            color: Qt.rgba(1, 1, 1, 0.04)
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, 0.09)
        }
        component Flat: Rectangle {
            id: flat
            property string iconName: ""
            property string label: ""
            signal clicked()
            width: label !== "" ? flatText.implicitWidth + 20 : 28
            height: 28
            radius: 10
            color: flatArea.containsMouse ? Qt.rgba(1, 1, 1, 0.08) : "transparent"
            Kirigami.Icon {
                visible: flat.iconName !== ""
                anchors.centerIn: parent
                width: 16
                height: 16
                source: flat.iconName
                color: clock.text
                isMask: true
            }
            Text {
                id: flatText
                visible: flat.label !== ""
                anchors.centerIn: parent
                text: flat.label
                color: clock.text
                font.pixelSize: 13
            }
            MouseArea { id: flatArea; anchors.fill: parent; hoverEnabled: true; onClicked: flat.clicked() }
        }

        // ---- Notifications ------------------------------------------------------------------------------------
        Card {
            id: notesCard
            width: parent.width
            height: Math.min(360, 52 + Math.max(36, noteList.contentHeight) + 12)
            Text { x: 14; y: 16; text: i18n("Notifications"); color: clock.text; font.pixelSize: 13; font.weight: Font.DemiBold }
            Row {
                anchors.right: parent.right
                anchors.rightMargin: 8
                y: 10
                spacing: 4
                Flat {
                    visible: noteList.count > 0
                    label: i18n("Clear all")
                    onClicked: notifications.clear(NotificationManager.Notifications.ClearExpired)
                }
                Flat {
                    iconName: clock.dnd ? "notifications-disabled" : "notifications"
                    onClicked: clock.setDnd(clock.dnd ? 0 : 60 * 24 * 365)
                }
            }
            Text {
                visible: noteList.count === 0
                anchors.horizontalCenter: parent.horizontalCenter
                y: 56
                text: clock.dnd ? i18n("Do not disturb is on") : i18n("No new notifications")
                color: clock.muted
                font.pixelSize: 12
            }
            ListView {
                id: noteList
                x: 8
                y: 48
                width: parent.width - 16
                height: parent.height - y - 8
                clip: true
                spacing: 6
                model: notifications
                delegate: Rectangle {
                    id: note
                    required property int index
                    required property var model
                    width: noteList.width
                    height: noteColumn.implicitHeight + 20
                    radius: 12
                    color: Qt.rgba(1, 1, 1, 0.05)
                    Column {
                        id: noteColumn
                        x: 10
                        y: 10
                        width: parent.width - 20
                        spacing: 4
                        Row {
                            width: parent.width
                            spacing: 8
                            Kirigami.Icon { width: 16; height: 16; source: note.model.applicationIconName || "dialog-information" }
                            Text {
                                width: parent.width - 16 - 8 - when.width - 8
                                text: note.model.applicationName || ""
                                elide: Text.ElideRight
                                color: clock.muted
                                font.pixelSize: 11
                            }
                            Text {
                                id: when
                                text: {
                                    var c = note.model.created;
                                    if (!c)
                                        return "";
                                    var mins = Math.round((clock.now - c) / 60000);
                                    return mins < 1 ? i18n("Now") : mins < 60 ? i18n("%1 min ago", mins) : Qt.locale().toString(c, Qt.locale().timeFormat(Locale.ShortFormat));
                                }
                                color: clock.muted
                                font.pixelSize: 11
                            }
                        }
                        Text {
                            width: parent.width
                            text: note.model.summary || ""
                            wrapMode: Text.WordWrap
                            color: clock.text
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: note.model.body || ""
                            textFormat: Text.StyledText
                            wrapMode: Text.WordWrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                            color: clock.muted
                            font.pixelSize: 12
                        }
                    }
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.MiddleButton
                        onClicked: notifications.close(notifications.index(note.index, 0))
                    }
                }
            }
        }

        // ---- Calendar, Today, Focus ------------------------------------------------------------------------------
        Card {
            id: calendarCard
            y: notesCard.height + 12
            width: parent.width
            height: dayRow.height + (panel.showMonth ? monthBlock.height : 0) + todayBlock.height + focusRow.height
            Item {
                id: dayRow
                width: parent.width
                height: 46
                Text { x: 14; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale().toString(clock.now, "dddd, d MMMM"); color: clock.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    Flat { iconName: "clock"; onClicked: { panel.shown = new Date(clock.now.getFullYear(), clock.now.getMonth(), 1); } }
                    Flat { iconName: panel.showMonth ? "arrow-down" : "arrow-up"; onClicked: panel.showMonth = !panel.showMonth }
                }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.08) }
            }
            Column {
                id: monthBlock
                visible: panel.showMonth
                y: dayRow.height
                width: parent.width
                Item {
                    width: parent.width
                    height: 40
                    Text { x: 14; anchors.verticalCenter: parent.verticalCenter; text: Qt.locale().toString(panel.shown, "MMMM yyyy"); color: clock.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        Flat { iconName: "arrow-up"; onClicked: panel.shown = new Date(panel.shown.getFullYear(), panel.shown.getMonth() - 1, 1) }
                        Flat { iconName: "arrow-down"; onClicked: panel.shown = new Date(panel.shown.getFullYear(), panel.shown.getMonth() + 1, 1) }
                    }
                }
                Grid {
                    id: month
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: 7
                    readonly property int first: Qt.locale().firstDayOfWeek % 7          // 0 = Sunday
                    readonly property int lead: (panel.shown.getDay() - first + 7) % 7
                    readonly property real cell: Math.floor((panel.width - 24) / 7)
                    Repeater {
                        model: 7
                        Text {
                            required property int index
                            width: month.cell
                            height: 26
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            text: Qt.locale().dayName((month.first + index) % 7, Locale.ShortFormat).substring(0, 2)
                            color: clock.text
                            font.pixelSize: 11
                        }
                    }
                    Repeater {
                        model: 42
                        Item {
                            required property int index
                            readonly property date day: new Date(panel.shown.getFullYear(), panel.shown.getMonth(), 1 + index - month.lead)
                            readonly property bool inMonth: day.getMonth() === panel.shown.getMonth()
                            readonly property bool today: day.toDateString() === clock.now.toDateString()
                            width: month.cell
                            height: 30
                            Rectangle {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: 14
                                color: parent.today ? clock.accent : "transparent"
                            }
                            Text {
                                anchors.centerIn: parent
                                text: parent.day.getDate()
                                color: parent.today ? "#FFFFFF" : (parent.inMonth ? clock.text : clock.muted)
                                opacity: parent.inMonth ? 1 : 0.55
                                font.pixelSize: 12
                            }
                        }
                    }
                }
                Item { width: 1; height: 8 }
                Rectangle { width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.08) }
            }
            Item {
                id: todayBlock
                y: dayRow.height + (panel.showMonth ? monthBlock.height : 0)
                width: parent.width
                height: 84
                Text { x: 14; y: 12; text: i18n("Today"); color: clock.text; font.pixelSize: 13; font.weight: Font.DemiBold }
                Text { x: 14; y: 44; text: i18n("No events"); color: clock.muted; font.pixelSize: 12 }
                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: Qt.rgba(1, 1, 1, 0.08) }
            }
            Item {
                id: focusRow
                y: todayBlock.y + todayBlock.height
                width: parent.width
                height: 52
                Row {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6
                    Flat { label: "−"; onClicked: clock.focusMinutes = Math.max(5, clock.focusMinutes - 5) }
                    Text {
                        width: 70
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: i18n("%1 mins", clock.focusMinutes)
                        color: clock.text
                        font.pixelSize: 13
                    }
                    Flat { label: "+"; onClicked: clock.focusMinutes = Math.min(240, clock.focusMinutes + 5) }
                }
                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    width: focusText.implicitWidth + 28
                    height: 32
                    radius: 10
                    color: focusArea.containsMouse ? "#7C3AED" : clock.accent
                    Text {
                        id: focusText
                        anchors.centerIn: parent
                        text: clock.dnd ? i18n("End focus") : i18n("Focus")
                        color: "#FFFFFF"
                        font.pixelSize: 13
                    }
                    MouseArea {
                        id: focusArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: clock.setDnd(clock.dnd ? 0 : clock.focusMinutes)
                    }
                }
            }
        }
    }
}
