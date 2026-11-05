/*
    Button of the ChoutesOS applications. Follows the light or dark colours of the system
    (context property "theme"). Primary buttons use the ChoutesOS purple.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: btn
    property string label
    property string iconName
    property bool primary: false
    property bool active: true
    signal activated()

    implicitWidth: Math.max(88, row.implicitWidth + 32)
    implicitHeight: 38
    width: implicitWidth
    height: implicitHeight
    radius: 10
    opacity: active ? 1 : 0.45
    scale: area.pressed ? 0.97 : 1
    color: btn.primary
           ? (area.pressed ? theme.c.accentPressed : area.containsMouse ? theme.c.accentHover : theme.c.accent)
           : (area.pressed ? theme.c.btnPressed : area.containsMouse ? theme.c.btnHover : theme.c.btnBg)
    border.width: btn.primary ? 0 : 1
    border.color: area.containsMouse && btn.active ? theme.c.borderStrong : theme.c.btnBorder

    Behavior on color { ColorAnimation { duration: 140 } }
    Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }
    Behavior on opacity { NumberAnimation { duration: 160 } }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Kirigami.Icon {
            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            source: btn.iconName
            visible: btn.iconName !== ""
            isMask: btn.primary
            color: theme.c.onAccent
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.label
            color: btn.primary ? theme.c.onAccent : theme.c.text
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: btn.primary ? Font.DemiBold : Font.Medium
        }
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: btn.active
        cursorShape: Qt.PointingHandCursor
        onClicked: btn.activated()
    }
}
