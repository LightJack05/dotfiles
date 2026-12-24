#!/usr/bin/env python3
"""Generate us_custom.keylayout (macOS) from the same definition as the xkb
layout in root/usr/share/xkeyboard-config-2/symbols/us_custom.

Base: xkb us(intl) -> us(altgr-intl) -> us_custom overrides. On macOS the
xkb AltGr level (3/4) lives on Option / Shift+Option.

Regenerate with:  python3 keyboard-layout/generate.py > keyboard-layout/us_custom.keylayout
"""
import unicodedata
from xml.sax.saxutils import quoteattr

# --- keysym name -> character ------------------------------------------------
SYM = {
    "grave": "`", "asciitilde": "~", "exclam": "!", "at": "@", "numbersign": "#",
    "dollar": "$", "percent": "%", "asciicircum": "^", "ampersand": "&",
    "asterisk": "*", "parenleft": "(", "parenright": ")", "minus": "-",
    "underscore": "_", "equal": "=", "plus": "+", "bracketleft": "[",
    "braceleft": "{", "bracketright": "]", "braceright": "}", "semicolon": ";",
    "colon": ":", "apostrophe": "'", "quotedbl": '"', "comma": ",", "less": "<",
    "period": ".", "greater": ">", "slash": "/", "question": "?",
    "backslash": "\\", "bar": "|",
    "exclamdown": "¡", "onesuperior": "¹", "twosuperior": "²", "threesuperior": "³",
    "currency": "¤", "sterling": "£", "EuroSign": "€", "onequarter": "¼",
    "onehalf": "½", "threequarters": "¾", "leftsinglequotemark": "‘",
    "rightsinglequotemark": "’", "yen": "¥", "multiply": "×", "division": "÷",
    "adiaeresis": "ä", "Adiaeresis": "Ä", "aring": "å", "Aring": "Å",
    "eacute": "é", "Eacute": "É", "registered": "®", "trademark": "™",
    "thorn": "þ", "THORN": "Þ", "udiaeresis": "ü", "Udiaeresis": "Ü",
    "uacute": "ú", "Uacute": "Ú", "iacute": "í", "Iacute": "Í", "oacute": "ó",
    "Oacute": "Ó", "odiaeresis": "ö", "Odiaeresis": "Ö", "guillemotleft": "«",
    "leftdoublequotemark": "“", "guillemotright": "»", "rightdoublequotemark": "”",
    "aacute": "á", "Aacute": "Á", "ssharp": "ß", "section": "§", "eth": "ð",
    "ETH": "Ð", "ediaeresis": "ë", "Ediaeresis": "Ë", "idiaeresis": "ï",
    "Idiaeresis": "Ï", "oe": "œ", "OE": "Œ", "oslash": "ø", "Oslash": "Ø",
    "paragraph": "¶", "degree": "°", "ae": "æ", "AE": "Æ",
    "periodcentered": "·", "copyright": "©", "cent": "¢", "ntilde": "ñ",
    "Ntilde": "Ñ", "mu": "µ", "plusminus": "±", "ccedilla": "ç",
    "Ccedilla": "Ç", "questiondown": "¿", "notsign": "¬", "brokenbar": "¦",
    "U1E9E": "ẞ",
}

# dead key -> (combining mark or None, terminator char shown on space/no match)
DEAD = {
    "dead_grave": ("̀", "`"), "dead_acute": ("́", "´"),
    "dead_circumflex": ("̂", "^"), "dead_tilde": ("̃", "~"),
    "dead_macron": ("̄", "¯"), "dead_breve": ("̆", "˘"),
    "dead_abovedot": ("̇", "˙"), "dead_diaeresis": ("̈", "¨"),
    "dead_abovering": ("̊", "˚"), "dead_doubleacute": ("̋", "˝"),
    "dead_caron": ("̌", "ˇ"), "dead_cedilla": ("̧", "¸"),
    "dead_ogonek": ("̨", "˛"), "dead_belowdot": ("̣", " ̣"),
    "dead_hook": ("̉", " ̉"), "dead_horn": ("̛", " ̛"),
    "dead_stroke": (None, "/"),
}
STROKE = {"d": "đ", "D": "Đ", "l": "ł", "L": "Ł", "o": "ø", "O": "Ø",
          "h": "ħ", "H": "Ħ", "g": "ǥ", "G": "Ǥ", "t": "ŧ", "T": "Ŧ",
          "b": "ƀ", "z": "ƶ", "Z": "Ƶ", "i": "ɨ"}

