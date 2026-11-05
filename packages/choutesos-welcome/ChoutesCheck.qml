/*
    Check box in the ChoutesOS style.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Item {
    id: check
    property bool checked: false
    property string label
    property bool active: true
    signal toggled(bool value)

    implicitWidth: box.width + 10 + text.implicitWidth
    implicitHeight: Math.max(20, text.implicitHeight)
    opacity: active ? 1 : 0.5

    Rectangle {
        id: box
        anchors.verticalCenter: parent.verticalCenter
        width: 20
        height: 20
        radius: 5
        color: check.checked ? "#5B18E5" : "transparent"
        border.width: check.checked ? 0 : 1.5
        border.color: area.containsMouse ? "#9660F8" : "#5A5370"
        Behavior on color { ColorAnimation { duration: 120 } }
        Canvas {
            anchors.fill: parent
            visible: check.checked
            onVisibleChanged: requestPaint()
            onPaint: {
                var c = getContext("2d");
                c.reset();
                c.strokeStyle = "#FFFFFF";
                c.lineWidth = 2.2;
                c.lineCap = "round";
                c.lineJoin = "round";
                c.beginPath();
                c.moveTo(5, 10.5);
                c.lineTo(8.5, 14);
                c.lineTo(15, 6.5);
                c.stroke();
            }
        }
    }
    Text {
        id: text
        anchors.left: box.right
        anchors.leftMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        text: check.label
        color: "#DCD8EA"
        font.family: "Inter"
        font.pixelSize: 13
    }
    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        enabled: check.active
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            check.checked = !check.checked;
            check.toggled(check.checked);
        }
    }
}
