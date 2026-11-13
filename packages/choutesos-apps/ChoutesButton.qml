/*
    Button of the Choutes Project applications. Follows the light or dark colours of the system
    (context property "theme"). Primary buttons use the Choutes Project purple. "glyph" names a
    Choutes Project line icon (ChoutesGlyph.qml).
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: btn
    property string label
    property string glyph
    property bool primary: false
    property bool active: true
    property bool compact: false
    signal activated()

    implicitWidth: Math.max(compact ? 64 : 88, row.implicitWidth + (compact ? 24 : 32))
    implicitHeight: compact ? 32 : 38
    width: implicitWidth
    height: implicitHeight
    radius: compact ? 9 : 10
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
        ChoutesGlyph {
            anchors.verticalCenter: parent.verticalCenter
            visible: btn.glyph !== ""
            name: btn.glyph
            size: btn.compact ? 14 : 16
            lineWidth: 2.2
            color: btn.primary ? theme.c.onAccent : theme.c.text
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.label
            color: btn.primary ? theme.c.onAccent : theme.c.text
            font.family: "Inter"
            font.pixelSize: btn.compact ? 12 : 13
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