# --- xkb us(intl) ----------------------------------------------------------------
L = {  # key: [level1, level2, level3, level4]
    "TLDE": ["dead_grave", "dead_tilde", "grave", "asciitilde"],
    "AE01": ["1", "exclam", "exclamdown", "onesuperior"],
    "AE02": ["2", "at", "twosuperior", "dead_doubleacute"],
    "AE03": ["3", "numbersign", "threesuperior", "dead_macron"],
    "AE04": ["4", "dollar", "currency", "sterling"],
    "AE05": ["5", "percent", "EuroSign", "dead_cedilla"],
    "AE06": ["6", "dead_circumflex", "onequarter", "asciicircum"],
    "AE07": ["7", "ampersand", "onehalf", "dead_horn"],
    "AE08": ["8", "asterisk", "threequarters", "dead_ogonek"],
    "AE09": ["9", "parenleft", "leftsinglequotemark", "dead_breve"],
    "AE10": ["0", "parenright", "rightsinglequotemark", "dead_abovering"],
    "AE11": ["minus", "underscore", "yen", "dead_belowdot"],
    "AE12": ["equal", "plus", "multiply", "division"],
    "AD01": ["q", "Q", "adiaeresis", "Adiaeresis"],
    "AD02": ["w", "W", "aring", "Aring"],
    "AD03": ["e", "E", "eacute", "Eacute"],
    "AD04": ["r", "R", "registered", "trademark"],
    "AD05": ["t", "T", "thorn", "THORN"],
    "AD06": ["y", "Y", "udiaeresis", "Udiaeresis"],
    "AD07": ["u", "U", "uacute", "Uacute"],
    "AD08": ["i", "I", "iacute", "Iacute"],
    "AD09": ["o", "O", "oacute", "Oacute"],
    "AD10": ["p", "P", "odiaeresis", "Odiaeresis"],
    "AD11": ["bracketleft", "braceleft", "guillemotleft", "leftdoublequotemark"],
    "AD12": ["bracketright", "braceright", "guillemotright", "rightdoublequotemark"],
    "AC01": ["a", "A", "aacute", "Aacute"],
    "AC02": ["s", "S", "ssharp", "section"],
    "AC03": ["d", "D", "eth", "ETH"],
    "AC04": ["f", "F", "ediaeresis", "Ediaeresis"],
    "AC05": ["g", "G", "g", "G"],
    "AC06": ["h", "H", "h", "H"],
    "AC07": ["j", "J", "idiaeresis", "Idiaeresis"],
    "AC08": ["k", "K", "oe", "OE"],
    "AC09": ["l", "L", "oslash", "Oslash"],
    "AC10": ["semicolon", "colon", "paragraph", "degree"],
    "AC11": ["dead_acute", "dead_diaeresis", "apostrophe", "quotedbl"],
    "AB01": ["z", "Z", "ae", "AE"],
    "AB02": ["x", "X", "periodcentered", "dead_stroke"],
    "AB03": ["c", "C", "copyright", "cent"],
    "AB04": ["v", "V", "v", "V"],
    "AB05": ["b", "B", "b", "B"],
    "AB06": ["n", "N", "ntilde", "Ntilde"],
    "AB07": ["m", "M", "mu", "plusminus"],
    "AB08": ["comma", "less", "ccedilla", "Ccedilla"],
    "AB09": ["period", "greater", "dead_abovedot", "dead_caron"],
    "AB10": ["slash", "question", "questiondown", "dead_hook"],
    "BKSL": ["backslash", "bar", "notsign", "brokenbar"],
    "LSGT": ["backslash", "bar", "backslash", "bar"],
}
# us(altgr-intl)
L.update({
    "TLDE": ["grave", "asciitilde", "dead_grave", "dead_tilde"],
    "AC11": ["apostrophe", "quotedbl", "dead_acute", "dead_diaeresis"],
    "AE01": ["1", "exclam", "onesuperior", "exclamdown"],
    "AD04": ["r", "R", "ediaeresis", "Ediaeresis"],
    "AC04": ["f", "F", "f", "F"],
    "AB02": ["x", "X", "oe", "OE"],
    "AB04": ["v", "V", "registered", "trademark"],
    "AB05": ["b", "B", "periodcentered", "dead_stroke"],
    "AE06": ["6", "asciicircum", "dead_circumflex", "onequarter"],
    "AE07": ["7", "ampersand", "dead_horn", "onehalf"],
    "AE08": ["8", "asterisk", "dead_ogonek", "threequarters"],
})
# us_custom
L.update({
    "TLDE": ["grave", "asciitilde", "dead_grave", "plusminus"],
    "AC02": ["s", "S", "ssharp", "U1E9E"],
    "AB03": ["c", "C", "cent", "copyright"],
    "AC01": ["a", "A", "adiaeresis", "Adiaeresis"],
    "AD09": ["o", "O", "odiaeresis", "Odiaeresis"],
    "AD07": ["u", "U", "udiaeresis", "Udiaeresis"],
    "AD03": ["e", "E", "EuroSign", "cent"],
    "AD10": ["p", "P", "section", "degree"],
})

