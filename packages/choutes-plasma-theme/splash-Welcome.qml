/*
    ChoutesOS login splash (B31, B34): shown by Plasma while the session starts. The ChoutesOS mark, "Welcome!" and a
    thin progress line that fills with each start step. Light or dark from the colours of the account.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: root
    // Set by ksplashqml: 1 to 6 while the session starts.
    property int stage
    SystemPalette { id: pal }
    readonly property bool light: pal.window.hslLightness > 0.5
    readonly property real unit: Math.min(width, height) / 1080
    color: light ? "#F5F4F9" : "#0B0A12"

    Item {
        id: content
        anchors.fill: parent
        opacity: 0
        NumberAnimation on opacity { from: 0; to: 1; duration: 420; easing.type: Easing.OutCubic; running: true }

        Image {
            id: mark
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: welcome.top
            anchors.bottomMargin: Math.round(36 * root.unit)
            width: Math.round(120 * root.unit)
            height: width
            sourceSize: Qt.size(width * 2, height * 2)
            source: "file:///usr/share/plasma/plasmoids/org.choutes.start/contents/ui/logo.svg"
            fillMode: Image.PreserveAspectFit
            SequentialAnimation on scale {
                loops: Animation.Infinite
                NumberAnimation { to: 1.04; duration: 1100; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1.0; duration: 1100; easing.type: Easing.InOutSine }
            }
        }
        Text {
            id: welcome
            anchors.centerIn: parent
            anchors.verticalCenterOffset: Math.round(40 * root.unit)
            text: "Welcome!"
            color: root.light ? "#1E1E28" : "#F3F3F7"
            font.family: "Poppins"
            font.pixelSize: Math.round(44 * root.unit)
            font.weight: Font.DemiBold
        }
        Rectangle {
            id: track
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: welcome.bottom
            anchors.topMargin: Math.round(40 * root.unit)
            width: Math.round(260 * root.unit)
            height: Math.max(3, Math.round(4 * root.unit))
            radius: height / 2
            color: root.light ? "#1A1E1E28" : "#26FFFFFF"
            Rectangle {
                height: parent.height
                radius: parent.radius
                width: parent.width * Math.min(1, Math.max(0.08, root.stage / 6))
                color: "#8B5CF6"
                Behavior on width { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
            }
        }
    }
}
