#!/usr/bin/env python3
"""Generates shell/data/emojis.json from the Unicode data in nixpkgs.

Run in this directory after a new Unicode release:
  python3 emojis.py $(nix build --no-link --print-out-paths \
      nixpkgs#unicode-emoji nixpkgs#cldr-annotations)
"""
import json
import re
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

emoji, cldr = map(Path, sys.argv[1:3])

keywords = {}
for kind in ("annotations", "annotationsDerived"):
    for node in ET.parse(cldr / f"share/unicode/cldr/common/{kind}/en.xml").iter("annotation"):
        if node.get("type") != "tts":
            keywords[node.get("cp")] = [word.strip() for word in node.text.split("|")]

result = []
for line in (emoji / "share/unicode/emoji/emoji-test.txt").read_text().splitlines():
    match = re.match(r"([0-9A-F ]+?)\s*; fully-qualified\s*# (\S+) E[\d.]+ (.+)", line)
    # Skin tone variants would show every person six times.
    if not match or "skin tone" in match[3]:
        continue
    char, name = match[2], match[3]
    words = keywords.get(char.replace("\ufe0f", ""), keywords.get(char, []))
    result.append([char, name, " ".join(word for word in words if word != name)])

Path("shell/data/emojis.json").write_text("[\n" + ",\n".join(json.dumps(e, ensure_ascii=False) for e in result) + "\n]\n")
print(len(result), "emojis")
