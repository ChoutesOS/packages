#!/usr/bin/env python3
"""ChoutesOS's own version of the window frame (owner, pack 337): run in prepare() after choutesos-port.py, on the
ported source tree (GPL; copyright lines kept). The frame of the source project is changed, not replaced:
- caption buttons: a round ChoutesOS chip inside the button (not a full-height square), 38 px wide, 38 px title bar;
- hover in ChoutesOS violet; close in ChoutesOS rose (#F43F5E / #E11D48) instead of the source red;
- glyphs drawn with 1.5x strokes, round caps and joins; Maximize with 3 px corners; 9 px glyphs;
- window corners 12 px (the source: 8); the title centred by default (the source: left).
The same look for the own title bar of Files. Every change must find its text exactly once: the build stops
otherwise (the sources are pinned commits, so this only happens when a pin changes).
choutesos-own-look.py SOURCE-TREE"""
import sys
from pathlib import Path

ROOT = Path(sys.argv[1])
done = 0


def change(rel, pairs):
    global done
    p = ROOT / rel
    if not p.is_file():
        return False
    text = p.read_text(encoding="utf-8")
    for old, new in pairs:
        if new in text and old not in text:
            continue
        if text.count(old) != 1:
            sys.exit(f"choutesos-own-look: {rel}: the text to change is not there exactly once: {old[:80]!r}")
        text = text.replace(old, new, 1)
    p.write_text(text, encoding="utf-8")
    done += 1
    return True


CHIP_DECO = """        // ChoutesOS: a round chip inside the button, not the full button
        const qreal inset(5 * d->unit());
        const QRectF chip(geometry().adjusted(inset, inset, -inset, -inset));
        const qreal chipRadius(qMin(chip.width(), chip.height()) / 2);
        painter->drawRoundedRect(chip, chipRadius, chipRadius);"""
PEN_DECO = """    QPen pen(foreground, stroke * 1.5);
    pen.setCapStyle(Qt::RoundCap);
    pen.setJoinStyle(Qt::RoundJoin);"""

# the window decoration (theme/style/kdecoration after the port)
D = "theme/style/kdecoration" if (ROOT / "theme/style/kdecoration").is_dir() else "style/kdecoration"
change(f"{D}/choutesosdecorationmetrics.h", [
    ("constexpr int TitleBarHeight = 32;", "constexpr int TitleBarHeight = 38;   // ChoutesOS (source: 32)"),
    ("constexpr int ButtonWidth = 46;", "constexpr int ButtonWidth = 38;   // ChoutesOS: round chips (source: 46)"),
    ("constexpr int ButtonHeight = 32;", "constexpr int ButtonHeight = 38;"),
    ("constexpr int CornerRadius = 8;", "constexpr int CornerRadius = 12;   // ChoutesOS (source: 8)"),
    ("constexpr int GlyphSize = 10;", "constexpr int GlyphSize = 9;"),
])
change(f"{D}/choutesosdecorationmetrics.cpp", [
    ("const QColor closeRed(0xE5, 0x33, 0x4F);", "const QColor closeRed(0xF4, 0x3F, 0x5E);   // ChoutesOS rose"),
    ("const QColor closeRedPressed(0xC2, 0x2A, 0x44);", "const QColor closeRedPressed(0xE1, 0x1D, 0x48);"),
    ("    return over(titleBar, ink, alpha);\n}",
     "    // ChoutesOS: the violet of choutes.com\n    Q_UNUSED(ink)\n    Q_UNUSED(alpha)\n"
     "    return over(titleBar, QColor(0x8B, 0x5C, 0xF6), pressed ? 0.30 : (dark ? 0.22 : 0.16));\n}"),
])
change(f"{D}/choutesosbutton.cpp", [
    ("        painter->drawRect(geometry());\n", CHIP_DECO + "\n"),
    ("    QPen pen(foreground, stroke);\n    pen.setCapStyle(Qt::FlatCap);\n    pen.setJoinStyle(Qt::MiterJoin);", PEN_DECO),
    ("const qreal radius(SettingsProvider::self()->windows10() ? 0 : 1.5);", "const qreal radius(SettingsProvider::self()->windows10() ? 0 : 3.0);"),
])
kcfg = f"{D}/choutesossettingsdata.kcfg"
if (ROOT / kcfg).is_file():
    t = (ROOT / kcfg).read_text(encoding="utf-8")
    a = t.index('<entry name="TitleAlignment"')
    b = t.index("</entry>", a)
    block = t[a:b]
    if "<default>AlignLeft</default>" in block:
        (ROOT / kcfg).write_text(t[:a] + block.replace("<default>AlignLeft</default>", "<default>AlignCenter</default>") + t[b:],
                                 encoding="utf-8")
        done += 1

# the own title bar of Files
F = "src/choutesos"
change(f"{F}/titlebar/titlebar.cpp", [
    ("""        } else if (pressed) {
            fill = t.color(TokenSet::fillSubtlePressed);
        } else if (hovered) {
            fill = t.color(TokenSet::fillSubtleHover);
        }""", """        } else if (pressed) {
            fill = QColor(0x8B, 0x5C, 0xF6, 77);   // ChoutesOS violet
        } else if (hovered) {
            fill = QColor(0x8B, 0x5C, 0xF6, 52);
        }"""),
    ("            p.drawRect(rect());\n", """            // ChoutesOS: a round chip inside the button
            const QRectF chip = QRectF(rect()).adjusted(5, 5, -5, -5);
            const qreal r = qMin(chip.width(), chip.height()) / 2;
            p.drawRoundedRect(chip, r, r);
"""),
    ("        QPen pen(ink, stroke);\n        pen.setCapStyle(Qt::FlatCap);\n        pen.setJoinStyle(Qt::MiterJoin);",
     "        QPen pen(ink, stroke * 1.5);\n        pen.setCapStyle(Qt::RoundCap);\n        pen.setJoinStyle(Qt::RoundJoin);"),
    ("            const qreal radius = 1.5;", "            const qreal radius = 3.0;"),
])
change(f"{F}/titlebar/tabwidth.h", [
    ("constexpr int captionWidth = 46;", "constexpr int captionWidth = 38;   // ChoutesOS round chips (source: 46)"),
    ("constexpr int captionGlyph = 10;", "constexpr int captionGlyph = 9;"),
])
change(f"{F}/ui/tokentable.h", [
    ("CHOUTESOS_TOKEN(captionClose, 0xffe5334f, 0xffe5334f)", "CHOUTESOS_TOKEN(captionClose, 0xfff43f5e, 0xfff43f5e)"),
    ("CHOUTESOS_TOKEN(captionClosePressed, 0xffc22a44, 0xffc22a44)", "CHOUTESOS_TOKEN(captionClosePressed, 0xffe11d48, 0xffe11d48)"),
])
print(f"ChoutesOS own look: {done} files changed")
if done == 0:
    sys.exit("choutesos-own-look: nothing to change in this tree")
