/*
    Button in the ChoutesOS style, shared by Driver Manager, Software Update, and About.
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

    implicitWidth: Math.max(96, row.implicitWidth + 32)
    implicitHeight: 38
    width: implicitWidth
    height: implicitHeight
    radius: 9
    opacity: active ? 1 : 0.45
    color: !active ? "#232030"
         : area.pressed ? (primary ? "#4A12C0" : "#3A2A66")
         : area.containsMouse ? (primary ? "#6A2AF0" : "#2E2A3D")
         : (primary ? "#5B18E5" : "#232030")
    border.width: primary ? 0 : 1
    border.color: area.containsMouse && active ? "#9660F8" : "#3E3954"
    Behavior on color { ColorAnimation { duration: 120 } }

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
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.label
            color: "#FFFFFF"
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: btn.primary ? Font.DemiBold : Font.Normal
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
