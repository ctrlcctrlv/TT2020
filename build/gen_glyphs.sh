#!/bin/bash
mkdir -p svgs pngs
printf "\033[31mStep 1\e[0m\n"
./list_glyphs.py | parallel --progress './export_glyph.py {}'
printf "\033[31mStep 2\e[0m\n"
# Inkscape 1.x sometimes crashes when several copies start at once, hence --retries.
ls svgs/* | parallel --retries 5 --progress 'inkscape {} --export-type=png --export-filename=pngs/{/.}.png -d 600 >/dev/null 2>&1'
