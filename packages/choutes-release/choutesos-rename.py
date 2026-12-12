#!/usr/bin/env python3
"""ChoutesOS rename, run at the end of package() on the files of a package: "Choutes Project" becomes
"ChoutesOS" everywhere (titles, labels, messages, descriptions, metadata, authors, copyright lines), except in the
technical identities: the signing key and the commit address.
Every text file is changed (any extension: QML, SVG, CSS, config, scripts, ...);
pictures, binaries, and symbolic links are left alone. Prints what it changed.
choutesos-rename.py PKGDIR"""
import os
import re
import sys
from pathlib import Path

ROOT = Path(sys.argv[1])
TEXT_EXT = {".qml", ".js", ".json", ".desktop", ".conf", ".rc", ".py", ".sh", ".md", ".txt", ".theme", ".colors",
            ".notifyrc", ".service", ".timer", ".path", ".hook", ".jsonc", ".ini", ".xml", ".policy", ".rules", ".html",
            ".fish", ".metainfo", ".profile", ".colorscheme", ".desc", ".qss", ".yaml", ".yml", ""}
# Pack 327 (the owner, 12 Dec 2026): "Choutes Project" is nowhere to be seen; only the technical identities keep it:
# the signing key and the commit address (admin@choutes.com, users.noreply.github.com, "Choutes Project <...>").
KEEP = re.compile(r"Choutes Project <|users\.noreply\.github\.com")
SKIP_DIRS = set()


def is_text(p: Path) -> bool:
    """Pack 329: every text file, whatever its extension (SVG, CSS, patches, rc files, ...): no NUL byte and valid UTF-8."""
    try:
        data = p.read_bytes()
    except OSError:
        return False
    if b"\0" in data[:8192]:
        return False
    try:
        data.decode("utf-8")
    except UnicodeDecodeError:
        return False
    return True


def main():
    changed, total = [], 0
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in SKIP_DIRS]
        for name in filenames:
            p = Path(dirpath) / name
            if p.is_symlink() or not is_text(p):
                continue
            try:
                text = p.read_text(encoding="utf-8")
            except (UnicodeDecodeError, OSError):
                continue
            if "Choutes Project" not in text:
                continue
            out, n = [], 0
            for line in text.splitlines(keepends=True):
                if "Choutes Project" in line and not KEEP.search(line):
                    c = line.count("Choutes Project")
                    line = line.replace("Choutes Project", "ChoutesOS")
                    n += c
                out.append(line)
            if n:
                st = p.stat()
                p.write_text("".join(out), encoding="utf-8")
                os.chmod(p, st.st_mode)
                changed.append((str(p.relative_to(ROOT)), n))
                total += n
    for f, n in changed:
        print(f"ChoutesOS rename: {f} ({n})")
    print(f"ChoutesOS rename: {total} names in {len(changed)} files")


if __name__ == "__main__":
    main()
