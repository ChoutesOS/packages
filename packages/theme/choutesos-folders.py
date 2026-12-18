#!/usr/bin/env python3
"""ChoutesOS folder icons (pack 311, directive v12 §44: an original look, not the macOS-like folders of
WhiteSur). Every coloured folder of the Choutes icon theme (Choutes-purple/places/scalable, the files that
use the ChoutesOS purple) is drawn again here: a folder with a rounded tab, a back plate and a front plate,
and a white line sign for the kind of folder. Only the three purples of the theme are used (#7c46f3,
#9660f8, #b391ff), so the accent-colour folders that are made from these files afterwards keep working.
Links are left as they are. Some line signs follow Lucide icons (ISC License, Copyright (c) Lucide
Contributors).
  choutesos-folders.py PLACES_DIR [--preview OUT_DIR]"""
import sys
from pathlib import Path

SIGNS = [  # (words in the file name, line paths on a 24 x 24 grid)
    (("download",), ["M 12 6 L 12 15", "M 8 11.5 L 12 15.5 L 16 11.5", "M 7 18.5 L 17 18.5"]),
    (("document", "text"), ["M 8 6.5 L 16 6.5", "M 8 10.5 L 16 10.5", "M 8 14.5 L 13 14.5", "M 8 18.5 L 15 18.5"]),
    (("music", "audio", "sound"), ["M 10 17 L 10 7 L 17 5.5 L 17 15", "M 8 19.5 A 2 2 0 1 0 8 15.5 A 2 2 0 1 0 8 19.5 Z",
                                    "M 15 17.5 A 2 2 0 1 0 15 13.5 A 2 2 0 1 0 15 17.5 Z"]),
    (("picture", "image", "photo", "screenshot"), ["M 6.5 7 L 17.5 7 L 17.5 17 L 6.5 17 Z", "M 17.5 14 L 14 10.5 L 7.5 17",
                                                   "M 10 11 A 1.2 1.2 0 1 0 10 8.6 A 1.2 1.2 0 1 0 10 11 Z"]),
    (("video", "movie", "film"), ["M 6 7 L 18 7 L 18 17 L 6 17 Z", "M 10.5 9.8 L 14.5 12 L 10.5 14.2 Z"]),
    (("desktop",), ["M 5.5 6.5 L 18.5 6.5 L 18.5 15 L 5.5 15 Z", "M 9.5 18.5 L 14.5 18.5", "M 12 15 L 12 18.5"]),
    (("home",), ["M 5.5 11.5 L 12 6 L 18.5 11.5", "M 7.5 10 L 7.5 18 L 16.5 18 L 16.5 10", "M 10.5 18 L 10.5 14 L 13.5 14 L 13.5 18"]),
    (("template",), ["M 12 5.5 L 19 9 L 12 12.5 L 5 9 Z", "M 5 12.5 L 12 16 L 19 12.5", "M 5 16 L 12 19.5 L 19 16"]),
    (("public", "share"), ["M 9 11 A 2.5 2.5 0 1 0 9 6 A 2.5 2.5 0 1 0 9 11 Z", "M 4.5 18 A 4.5 4.5 0 0 1 13.5 18",
                           "M 15.5 11 A 2 2 0 1 0 15.5 7 A 2 2 0 1 0 15.5 11 Z", "M 15 14 A 4 4 0 0 1 19.5 18"]),
    (("git", "develop", "code", "project"), ["M 9 8 L 5 12 L 9 16", "M 15 8 L 19 12 L 15 16", "M 13.5 6.5 L 10.5 17.5"]),
    (("game",), ["M 7 9 L 17 9 A 3.5 3.5 0 0 1 17 16 L 7 16 A 3.5 3.5 0 0 1 7 9 Z", "M 8.5 11 L 8.5 14", "M 7 12.5 L 10 12.5",
                 "M 15 12 L 15.01 12", "M 17 13.5 L 17.01 13.5"]),
    (("cloud", "dropbox", "nextcloud", "onedrive", "google"), ["M 8 17 A 3.5 3.5 0 0 1 7.5 10 A 5 5 0 0 1 17 9.5 A 3.8 3.8 0 0 1 16.5 17 Z"]),
    (("remote", "network", "web", "html", "www"), ["M 12 19 A 7 7 0 1 0 12 5 A 7 7 0 1 0 12 19 Z", "M 5 12 L 19 12",
                                                   "M 12 5 A 10 10 0 0 1 12 19 A 10 10 0 0 1 12 5 Z"]),
    (("lock", "private", "vault"), ["M 7.5 11 L 16.5 11 L 16.5 18.5 L 7.5 18.5 Z", "M 9.5 11 L 9.5 8.5 A 2.5 2.5 0 0 1 14.5 8.5 L 14.5 11"]),
    (("favorite", "bookmark", "important"), ["M 12 5.5 L 14 10 L 18.5 10.5 L 15 13.5 L 16 18 L 12 15.7 L 8 18 L 9 13.5 L 5.5 10.5 L 10 10 Z"]),
    (("trash", "recycle"), ["M 6 8 L 18 8", "M 8 8 L 9 19 L 15 19 L 16 8", "M 10 8 L 10 6 L 14 6 L 14 8"]),
    (("book", "library", "reading"), ["M 6 6.5 L 11 6.5 A 1 1 0 0 1 12 7.5 L 12 18.5 A 1.5 1.5 0 0 0 10.5 17 L 6 17 Z",
                                      "M 18 6.5 L 13 6.5 A 1 1 0 0 0 12 7.5 L 12 18.5 A 1.5 1.5 0 0 1 13.5 17 L 18 17 Z"]),
    (("app", "program", "bin", "exec"), ["M 6.5 6.5 L 10.5 6.5 L 10.5 10.5 L 6.5 10.5 Z", "M 13.5 6.5 L 17.5 6.5 L 17.5 10.5 L 13.5 10.5 Z",
                                          "M 6.5 13.5 L 10.5 13.5 L 10.5 17.5 L 6.5 17.5 Z", "M 13.5 13.5 L 17.5 13.5 L 17.5 17.5 L 13.5 17.5 Z"]),
    (("mail", "email"), ["M 5.5 7.5 L 18.5 7.5 L 18.5 16.5 L 5.5 16.5 Z", "M 5.5 8 L 12 12.5 L 18.5 8"]),
    (("recent", "history", "time"), ["M 12 19 A 7 7 0 1 0 12 5 A 7 7 0 1 0 12 19 Z", "M 12 8.5 L 12 12 L 14.5 13.5"]),
    (("print",), ["M 8 9 L 8 5.5 L 16 5.5 L 16 9", "M 6 9 L 18 9 L 18 15 L 6 15 Z", "M 8.5 13 L 15.5 13 L 15.5 18.5 L 8.5 18.5 Z"]),
    (("wine", "windows"), ["M 6 7 L 11.5 6.2 L 11.5 11.5 L 6 11.5 Z", "M 12.5 6 L 18 5.2 L 18 11.5 L 12.5 11.5 Z",
                           "M 6 12.5 L 11.5 12.5 L 11.5 17.8 L 6 17 Z", "M 12.5 12.5 L 18 12.5 L 18 18.8 L 12.5 18 Z"]),
]


