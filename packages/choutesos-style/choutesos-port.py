#!/usr/bin/env python3
"""ChoutesOS port of an app of the Raye Linux project (GPL): run in prepare() of the package on the source tree.
Every name of the code, the files and the folders becomes ChoutesOS: raye -> choutesos, Raye -> ChoutesOS,
RAYE -> CHOUTESOS; "Raye Linux" -> "ChoutesOS"; the web site and the GitHub address -> choutes.com and ChoutesOS.
Kept as they are (the licences ask for it): copyright lines and SPDX copyright tags, the names of the authors, the
licence texts (LICENSE, COPYING, LICENSES/). The Breeze/Dolphin credits of KDE are not touched either.
choutesos-port.py SOURCE-TREE"""
import os
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1])
KEEP_LINE = re.compile(r"copyright|SPDX-FileCopyrightText|SPDX-FileContributor|techoraye|\(c\)\s*20", re.I)
SKIP_FILES = re.compile(r"^(LICENSE|LICENCE|COPYING)(\..*)?$", re.I)
SKIP_DIRS = {".git", "LICENSES"}
WORDS = [
    (re.compile(r"https?://(www\.)?rayelinux\.com"), "https://choutes.com"),
    (re.compile(r"rayelinux\.com"), "choutes.com"),
    (re.compile(r"https?://discord\.gg/rayelinux"), "https://choutes.com"),
    (re.compile(r"github\.com/Raye-Linux"), "github.com/ChoutesOS"),
    (re.compile(r"Raye-Linux"), "ChoutesOS"),
    (re.compile(r"Raye Linux"), "ChoutesOS"),
    (re.compile(r"RAYE"), "CHOUTESOS"),
    (re.compile(r"Raye"), "ChoutesOS"),
    (re.compile(r"raye"), "choutesos"),
]


def rename_text(text):
    out = []
    for line in text.splitlines(keepends=True):
        if KEEP_LINE.search(line):
            out.append(line)
            continue
        for rx, new in WORDS:
            line = rx.sub(new, line)
        out.append(line)
    return "".join(out)


def new_name(name):
    for rx, new in WORDS[-3:]:
        name = rx.sub(new, name)
    return name


changed = renamed = 0
for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for name in filenames:
        p = Path(dirpath) / name
        if p.is_symlink() or SKIP_FILES.match(name):
            continue
        data = p.read_bytes()
        if data[:2] == b"\x1f\x8b":
            # gzip (an .svgz icon): its text is renamed and it is compressed again without the old file name in the header
            import gzip
            try:
                inner = gzip.decompress(data).decode("utf-8")
            except (OSError, EOFError, UnicodeDecodeError):
                continue
            new = rename_text(inner)
            if new != inner or re.search(rb"raye", data[:64], re.I):
                mode = p.stat().st_mode
                p.write_bytes(gzip.compress(new.encode("utf-8"), mtime=0))
                os.chmod(p, mode)
                changed += 1
            continue
        if b"\0" in data[:8192]:
            continue
        try:
            text = data.decode("utf-8")
        except UnicodeDecodeError:
            continue
        new = rename_text(text)
        if new != text:
            mode = p.stat().st_mode
            p.write_text(new, encoding="utf-8")
            os.chmod(p, mode)
            changed += 1
# files and folders, the deepest first
for dirpath, dirnames, filenames in sorted(os.walk(ROOT), key=lambda w: -w[0].count(os.sep)):
    if any(part in SKIP_DIRS for part in Path(dirpath).relative_to(ROOT).parts):
        continue
    for name in filenames + dirnames:
        if name in SKIP_DIRS:
            continue
        nn = new_name(name)
        if nn != name:
            os.rename(Path(dirpath) / name, Path(dirpath) / nn)
            renamed += 1
left = []
for dirpath, dirnames, filenames in os.walk(ROOT):
    dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
    for name in filenames:
        p = Path(dirpath) / name
        if p.is_symlink() or SKIP_FILES.match(name):
            continue
        try:
            for line in p.read_text(encoding="utf-8").splitlines():
                if re.search("raye", line, re.I) and not KEEP_LINE.search(line):
                    left.append(f"{p.relative_to(ROOT)}: {line.strip()[:100]}")
        except (UnicodeDecodeError, OSError):
            pass
print(f"ChoutesOS port: {changed} files changed, {renamed} files or folders renamed, {len(left)} lines left")
for line in left[:20]:
    print(f"  left: {line}")
