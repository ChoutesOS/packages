#!/usr/bin/env python3
"""Makes the pages of ChoutesOS Settings from the windows of the ChoutesOS tools, when the package
is built (so the tools and their pages are always the same code):
  - DriverManager.qml, KernelManager.qml, RestorePoints.qml, Cleaner.qml, SystemHealth.qml and
    WindowsApps.qml become *Page.qml: the same content, in the area of the Settings window instead
    of a window of its own;
  - UpdatesPage.qml: the Updates part of Software (Store.qml) with everything it uses, as the
    System Updates page.
Stops with an error when a window is not as expected, so a changed window is noticed at once.
  make-settings-pages.py SOURCE_DIR DEST_DIR"""
import re
import sys
from pathlib import Path

SRC, DEST = Path(sys.argv[1]), Path(sys.argv[2])
TOOLS = {"DriverManager.qml": "DriverManagerPage.qml", "KernelManager.qml": "KernelManagerPage.qml",
         "RestorePoints.qml": "RestorePointsPage.qml", "Cleaner.qml": "CleanerPage.qml",
         "SystemHealth.qml": "SystemHealthPage.qml", "WindowsApps.qml": "WindowsAppsPage.qml",
         "AndroidApps.qml": "AndroidAppsPage.qml"}
HEAD = re.compile(r"^Window \{\n    id: root\n((?:    (?:width|height|minimumWidth|minimumHeight|visible|color|title): .*\n)+)", re.M)


def fail(text):
    sys.exit(f"make-settings-pages: {text}")


def page_head(header, name):
    color = re.search(r"^    color: (.*)$", header, re.M)
    title = re.search(r"^    title: (.*)$", header, re.M)
    if not color or not title:
        fail(f"{name}: the window has no colour or title")
    return ("Rectangle {\n    id: root\n    anchors.fill: parent\n"
            f"    color: {color.group(1)}\n    property string title: {title.group(1)}\n")


def tool_page(name):
    text = (SRC / name).read_text(encoding="utf-8")
    m = HEAD.search(text)
    if not m:
        fail(f"{name}: the window does not start as expected")
    page = text[:m.start()] + page_head(m.group(1), name) + text[m.end():]
    page = page.replace("import QtQuick.Window\n", "")
    if re.search(r"^Window \{", page, re.M) or "objectName: \"page\"" not in page:
        fail(f"{name}: no scrolling area named page")
    return page


def blocks(lines, first, last):
    """The parts at the top level of the root element between two line numbers (0-based): each
    part ends where the next line with four spaces of indentation starts, outside braces."""
    out, i = [], first
    while i < last:
        line = lines[i]
        if not line.strip() or not line.startswith("    ") or line.startswith("     "):
            i += 1
            continue
        start, depth = i, 0
        while True:
            depth += sum(lines[i].count(c) for c in "{[(") - sum(lines[i].count(c) for c in "}])")
            i += 1
            if i >= last:
                break
            nxt = lines[i]
            # A closing bracket at the same indentation still belongs to this part (the "]" of a list).
            if depth <= 0 and nxt.strip() and not nxt.startswith("     ") and not nxt.strip()[0] in "}])":
                break
        out.append((start, i))
    return out