def sign_for(name):
    low = name.lower()
    for words, paths in SIGNS:
        if any(w in low for w in words):
            return paths
    return []


def folder(name):
    sign = sign_for(name)
    is_open = "open" in name.lower() or "drag-accept" in name.lower()
    front_top = 22 if is_open else 20
    lines = "\n".join(f'    <path d="{d}"/>' for d in sign)
    glyph = (f'  <g transform="translate(20.6 {front_top + 6}) scale(0.95)" fill="none" stroke="#FFFFFF" stroke-opacity="0.92" '
             f'stroke-width="2" stroke-linecap="round" stroke-linejoin="round">\n{lines}\n  </g>\n') if sign else ""
    front = (f'M 6 {front_top + 3} A 4 4 0 0 1 10 {front_top - 1} L 54 {front_top - 1} A 4 4 0 0 1 58 {front_top + 3} '
             f'L 58 50 A 5 5 0 0 1 53 55 L 11 55 A 5 5 0 0 1 6 50 Z') if not is_open else \
            (f'M 8 {front_top + 2} A 4 4 0 0 1 12 {front_top - 2} L 56 {front_top - 2} A 4 4 0 0 1 59.8 {front_top + 3} '
             f'L 56 50.5 A 5 5 0 0 1 51 55 L 11 55 A 5 5 0 0 1 6 50 Z')
    return f"""<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">
  <!-- ChoutesOS folder ({name}), drawn by Choutes Project. CC-BY-SA-4.0. -->
  <defs>
    <linearGradient id="front" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#b391ff"/>
      <stop offset="1" stop-color="#9660f8"/>
    </linearGradient>
  </defs>
  <path d="M 6 14 A 5 5 0 0 1 11 9 L 23 9 A 4 4 0 0 1 26 10.4 L 29.5 14 L 53 14 A 5 5 0 0 1 58 19 L 58 50 A 5 5 0 0 1 53 55 L 11 55 A 5 5 0 0 1 6 50 Z" fill="#7c46f3"/>
  <rect x="11" y="16" width="42" height="12" rx="2" fill="#FFFFFF" fill-opacity="0.85"/>
  <path d="{front}" fill="url(#front)"/>
  <path d="M 10 {front_top} L 54 {front_top}" stroke="#FFFFFF" stroke-opacity="0.35" stroke-width="1"/>
{glyph}</svg>
"""


def main():
    places = Path(sys.argv[1])
    targets = [f for f in sorted(places.iterdir()) if f.is_file() and not f.is_symlink() and f.suffix == ".svg"
               and "#9660f8" in f.read_text(encoding="utf-8", errors="replace").lower()]
    if len(targets) < 20 and "--preview" not in sys.argv:
        if "--if-any" in sys.argv:
            print(f"ChoutesOS folders: {places} has {len(targets)} purple folders; left as it is")
            return
        sys.exit(f"only {len(targets)} purple folders found")
    out = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else places
    out.mkdir(parents=True, exist_ok=True)
    signed = 0
    for f in targets:
        (out / f.name).write_text(folder(f.stem), encoding="utf-8")
        signed += bool(sign_for(f.stem))
    print(f"ChoutesOS folders: {len(targets)} drawn, {signed} with a sign")


if __name__ == "__main__":
    main()