# xkb key name -> macOS virtual key code
CODE = {
    "TLDE": 50, "AE01": 18, "AE02": 19, "AE03": 20, "AE04": 21, "AE05": 23,
    "AE06": 22, "AE07": 26, "AE08": 28, "AE09": 25, "AE10": 29, "AE11": 27,
    "AE12": 24, "AD01": 12, "AD02": 13, "AD03": 14, "AD04": 15, "AD05": 17,
    "AD06": 16, "AD07": 32, "AD08": 34, "AD09": 31, "AD10": 35, "AD11": 33,
    "AD12": 30, "AC01": 0, "AC02": 1, "AC03": 2, "AC04": 3, "AC05": 5,
    "AC06": 4, "AC07": 38, "AC08": 40, "AC09": 37, "AC10": 41, "AC11": 39,
    "AB01": 6, "AB02": 7, "AB03": 8, "AB04": 9, "AB05": 11, "AB06": 45,
    "AB07": 46, "AB08": 43, "AB09": 47, "AB10": 44, "BKSL": 42, "LSGT": 10,
}

# Non-character keys: identical on every modifier level.
FIXED = {
    36: "\r", 48: "\t", 49: " ", 51: "\x08", 52: "\x03", 53: "\x1b",
    65: ".", 67: "*", 69: "+", 71: "\x1b", 75: "/", 76: "\x03", 78: "-", 81: "=",
    82: "0", 83: "1", 84: "2", 85: "3", 86: "4", 87: "5", 88: "6", 89: "7",
    91: "8", 92: "9",
    114: "\x05", 115: "\x01", 116: "\x0b", 117: "\x7f", 119: "\x04",
    121: "\x0c", 123: "\x1c", 124: "\x1d", 125: "\x1f", 126: "\x1e",
}
for fk in (96, 97, 98, 99, 100, 101, 103, 105, 106, 107, 109, 111, 113,
           118, 120, 122, 64, 79, 80, 90):
    FIXED[fk] = "\x10"


def ch(sym):
    if sym in DEAD:
        return sym
    if len(sym) == 1:
        return sym
    return SYM[sym]


def ctrl(c):
    if c.isascii() and c.isalpha():
        return chr(ord(c.lower()) - 96)
    return {"[": "\x1b", "\\": "\x1c", "]": "\x1d", "-": "\x1f", "6": "\x1e",
            "2": "\x00"}.get(c, c)


