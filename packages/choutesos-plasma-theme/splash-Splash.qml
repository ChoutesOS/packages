/*
    ChoutesOS login splash, shown while Plasma starts: the ChoutesOS mark with a soft purple
    light and a five-dot spinner below it, the same as the boot splash. ChoutesOS Light uses
    the light variant (light background, purple mark). Sizes follow the screen height, so it
    looks the same on every resolution.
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

    readonly property int markSize: Math.round(height * 0.13)
    readonly property color dotColor: light ? "#2c283c" : "#eceaf4"

    Item {
        id: content
        anchors.fill: parent
        opacity: 0

        Image {
            id: glow
            anchors.centerIn: logo
            width: Math.round(root.markSize * 3.2)
            height: width
            source: root.light ? "images/glow-light.png" : "images/glow-dark.png"
            sourceSize.width: 512
            sourceSize.height: 512
            smooth: true
        }

        Image {
            id: logo
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -Math.round(root.height * 0.04)
            width: root.markSize
            height: width
            source: root.light ? "images/logo-light.png" : "images/logo.png"
            sourceSize.width: 512
            sourceSize.height: 512
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
        }

        // Five dots that turn one after the other.
        Item {
            id: spinner
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: logo.bottom
            anchors.topMargin: Math.round(root.height * 0.075)
            width: Math.max(28, Math.round(root.height * 0.05))
            height: width

            Repeater {
                model: 5
                Item {
                    id: orbit
                    required property int index
                    anchors.fill: parent

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: Math.round(parent.height * 0.1 - height / 2)
                        width: Math.max(3, Math.round(parent.width * 0.13))
                        height: width
                        radius: width / 2
                        color: root.dotColor
                        opacity: 1 - orbit.index * 0.12
                    }

                    SequentialAnimation on rotation {
                        loops: Animation.Infinite
                        running: content.visible
                        PauseAnimation { duration: orbit.index * 100 }
                        NumberAnimation { from: 0; to: 360; duration: 1450; easing.type: Easing.InOutCubic }
                        PauseAnimation { duration: 550 - orbit.index * 100 }
                    }
                }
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
