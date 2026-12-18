#!/usr/bin/env python3
"""The monoline glyphs of ChoutesOS Quick Settings (pack 338), in a light (l) and a dark (d) colour: drawn by ChoutesOS,
not taken from an icon theme (theme icons drawn as masks showed solid white squares). Usage: make-qs-glyphs.py OUT"""
import sys
from pathlib import Path

G = {
    "net-wired": '<rect x="9" y="3" width="6" height="5" rx="1"/><rect x="3" y="16" width="6" height="5" rx="1"/><rect x="15" y="16" width="6" height="5" rx="1"/><path d="M12 8v4M6 16v-4h12v4"/>',
    "net-wifi": '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0M8.6 15.9a5 5 0 0 1 6.8 0"/><circle cx="12" cy="19.3" r="1.1" fill="C" stroke="none"/>',
    "net-none": '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0" opacity="0.35"/><circle cx="12" cy="19.3" r="1.1" fill="C" stroke="none"/><path d="M12 11v4.5"/>',
    "net-off": '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0" opacity="0.35"/><path d="M3 3l18 18"/>',
    "vol-mute": '<path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4z"/><path d="M16 9.5l5 5M21 9.5l-5 5"/>',
    "vol-low": '<path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4z"/><path d="M15.5 10a3 3 0 0 1 0 4"/>',
    "vol-mid": '<path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4z"/><path d="M15.5 10a3 3 0 0 1 0 4M18 7.8a6.2 6.2 0 0 1 0 8.4"/>',
    "vol-high": '<path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4z"/><path d="M15.5 10a3 3 0 0 1 0 4M18 7.8a6.2 6.2 0 0 1 0 8.4M20.4 5.6a9.4 9.4 0 0 1 0 12.8"/>',
    "night": '<path d="M19.5 14.5A8 8 0 0 1 9.5 4.5a8 8 0 1 0 10 10z"/>',
    "a11y": '<circle cx="12" cy="4.8" r="1.6"/><path d="M5 8.5l7 1.5 7-1.5M12 10v4.5M12 14.5l-3.5 6M12 14.5l3.5 6"/>',
    "display": '<rect x="3" y="4.5" width="18" height="12" rx="2"/><path d="M9 20h6M12 16.5V20"/>',
    "bell": '<path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 2h-15z"/><path d="M10 20.5a2 2 0 0 0 4 0"/>',
    "bell-off": '<path d="M6 16.5V11a6 6 0 0 1 9.3-5M18 11v5.5l1.5 2h-11"/><path d="M10 20.5a2 2 0 0 0 4 0M3 3l18 18"/>',
    "sun": '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>',
    "edit": '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    "gear": '<circle cx="12" cy="12" r="3"/><path d="M12 2.8v2.4M12 18.8v2.4M2.8 12h2.4M18.8 12h2.4M5.5 5.5l1.7 1.7M16.8 16.8l1.7 1.7M5.5 18.5l1.7-1.7M16.8 7.2l1.7-1.7"/>',
}
COLOURS = {"l": "#F3F3F7", "d": "#1E1E28"}
out = Path(sys.argv[1])
for key, colour in COLOURS.items():
    (out / key).mkdir(parents=True, exist_ok=True)
    for name, body in G.items():
        (out / key / f"{name}.svg").write_text(
            f'<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="{colour}" '
            f'stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round">{body.replace("fill=\"C\"", f"fill=\"{colour}\"")}</svg>\n')
print(f"{len(G) * len(COLOURS)} glyphs")