# Build the 8 key maps: index -> {code: char-or-deadname}
maps = {i: {} for i in range(8)}
for key, lv in L.items():
    code = CODE[key]
    l1, l2, l3, l4 = (ch(s) for s in lv)
    maps[0][code] = l1
    maps[1][code] = l2
    maps[2][code] = l2 if (len(l1) == 1 and l1.isalpha()) else l1      # caps
    maps[3][code] = l3
    maps[4][code] = l4
    maps[5][code] = l4 if (len(l3) == 1 and l3.isalpha() and l3.upper() == l4) else l3
    plain1 = l1 if l1 not in DEAD else DEAD[l1][1]
    maps[6][code] = plain1                                          # command
    maps[7][code] = ctrl(plain1)                                    # control
for i in maps:
    for code, c in FIXED.items():
        maps[i].setdefault(code, c)

# Compositions: dead key + base char -> composed char
def compose(dead, base):
    mark, _ = DEAD[dead]
    if mark is None:
        return STROKE.get(base)
    if base == " ":
        return None
    out = unicodedata.normalize("NFC", base + mark)
    return out if len(out) == 1 else None

used_dead = sorted({c for m in (3, 4, 5) for c in maps[m].values() if c in DEAD})
bases = set()
for m in (0, 1, 2, 3, 4, 5):
    for c in maps[m].values():
        if c not in DEAD and len(c) == 1 and c >= " ":
            bases.add(c)
comp = {}  # base -> {dead: composed}
for b in bases:
    for d in used_dead:
        r = compose(d, b)
        if r:
            comp.setdefault(b, {})[d] = r
    if b == " ":
        comp[b] = {d: DEAD[d][1] for d in used_dead}


def esc(s):
    return "".join(c if (c.isascii() and c.isalnum()) else f"&#x{ord(c):04X};" for c in s)


def action_id(c):
    return "a" + "".join(f"{ord(x):04X}" for x in c)


out = []
w = out.append
w('<?xml version="1.1" encoding="UTF-8"?>')
w('<!DOCTYPE keyboard SYSTEM "file://localhost/System/Library/DTDs/KeyboardLayout.dtd">')
w('<!-- Generated by keyboard-layout/generate.py - do not edit by hand. -->')
w('<keyboard group="126" id="-24161" name="US Custom" maxout="2">')
w('  <layouts>')
w('    <layout first="0" last="255" mapSet="ANSI" modifiers="Modifiers"/>')
w('  </layouts>')
w('  <modifierMap id="Modifiers" defaultIndex="0">')
sel = [
    "",                                         # 0 base
    "anyShift caps?",                           # 1 shift
    "caps",                                     # 2 caps lock
    "anyOption",                                # 3 option (AltGr)
    "anyShift anyOption caps?",                 # 4 shift+option
    "caps anyOption",                           # 5 caps+option
    "command anyShift? caps? anyOption?",       # 6 command
    "anyControl anyShift? caps? anyOption? command?",  # 7 control
]
for i, k in enumerate(sel):
    w(f'    <keyMapSelect mapIndex="{i}"><modifier keys="{k}"/></keyMapSelect>')
w('  </modifierMap>')
w('  <keyMapSet id="ANSI">')
for i in range(8):
    w(f'    <keyMap index="{i}">')
    for code in sorted(maps[i]):
        c = maps[i][code]
        if i < 6 and c in DEAD:
            w(f'      <key code="{code}" action="{c}"/>')
        elif i < 6 and c in comp:
            w(f'      <key code="{code}" action="{action_id(c)}"/>')
        else:
            w(f'      <key code="{code}" output="{esc(c)}"/>')
    w('    </keyMap>')
w('  </keyMapSet>')
w('  <actions>')
for d in used_dead:
    w(f'    <action id="{d}"><when state="none" next="{d}"/></action>')
for b in sorted(comp):
    w(f'    <action id="{action_id(b)}">')
    w(f'      <when state="none" output="{esc(b)}"/>')
    for d, r in sorted(comp[b].items()):
        w(f'      <when state="{d}" output="{esc(r)}"/>')
    w('    </action>')
w('  </actions>')
w('  <terminators>')
for d in used_dead:
    w(f'    <when state="{d}" output="{esc(DEAD[d][1])}"/>')
w('  </terminators>')
w('</keyboard>')
print("\n".join(out))
