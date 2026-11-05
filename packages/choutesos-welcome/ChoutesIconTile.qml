/*
    Rounded square with an icon, used in the headers and cards of the ChoutesOS applications.
    tone: accent, success, warning, or neutral. "spinning" turns the icon while something runs.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick
import org.kde.kirigami as Kirigami

Rectangle {
    id: tile
    property string iconName
    property string fallback: "application-x-executable"
    property string tone: "neutral"
    property int size: 44
    property bool spinning: false

    width: size
    height: size
    radius: Math.round(size * 0.3)
    color: tile.tone === "success" ? theme.c.successSoft
         : tile.tone === "warning" ? theme.c.warningSoft
         : tile.tone === "accent" ? theme.c.accentSoft
         : theme.c.raised
    border.width: 1
    border.color: tile.tone === "accent" ? theme.c.accentSoftBorder : theme.c.border
    Behavior on color { ColorAnimation { duration: 200 } }

    Kirigami.Icon {
        id: icon
        anchors.centerIn: parent
        width: Math.round(tile.size * 0.56)
        height: width
        source: tile.iconName
        fallback: tile.fallback
        RotationAnimator on rotation {
            from: 0
            to: 360
            duration: 1100
            loops: Animation.Infinite
            running: tile.spinning && tile.visible
        }
    }
    onSpinningChanged: if (!spinning) icon.rotation = 0
}