def updates_page():
    text = (SRC / "Store.qml").read_text(encoding="utf-8")
    m = HEAD.search(text)
    if not m:
        fail("Store.qml: the window does not start as expected")
    lines = text.split("\n")
    root_open = text[:m.end()].count("\n")
    root_close = max(i for i, l in enumerate(lines) if l == "}")
    marker = next((i for i, l in enumerate(lines) if l.strip() == "// Updates of the whole system."), None)
    if marker is None or not lines[marker + 1].strip().startswith("Column {"):
        fail("Store.qml: the Updates part was not found")
    depth, end = 0, None
    for i in range(marker + 1, len(lines)):
        depth += lines[i].count("{") - lines[i].count("}")
        if depth == 0:
            end = i
            break
    indent = len(lines[marker + 1]) - len(lines[marker + 1].lstrip())
    updates = [l[indent - 12:] if l.startswith(" " * (indent - 12)) else l for l in lines[marker + 1:end + 1]]

    keep, dropped_ids = [], set()
    for start, stop in blocks(lines, root_open, root_close):
        part = lines[start:stop]
        head = part[0].strip()
        declaration = re.match(r"(readonly |required |default )?property |function |component |signal |on[A-Z]\w*:", head)
        quiet = re.match(r"(Connections|Timer|Settings) \{", head)
        window_only = head.startswith("onClosing") or re.search(r"root\.(show|hide|raise|requestActivate)\(", "\n".join(part))
        if (declaration or quiet) and not window_only:
            keep.append(part)
        else:
            dropped_ids |= set(re.findall(r"\bid:\s*(\w+)", "\n".join(part)))
    dropped_ids -= set(re.findall(r"\bid:\s*(\w+)", "\n".join(updates)))
    dropped_ids -= set(re.findall(r"\bid:\s*(\w+)", "\n".join("\n".join(p) for p in keep)))
    dropped_ids.discard("flick")    # the page's own scrolling area has the same name
    body = "\n".join("\n".join(p) for p in keep)
    # A part that is kept must not need a part that is left out.
    for name in sorted(dropped_ids):
        for part in keep:
            joined = "\n".join(part)
            if re.search(rf"\b{name}\.\w", joined):
                if part[0].strip().startswith(("Connections", "function", "on")) or "property" in part[0]:
                    keep.remove(part)
                    break
    body = "\n".join("\n".join(p) for p in keep)
    missing = [n for n in dropped_ids if re.search(rf"\b{n}\.\w", body + "\n".join(updates))]
    if missing:
        fail("Store.qml: the Updates part needs " + ", ".join(sorted(missing)))
    body = re.sub(r'^    property string view: .*$', '    property string view: "updates"', body, count=1, flags=re.M)
    # Pack 326: Settings > ChoutesOS Update shows and installs the system update only (the apps are in Software).
    body = re.sub(r'^    property string updateScope: .*$', '    property string updateScope: "system"', body, count=1, flags=re.M)
    if 'property string view: "updates"' not in body:
        fail("Store.qml: no view property")
    imports = text[:m.start()].replace("import QtQuick.Window\n", "")
    return (imports + page_head(m.group(1), "Store.qml").replace('qsTr("Software")', 'qsTr("ChoutesOS Update")') + body + "\n"
            "    Flickable {\n"
            "        id: flick\n"
            "        objectName: \"page\"\n"
            "        anchors.fill: parent\n"
            "        contentHeight: updatesContent.height + 64\n"
            "        clip: true\n"
            "        boundsBehavior: Flickable.StopAtBounds\n"
            "        Controls.ScrollBar.vertical: Controls.ScrollBar { }\n"
            "        Column {\n"
            "            id: updatesContent\n"
            "            x: 40\n"
            "            y: 36\n"
            "            width: Math.min(flick.width - 80, 900)\n"
            "            spacing: 20\n"
            "            Row {\n"
            "                spacing: 16\n"
            "                ChoutesIconTile { glyph: \"download\"; tone: \"accent\"; size: 56 }\n"
            "                Column {\n"
            "                    anchors.verticalCenter: parent.verticalCenter\n"
            "                    spacing: 4\n"
            "                    Text { text: qsTr(\"ChoutesOS Update\"); color: theme.c.text; font.family: \"Poppins\"; font.pixelSize: 28; font.weight: Font.DemiBold }\n"
            "                    Text { text: qsTr(\"ChoutesOS, its kernel, drivers and desktop: checked, signed and installed together. Your apps are updated in Software.\"); color: theme.c.textMuted; font.family: \"Inter\"; font.pixelSize: 14 }\n"
            "                }\n"
            "            }\n"
            + "\n".join(updates) + "\n"
            "        }\n"
            "    }\n"
            "}\n")


def balanced(text):
    """Brackets of the QML outside strings and comments match (a page cut in the wrong place fails here)."""
    stack, i, n = [], 0, len(text)
    pairs = {"}": "{", "]": "[", ")": "("}
    while i < n:
        c = text[i]
        if c in "\"'":
            j = i + 1
            while j < n and text[j] != c:
                j += 2 if text[j] == "\\" else 1
            i = j + 1
            continue
        if text.startswith("//", i):
            i = text.find("\n", i)
            i = n if i < 0 else i
            continue
        if text.startswith("/*", i):
            i = text.find("*/", i + 2)
            i = n if i < 0 else i + 2
            continue
        if c in "{[(":
            stack.append(c)
        elif c in "}])":
            if not stack or stack.pop() != pairs[c]:
                return False
        i += 1
    return not stack


DEST.mkdir(parents=True, exist_ok=True)
for source, target in TOOLS.items():
    (DEST / target).write_text(tool_page(source), encoding="utf-8")
(DEST / "UpdatesPage.qml").write_text(updates_page(), encoding="utf-8")
for page in list(TOOLS.values()) + ["UpdatesPage.qml"]:
    if not balanced((DEST / page).read_text(encoding="utf-8")):
        fail(f"{page}: the brackets do not match")
print("Settings pages: " + ", ".join(list(TOOLS.values()) + ["UpdatesPage.qml"]))
