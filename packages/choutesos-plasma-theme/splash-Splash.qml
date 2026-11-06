/*
    ChoutesOS login splash, shown while Plasma starts: the horizontal ChoutesOS logo with a
    soft purple light, and below it a thin rounded progress bar that fills smoothly with each
    step of the start, the same as the boot splash. Nothing turns or blinks. ChoutesOS Light
    uses the light variant. Sizes follow the screen height, so it looks the same on every
    resolution.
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

        // Progress: a faint track and a purple fill.
        Rectangle {
            id: track
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: Math.round(root.height * 0.075)
            width: Math.round(root.logoWidth * 0.55)
            height: Math.max(3, Math.round(root.height * 4 / 1080))
            radius: height / 2
            color: root.light ? "#1f1e1b2a" : "#24ffffff"

            Rectangle {
                height: parent.height
                radius: parent.radius
                width: Math.max(height, parent.width * Math.min(1, Math.max(0, root.stage) / 6))
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#7c46f3" }
                    GradientStop { position: 1.0; color: "#c4aaff" }
                }
                Behavior on width { NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
            }
        }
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
