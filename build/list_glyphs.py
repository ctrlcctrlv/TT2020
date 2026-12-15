#!/usr/bin/env python3
import os
import sys
sys.path.append("/usr/local/lib/python3.8/site-packages")
import fontforge
f = fontforge.open(os.environ.get("TT_SFD", "../TT_ita.sfd"))
# Glyphs with more than one codepoint come up more than once; dict.fromkeys drops the repeats.
print('\n'.join(dict.fromkeys(c.glyphname for c in f.glyphs("encoding"))))
