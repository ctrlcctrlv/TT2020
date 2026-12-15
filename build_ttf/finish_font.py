#!/usr/bin/env python3
"""Turn a traced SFD (or a base SFD) into a finished TTF, without opening FontForge.

Usage: finish_font.py INPUT.sfd STYLE regular|italic OUTPUT.ttf

STYLE is a style letter, or "Base" for an untouched base font. This does the
same job as running fixMarks.py in the FontForge GUI, importing the feature
files, and naming and generating the font by hand.
"""
import os
import re
import sys
import unicodedata

import fontforge

WIDTH = 547
VARIANT = re.compile(r"\.[2-9]$")

if len(sys.argv) != 5 or sys.argv[3] not in ("regular", "italic"):
    sys.exit(__doc__)
src, style, face, out = sys.argv[1:]
here = os.path.dirname(os.path.abspath(__file__))
f = fontforge.open(src)

if style != "Base":
    # styleChunk.py enlarged the em so that the images had room around the glyph.
    f.ascent -= 300
    f.descent -= 300

    if face == "italic":
        # Stray glyphs in TT_ita.sfd that calt_ita.fea doesn't use. (calt.fea does use TT.sfd's.)
        for name in [g.glyphname for g in f.glyphs() if g.glyphname.startswith("NameMe.")]:
            f.removeGlyph(name)

    # Glyphs that are meant to be blank, such as the space, are blank in the base font too.
    base_font = fontforge.open(os.path.join(here, "..", "TT.sfd" if face == "regular" else "TT_ita.sfd"))
    drawn = {g.glyphname for g in base_font.glyphs() if len(g.foreground) or g.references}

    empty = []
    for g in f.glyphs():
        # Variants have no codepoint of their own, so look at the glyph they came from.
        base = f[VARIANT.sub("", g.glyphname)]
        is_mark = base.unicode >= 0 and unicodedata.category(chr(base.unicode)) == "Mn"
        g.width = 0 if is_mark else WIDTH
        if len(g.foreground) == 0 and base.glyphname in drawn:
            empty.append(g.glyphname)
    total = len(list(f.glyphs()))
    print("{} glyphs, {} unexpectedly blank {}".format(total, len(empty), " ".join(empty[:50])))
    if len(empty) > total * 0.02:
        sys.exit("Too many blank glyphs: something went wrong in an earlier stage")

    # The lookups stored in the SFD don't know about the .2 to .9 variants.
    for lookup in f.gsub_lookups:
        f.removeLookup(lookup)
    if face == "regular":
        if "fracq" in f.gpos_lookups:
            f.removeLookup("fracq")
        f.mergeFeature(os.path.join(here, "features.fea"))
        f.mergeFeature(os.path.join(here, "calt.fea"))
    else:
        f.mergeFeature(os.path.join(here, "calt_ita.fea"))
    if not any("calt" in f.getLookupInfo(l)[2][0] for l in f.gsub_lookups if f.getLookupInfo(l)[2]):
        sys.exit("The calt feature was not added to " + src)

    subfamily = face.capitalize()
    f.familyname = "TT2020 Style " + style
    f.fullname = "{} {}".format(f.familyname, subfamily)
    f.fontname = "TT2020Style{}-{}".format(style, subfamily)

if face == "italic":
    # Without these, applications don't pair the font with its regular as an italic.
    f.macstyle = 2
    f.os2_stylemap = 1

f.generate(out)
if not os.path.exists(out):
    sys.exit("FontForge did not write " + out)
