#!/usr/bin/env python3
"""ChoutesOS rename (directive v12 §40), run at the end of package() on the files of a package:
"Choutes Project" becomes "ChoutesOS" where it names the operating system (titles, labels, messages,
descriptions, metadata), and stays where it names the developer, the maintainer, the copyright holder, the
signing key, a repository, or a web address (§40.4, §40.5).
Only text files are changed (QML, JS, JSON, desktop entries, config, Python, shell, Markdown, plain text);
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
# Lines that name the developer, the owner, or a technical identity keep "Choutes Project".
KEEP = re.compile(r"[Dd]eveloper|admin@choutes\.com|users\.noreply\.github\.com|Copyright|\(c\)|©|[Dd]eveloped (and maintained )?by|"
                  r"[Mm]aintained by|[Mm]aintainer|Packager|github\.com/Choutes-Project|sourceforge\.net/projects/choutes-project|"
                  r"trademark|[Ss]igning key|Choutes Project <|SPDX|License|Licence|LICENSE|Authors|\"Name\": \"Choutes Project\"\s*$")
SKIP_DIRS = {"licenses"}


def is_text(p: Path) -> bool:
    if p.suffix.lower() not in TEXT_EXT:
        return False
    try:
        head = p.read_bytes()[:4096]
    except OSError:
        return False
    if b"\0" in head:
        return False
    if p.suffix == "":
        # files without an extension: only scripts (#!) and config-like text
        return head.startswith(b"#!") or head.startswith(b"[") or head.startswith(b"#")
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
