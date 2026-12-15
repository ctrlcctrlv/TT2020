# Building TT2020

These scripts rebuild the TT2020 fonts from their [FontForge](https://fontforge.org/) sources, [TT.sfd](../TT.sfd) (regular) and [TT_ita.sfd](../TT_ita.sfd) (italic).

**Only want to use the font?** You don't need to build it: the finished files are in [dist/](../dist/), and [the documentation](../docs/README.md#DOWNLOAD.) shows each style.

## Quick start

On Debian, Ubuntu or Linux Mint:

```sh
sudo apt install git python3-venv fontforge python3-fontforge python3-gi \
    gir1.2-gegl-0.4 inkscape parallel potrace

git clone https://github.com/jimmckeeth/TT2020-Typwriter-Font.git
cd TT2020-Typwriter-Font/build
./gen_all.sh Base D
```

That builds the two styles that don't need GIMP. The fonts are written to `build/out/` as TTF and WOFF2; `dist/` is never touched.

Styles B, E, F and G also need **GIMP 2.10 with Python-Fu**, which current distributions no longer package. [PREREQUISITES.md](PREREQUISITES.md) explains where to get it. Once you have it:

```sh
export GIMP=/path/to/GIMP-2.10.AppImage
./gen_all.sh
```

## Using gen_all.sh

```
./gen_all.sh [options] [STYLE...]
```

| Command | Result |
| --- | --- |
| `./gen_all.sh` | Every style, regular and italic |
| `./gen_all.sh B E` | Only styles B and E |
| `./gen_all.sh --face italic D` | Only style D italic |
| `./gen_all.sh --jobs 4` | At most 4 parallel jobs (the default is one per CPU core) |
| `./gen_all.sh --check` | Check the prerequisites without building |
| `./gen_all.sh --clean` | Delete `build/work/` and `build/out/` |

The first run creates a Python virtual environment in `build/.venv` and installs [requirements.txt](requirements.txt) into it. You don't need to activate it yourself.

**Expect this to take a while.** Each style means more than 7,000 images for regular and 4,000 for italic. On a 12-core machine, `./gen_all.sh Base D` took 71 minutes and 700 MB of disk space.

If a build stops, run the same command again: finished stages are skipped. After changing a source file or a script, run `--clean` first, or your change may be skipped too.

Styles F and G exist only in regular. The script doesn't make their smaller `-ASCII` editions.

## Installing the fonts you built

For your user account on Linux:

```sh
mkdir -p ~/.local/share/fonts/TT2020
cp out/*.ttf ~/.local/share/fonts/TT2020/
fc-cache -f
fc-list | grep TT2020
```

On Windows or macOS, copy the `.ttf` files over and double-click them. The `.woff2` files are for websites.

Built fonts have the same names as the released ones, so remove any TT2020 fonts you already have installed first.

TT2020 picks a different version of each letter as you type, using the OpenType *contextual alternates* feature (`calt`). If repeated letters look identical, check that your application has it turned on.

## How the build works

`gen_all.sh` runs these stages for each face. Intermediate files go in `build/work/`.

1. **Export the glyphs.** `gen_glyphs.sh` gets glyph names from `list_glyphs.py`, saves each glyph as SVG with `export_glyph.py`, and renders it to PNG with Inkscape.
2. **Distress them.** `gen_style.sh` runs `styleX.sh` and `styleX.py` nine times per glyph, with a different random seed each time.
3. **Trace them.** [styleChunk.py](../build_ttf/styleChunk.py) imports the images into a copy of the SFD and has FontForge autotrace them. The nine versions of `A` are named `A`, `A.2` … `A.9`.
4. **Finish the font.** [finish_font.py](../build_ttf/finish_font.py) sets the glyph widths, adds the OpenType features from [build_ttf/](../build_ttf/), names the font and writes the TTF.
5. **Set the version and compress.** `version_0.2_patch.py` sets version 0.2 and makes ligatures optional, then fontTools writes the WOFF2.

| Style | Made with | Notes |
| --- | --- | --- |
| Base | (no effects) | The clean source font, stages 4 and 5 only |
| B, E | GIMP and GEGL | Uneven ink from cell noise; E is blurred less than B |
| D | GEGL | Roughened edges |
| F, G | GIMP | Newsprint halftone; G has more contrast than F |

Style C has no script here.

### Running a single stage

This helps when working on a style. It needs a `work/` directory, so run `gen_all.sh` once first. From `build/`:

```sh
source .venv/bin/activate
cd work/build               # regular; use work/buildI for italic
export TT_SFD=../TT.sfd     # or ../TT_ita.sfd

# One image: PNG, seed offset, version number, job number
./styleD.sh pngs/A.png 1 1 1      # writes styleD/A.1.png

# Versions 1 to 3 of every glyph
./gen_style.sh D 1 3
```

`gen_all.sh` copies the scripts into `work/` each time it runs, so make your edits in `build/` and not in the copies.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| `Python can't import fontforge` | Your `python3` isn't the system one. Delete `build/.venv` and run with `PYTHON=/usr/bin/python3`. |
| `… is version 3.x` | The style scripts need GIMP 2.10; see [PREREQUISITES.md](PREREQUISITES.md#3-gimp-210-with-python-fu). |
| `style B failed on its first glyph` | GIMP started but the script failed, and its output is printed above the message. Usually that GIMP has no Python-Fu. |
| `… SVGs but … PNGs` or `… of … images` | Some jobs failed. Run the command again; if it keeps happening, use a lower `--jobs`. |
| `… unexpectedly blank` | Very small marks can fade away completely. About 100 is normal for style D regular, mostly Hebrew vowel points; the released font has the same gaps. The build stops if more than 2% are blank. |
| `Invalid 2nd order spline` or `Failed to find NameList` | Harmless FontForge messages about the source files. |

## Differences from the released fonts

A rebuilt font looks like the released one, but isn't identical: the tools have changed since 2020, so the random patterns differ. Style D's threshold was adjusted to give the same weight with GEGL 0.4.48; a much older or newer GEGL may need a different value in `styleD.py`.

Styles B, E, F and G have not been rebuilt with these updated scripts yet. Compare your first build of them with [dist/](../dist/).

## Ideas for future work

* Use Inkscape to generate a style directly as vectors.
* Use OpenGL shaders, which would be much faster than GIMP.
* Port the GIMP styles to GIMP 3 or plain GEGL, as style D already is.
