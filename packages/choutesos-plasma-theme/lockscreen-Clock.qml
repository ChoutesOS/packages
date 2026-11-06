/*
    ChoutesOS lock screen clock, the same as the clock of the ChoutesOS login screen: large
    light digits, PG/PTG or AM/PM beside them when Region & Language uses 12 hours, and the
    date below. Made from this file by /usr/lib/choutesos/lockscreen-build.
    SPDX-License-Identifier: GPL-3.0-or-later
*/
import QtQuick

Item {
    id: clock
    // @PLASMA_PROPERTIES@
    property date now: new Date()

    readonly property bool twelveHours: {
        var f = Qt.locale().timeFormat(Locale.ShortFormat).replace(/'[^']*'/g, "");
        return f.indexOf("a") >= 0 || f.indexOf("A") >= 0;
    }
    function timeText(d) {
        var m = d.getMinutes();
        var mm = (m < 10 ? "0" : "") + m;
        if (!clock.twelveHours) {
            var h24 = d.getHours();
            return (h24 < 10 ? "0" : "") + h24 + ":" + mm;
        }
        var h = d.getHours() % 12;
        return (h === 0 ? 12 : h) + ":" + mm;
    }
    function dayPart(d) {
        var text = d.getHours() < 12 ? Qt.locale().amText : Qt.locale().pmText;
        return text !== "" ? text : (d.getHours() < 12 ? "AM" : "PM");
    }

    implicitWidth: column.implicitWidth
    implicitHeight: column.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: clock.now = new Date()
    }

    Column {
        id: column
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 2

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 10
            Text {
                id: digits
                text: clock.timeText(clock.now)
                color: "#FFFFFF"
                font.family: "Inter"
                font.pixelSize: 96
                font.weight: Font.Light
                font.letterSpacing: -2
                renderType: Text.QtRendering
            }
            Text {
                anchors.baseline: digits.baseline
                visible: clock.twelveHours
                text: clock.dayPart(clock.now)
                color: "#CDC8DE"
                font.family: "Inter"
                font.pixelSize: 26
                font.weight: Font.Medium
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.now.toLocaleDateString(Qt.locale(), "dddd, d MMMM yyyy")
            color: "#CDC8DE"
            font.family: "Inter"
            font.pixelSize: 19
        }
    }
}
