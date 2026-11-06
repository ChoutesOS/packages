/*
    ChoutesOS lock screen: the ChoutesOS logo at the top left and the version at the top
    right, as on the ChoutesOS login screen. Only pictures and text: it takes no clicks or
    keys. Made from this file by /usr/lib/choutesos/lockscreen-build.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Item {
    id: decor
    enabled: false

    Image {
        x: 32
        y: 28
        height: 30
        fillMode: Image.PreserveAspectFit
        source: "file:///usr/share/choutesos/logo/choutesos-horizontal-white.svg"
        sourceSize.height: 60
        smooth: true
        opacity: 0.95
    }

    Text {
        anchors.right: parent.right
        anchors.rightMargin: 34
        y: 34
        text: "@VERSION@"
        color: "#CDC8DE"
        font.family: "Inter"
        font.pixelSize: 13
        font.weight: Font.Medium
    }
}
