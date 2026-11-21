#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Choutes Project: Plasma Setup in the design of the Choutes Project installer (requirements 5F).
Run by build() of the plasma-setup PKGBUILD on the unpacked source: python3 choutes-restyle.py SRCDIR
  - the card of the steps: the dark purple-night colours of the installer, a thin border, larger;
  - the step heading in Inter, a progress bar of the steps in the Choutes Project purple;
  - Next and Finish are the highlighted (purple) buttons;
  - the first page shows the Choutes Project wallpaper instead of the KDE one.
Every change is made only when its place is found exactly once; it prints what it did.
Running it twice changes nothing. Exits 1 when the card of the steps was not changed."""
import sys
from pathlib import Path

src = Path(sys.argv[1])
done, skipped = [], []


def find(name):
    hits = [p for p in src.rglob(name) if "/src/qml/" in str(p)]
    return hits[0] if len(hits) == 1 else None


def edit(path, label, old, new, marker):
    s = path.read_text(encoding="utf-8")
    if marker in s:
        done.append(label + " (before)")
        return
    if s.count(old) != 1:
        skipped.append(label)
        return
    path.write_text(s.replace(old, new), encoding="utf-8")
    done.append(label)


wizard = find("Wizard.qml")
landing = find("LandingComponent.qml")
if not wizard:
    sys.exit("choutes-restyle: Wizard.qml not found")

edit(wizard, "card colours", """            color: Kirigami.Theme.backgroundColor
            clip: true
""", """            color: "#15131F"
            // Choutes Project: the colours of the installer
            Kirigami.Theme.backgroundColor: "#15131F"
            Kirigami.Theme.alternateBackgroundColor: "#1A1726"
            Kirigami.Theme.textColor: "#EEECF6"
            Kirigami.Theme.disabledTextColor: "#8C86A3"
            Kirigami.Theme.highlightColor: "#7C46F3"
            Kirigami.Theme.highlightedTextColor: "#FFFFFF"
            border.color: "#2E2843"
            border.width: 1
            clip: true
""", "// Choutes Project: the colours of the installer")
edit(wizard, "card size", """            width: Kirigami.Settings.isMobile ? undefined : parent.width * 0.4
            height: Kirigami.Settings.isMobile ? undefined : parent.height * 0.7
""", """            width: Kirigami.Settings.isMobile ? undefined : Math.min(parent.width * 0.92, Math.max(680, parent.width * 0.46))
            height: Kirigami.Settings.isMobile ? undefined : Math.min(parent.height * 0.92, Math.max(560, parent.height * 0.74))
""", "Math.max(680, parent.width * 0.46)")
edit(wizard, "heading", """                    font.pointSize: 18
""", """                    font.pointSize: 18
                    font.family: "Inter"
                    font.weight: Font.DemiBold
                    color: "#FFFFFF"
""", 'font.family: "Inter"')
edit(wizard, "progress bar", """                // bottom footer
""", """                // Choutes Project: the progress of the steps, as in the installer
                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: Kirigami.Units.gridUnit * 2
                    Layout.rightMargin: Kirigami.Units.gridUnit * 2
                    implicitHeight: 4
                    radius: 2
                    color: "#2E2843"
                    Rectangle {
                        width: parent.width * Math.min(1, (root.currentIndex + 1) / Math.max(1, root.stepCount))
                        height: parent.height
                        radius: 2
                        color: "#7C46F3"
                        Behavior on width { NumberAnimation { duration: 250 } }
                    }
                }

                // bottom footer
""", "the progress of the steps, as in the installer")
edit(wizard, "Next button", """                        text: i18nc("@action:button", "Next")
""", """                        text: i18nc("@action:button", "Next")
                        highlighted: true
""", """"Next")
                        highlighted: true""")
edit(wizard, "Finish button", """                        text: i18nc("@action:button", "Finish")
""", """                        text: i18nc("@action:button", "Finish")
                        highlighted: true
""", """"Finish")
                        highlighted: true""")
if landing:
    # Any KDE "Next" wallpaper of the first page becomes the Choutes Project wallpaper (Waves).
    t = landing.read_text(encoding="utf-8")
    if "wallpapers/ChoutesProject-" in t:
        done.append("wallpaper (Choutes Project already)")
    elif "wallpapers/Next/" in t:
        t = t.replace("wallpapers/Next/contents/images_dark/", "wallpapers/ChoutesProject-Waves/contents/images_dark/")
        t = t.replace("wallpapers/Next/contents/images/", "wallpapers/ChoutesProject-Waves/contents/images/")
        t = t.replace('"5120x2880.png"', '"3840x2160.jpg"').replace('"1440x2960.png"', '"1440x2960.jpg"')
        landing.write_text(t, encoding="utf-8")
        done.append("wallpaper")
    else:
        done.append("wallpaper (no KDE wallpaper on the first page)")
else:
    done.append("wallpaper (no first page with a picture)")

for d in done:
    print("choutes-restyle: " + d)
for s in skipped:
    print("choutes-restyle: NOT changed (not found once): " + s)
if "card colours" in skipped:
    sys.exit(1)
