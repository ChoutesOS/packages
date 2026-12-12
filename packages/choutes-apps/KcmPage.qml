/*
    A KDE settings module inside ChoutesOS Settings (pack 324): the path ("System › Display") with Back, the module
    itself (loaded by org.choutes.kcmhost into this window, as in KDE's System Settings, with its own pages), and at
    the bottom Defaults, Reset and Apply when the module has changes to save. Leaving with changes asks first.
    The few modules that still use QtWidgets cannot live in a QML window: they get a card with "Open".
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Controls as Controls
import org.kde.kirigami as Kirigami
import org.choutes.kcmhost

Rectangle {
    id: page
    color: theme.c.bg
    property string module: ""
    property string title: ""
    property string icon: ""
    property string categoryTitle: ""
    property bool asking: false
    signal closed()

    function leave() {
        if (view.depth > 1) {
            view.back();
            return;
        }
        if (view.needsSave) {
            page.asking = true;
            return;
        }
        page.closed();
    }

    // ---- the path ----------------------------------------------------------------------------------------------
    Item {
        id: head
        anchors.left: parent.left
        anchors.right: parent.right
        height: 74
        Row {
            x: 28
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 32
                height: 32
                radius: 10
                color: backArea.containsMouse ? theme.c.surfaceHover : "transparent"
                Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: "go-previous"; color: theme.c.text; isMask: true }
                MouseArea { id: backArea; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: page.leave() }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: page.categoryTitle + "  ›"
                color: theme.c.textMuted
                font.family: "Poppins"
                font.pixelSize: 24
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: page.leave() }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: page.title !== "" ? page.title : view.title
                color: theme.c.text
                font.family: "Poppins"
                font.pixelSize: 24
                font.weight: Font.DemiBold
            }
        }
        Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: theme.c.divider }
    }

    // ---- the module ---------------------------------------------------------------------------------------------
    KcmView {
        id: view
        anchors.top: head.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bar.visible ? bar.top : parent.bottom
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        visible: status === "ready"
        module: page.module
    }

    // Modules that cannot be shown here, or are missing.
    Rectangle {
        visible: view.status !== "ready" && view.status !== ""
        anchors.centerIn: view
        width: Math.min(parent.width - 80, 520)
        height: noteColumn.implicitHeight + 48
        radius: 16
        color: theme.c.surface
        border.width: 1
        border.color: theme.c.border
        Column {
            id: noteColumn
            x: 24
            y: 24
            width: parent.width - 48
            spacing: 12
            Kirigami.Icon { width: 40; height: 40; source: page.icon !== "" ? page.icon : "preferences-system" }
            Text {
                width: parent.width
                text: view.status === "widgets" ? qsTr("%1 opens in its own window").arg(page.title)
                    : view.status === "missing" ? qsTr("%1 is not installed").arg(page.title)
                    : qsTr("%1 could not be shown").arg(page.title)
                wrapMode: Text.WordWrap
                color: theme.c.text
                font.family: "Poppins"
                font.pixelSize: 18
                font.weight: Font.DemiBold
            }
            Text {
                width: parent.width
                text: view.status === "widgets" ? qsTr("This KDE settings module is made with an older toolkit that cannot be placed inside Settings.")
                    : (view.errorText || "")
                wrapMode: Text.WordWrap
                color: theme.c.textMuted
                font.family: "Inter"
                font.pixelSize: 13
            }
            ChoutesButton {
                visible: view.status === "widgets" || view.status === "error"
                primary: true
                label: qsTr("Open")
                onActivated: backend.openModule(page.module)
            }
        }
    }

    // ---- Defaults, Reset, Apply --------------------------------------------------------------------------------
    Rectangle {
        id: bar
        visible: view.status === "ready" && (view.hasApply || view.hasDefaults)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        height: 64
        color: theme.c.sidebar
        Rectangle { width: parent.width; height: 1; color: theme.c.divider }
        Row {
            x: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            ChoutesButton {
                visible: view.hasDefaults
                label: qsTr("Defaults")
                active: !view.representsDefaults
                onActivated: view.defaults()
            }
        }
        Row {
            anchors.right: parent.right
            anchors.rightMargin: 24
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8
            ChoutesButton {
                visible: view.hasApply
                label: qsTr("Reset")
                active: view.needsSave
                onActivated: view.load()
            }
            ChoutesButton {
                visible: view.hasApply
                primary: true
                label: qsTr("Apply")
                active: view.needsSave
                onActivated: view.save()
            }
        }
    }

    // ---- changes not applied ------------------------------------------------------------------------------------
    Rectangle {
        visible: page.asking
        anchors.fill: parent
        color: "#99000000"
        MouseArea { anchors.fill: parent }
        Rectangle {
            anchors.centerIn: parent
            width: 440
            height: askColumn.implicitHeight + 48
            radius: 16
            color: theme.c.surface
            border.width: 1
            border.color: theme.c.borderStrong
            Column {
                id: askColumn
                x: 24
                y: 24
                width: parent.width - 48
                spacing: 18
                Text {
                    width: parent.width
                    text: qsTr("Apply the changes of %1?").arg(page.title)
                    wrapMode: Text.WordWrap
                    color: theme.c.text
                    font.family: "Poppins"
                    font.pixelSize: 18
                    font.weight: Font.DemiBold
                }
                Row {
                    anchors.right: parent.right
                    spacing: 8
                    ChoutesButton { label: qsTr("Cancel"); onActivated: page.asking = false }
                    ChoutesButton { label: qsTr("Discard"); onActivated: { page.asking = false; view.load(); page.closed(); } }
                    ChoutesButton { primary: true; label: qsTr("Apply"); onActivated: { page.asking = false; view.save(); page.closed(); } }
                }
            }
        }
    }
}
