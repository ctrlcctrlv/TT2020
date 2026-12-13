#!/usr/bin/env python3
import os
import sys
sys.path.append("/usr/local/lib/python3.8/site-packages")
import fontforge
gn=sys.argv[1]
f = fontforge.open(os.environ.get("TT_SFD", "../TT_ita.sfd"))
f.ascent+=300
f.descent+=300
g=f[gn]
if g.width == 0:
    g.width = f["A"].width
# FontForge exports references (e.g. the parts of accented letters) as nothing at all.
g.unlinkRef()
g.export("svgs/{}.svg".format(gn))
