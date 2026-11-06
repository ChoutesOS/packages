/*
    ChoutesOS login splash, shown while Plasma starts: the horizontal ChoutesOS logo with a
    soft purple light, and below it the ChoutesOS orbit (a light that travels around a thin
    ring), the same as the boot splash. ChoutesOS Light uses the light variant. Sizes follow
    the screen height, so it looks the same on every resolution.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Rectangle {
    id: root
    // ChoutesOS Light: true (set when the package is built)
    readonly property bool light: false

    // Set by ksplashqml: 1 to 6 while the session starts.
    property int stage

    color: light ? "#f5f4f9" : "#0b0a12"

    readonly property int logoWidth: Math.min(Math.round(height * 0.40), Math.round(width * 0.8))
    property int frame: 0

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            anchors.centerIn: logo
            width: Math.round(root.logoWidth * 1.5)
            height: width
            source: root.light ? "images/glow-light.png" : "images/glow-dark.png"
            sourceSize.width: 512
            sourceSize.height: 512
            smooth: true
        }

        Image {
            id: logo
            anchors.horizontalCenter: parent.horizontalCenter
            y: Math.round(root.height * 0.45 - height / 2)
            width: root.logoWidth
            height: Math.round(width / 4)
            source: root.light ? "images/logo-light.png" : "images/logo.png"
            sourceSize.width: 1024
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        // The orbit: 72 pictures, one turn in 2.4 seconds.
        Image {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: Math.round(root.height * 0.07)
            width: Math.round(root.height * 240 / 1080)
            height: Math.round(width * 72 / 240)
            source: (root.light ? "images/light/orbit-" : "images/dark/orbit-")
                    + (root.frame < 10 ? "0" : "") + root.frame + ".png"
            smooth: true
        }
    }

    NumberAnimation on frame {
        from: 0
        to: 71
        duration: 2400
        loops: Animation.Infinite
        running: true
    }

    OpacityAnimator {
        target: content
        from: 0
        to: 1
        duration: 400
        easing.type: Easing.OutQuad
        running: true
    }
}
