/*
    Background of the Choutes Project applications, as in the installer: the night colour of the
    window with two soft purple glows (top right and bottom left). Put it first in a window.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import QtQuick.Shapes

Item {
    id: backdrop
    anchors.fill: parent

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: theme.c.heroTop }
            GradientStop { position: 0.42; color: theme.c.bg }
        }
    }
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeWidth: -1
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: backdrop.width * 0.86
                centerY: -backdrop.height * 0.08
                centerRadius: Math.max(backdrop.width, backdrop.height) * 0.62
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.0; color: theme.c.glow }
                GradientStop { position: 1.0; color: theme.c.glowEnd }
            }
            startX: 0; startY: 0
            PathLine { x: backdrop.width; y: 0 }
            PathLine { x: backdrop.width; y: backdrop.height }
            PathLine { x: 0; y: backdrop.height }
            PathLine { x: 0; y: 0 }
        }
        ShapePath {
            strokeWidth: -1
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: backdrop.width * 0.04
                centerY: backdrop.height * 1.05
                centerRadius: Math.max(backdrop.width, backdrop.height) * 0.45
                focalX: centerX
                focalY: centerY
                GradientStop { position: 0.0; color: theme.c.glow }
                GradientStop { position: 1.0; color: theme.c.glowEnd }
            }
            startX: 0; startY: 0
            PathLine { x: backdrop.width; y: 0 }
            PathLine { x: backdrop.width; y: backdrop.height }
            PathLine { x: 0; y: backdrop.height }
            PathLine { x: 0; y: 0 }
        }
    }
}
