#!/bin/bash
# Build every TT2020 font from the SFD sources. See README.md and PREREQUISITES.md.
set -euo pipefail

usage() {
    cat <<'EOF'
Usage: ./gen_all.sh [options] [STYLE...]

STYLE is any of: Base B D E F G (default: all of them)

Options:
  -f, --face FACE   regular, italic or all (default: all)
  -j, --jobs N      number of parallel jobs (default: one per CPU core)
      --check       set up the venv, check the prerequisites, then stop
      --clean       delete intermediate files and the output, then stop
  -h, --help        show this help

Environment:
  GIMP     GIMP 2.10 with Python-Fu, for styles B, E, F and G (default: gimp)
  PYTHON   Python used to create the venv (default: python3)

Finished fonts go to build/out/. Completed stages are skipped when you run it
again; use --clean to start over.
EOF
}

die() { printf 'gen_all.sh: %s\n' "$*" >&2; exit 1; }
say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

BUILD=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ROOT=$(dirname "$BUILD")
WORK=$BUILD/work
OUT=$BUILD/out
VENV=$BUILD/.venv
VARIANTS=9

FACES="regular italic"
JOBS=
CHECK=
STYLES=()

while (($#)); do
    case $1 in
        -f|--face)
            case ${2:-} in
                regular|italic) FACES=$2 ;;
                all) ;;
                *) die "--face needs regular, italic or all" ;;
            esac
            shift ;;
        -j|--jobs)
            [[ ${2:-} =~ ^[1-9][0-9]*$ ]] || die "--jobs needs a number"
            JOBS=$2; shift ;;
        --check) CHECK=1 ;;
        --clean) rm -rf "$WORK" "$OUT"; echo "Removed $WORK and $OUT"; exit ;;
        -h|--help) usage; exit ;;
        Base|B|D|E|F|G) STYLES+=("$1") ;;
        *) usage >&2; die "unknown argument: $1" ;;
    esac
    shift
done
((${#STYLES[@]})) || STYLES=(Base B D E F G)

# --- Prerequisites -----------------------------------------------------------

TRACED=
NEED_GIMP=
for s in "${STYLES[@]}"; do
    [[ $s == Base ]] || TRACED=1
    [[ $s == [BEFG] ]] && NEED_GIMP=1
done

PYTHON=${PYTHON:-python3}
missing=()
need() { command -v "$1" >/dev/null || missing+=("$1"); }
need "$PYTHON"
if [[ $TRACED ]]; then
    need git
    need fontforge
    need inkscape
    need parallel
    command -v potrace >/dev/null || command -v autotrace >/dev/null || missing+=("potrace")
fi
if [[ $NEED_GIMP ]]; then
    GIMP=$(command -v "${GIMP:-gimp}") || missing+=("GIMP 2.10 with Python-Fu (set GIMP=/path/to/it)")
    # The work directories change the current directory, so a relative path won't do.
    [[ -z $GIMP ]] || GIMP=$(realpath -s "$GIMP")
    export GIMP
fi
if ((${#missing[@]})); then
    printf 'Missing: %s\n' "${missing[@]}" >&2
    die "install the above first; see PREREQUISITES.md"
fi

# --system-site-packages: fontforge and gi come from the system, not from PyPI.
if [[ ! -x $VENV/bin/python ]]; then
    say "Creating $VENV"
    "$PYTHON" -m venv --system-site-packages "$VENV" || { rm -rf "$VENV"; die "could not create the venv; is python3-venv installed?"; }
fi
# shellcheck disable=SC1091
source "$VENV/bin/activate"
export PYTHON=$VENV/bin/python
if ! cmp -s "$BUILD/requirements.txt" "$VENV/requirements.installed"; then
    say "Installing Python packages"
    python -m pip install --disable-pip-version-check -r "$BUILD/requirements.txt"
    cp "$BUILD/requirements.txt" "$VENV/requirements.installed"
fi

python -c 'import fontforge' 2>/dev/null ||
    die "Python can't import fontforge. Install python3-fontforge, and use the Python it was built for (PYTHON=/usr/bin/python3, then delete $VENV)."
python -c 'import fontTools.ttLib, brotli' || die "fontTools or brotli is broken in $VENV; delete it and retry"
if [[ $TRACED ]]; then
    python -c 'import gegl; gegl.Graph("cell-noise", "crop", "png-save")' ||
        die "Python can't use GEGL. Install python3-gi and gir1.2-gegl-0.4."
fi
if [[ $NEED_GIMP ]]; then
    gimp_version=$("$GIMP" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -n 1 || true)
    [[ $gimp_version == 2.* ]] ||
        die "$GIMP is version ${gimp_version:-unknown}, but the style scripts need GIMP 2.10 with Python-Fu."
fi

say "Prerequisites OK. Styles: ${STYLES[*]}. Faces: $FACES."
[[ -z $CHECK ]] || exit 0

# --- Build -------------------------------------------------------------------

# GNU Parallel reads its default options from here.
[[ -z $JOBS ]] || export PARALLEL="${PARALLEL:-} --jobs $JOBS"
# Keep batch GIMP out of the user's own profile.
export GIMP2_DIRECTORY=$WORK/gimp-profile

mkdir -p "$WORK" "$OUT"

count_files() { find "$1" -type f -name "$2" | wc -l; }

# build_ttf/styleChunk_sub.py reads images from build/ (regular) and buildI/
# (italic) beside the SFDs, so lay the work directory out like that.
prepare() {
    cp "$ROOT"/TT.sfd "$ROOT"/TT_ita.sfd "$ROOT"/build_ttf/styleChunk*.py "$WORK/"
    mkdir -p "$WORK/build" "$WORK/buildI"
    for d in build buildI; do cp "$BUILD"/*.py "$BUILD"/*.sh "$WORK/$d/"; done
}

# Run in the face's directory. Export each glyph to SVG, then PNG.
glyphs() {
    [[ -e .glyphs.done ]] && return
    say "$face: exporting glyph images"
    rm -rf svgs pngs
    ./gen_glyphs.sh
    local svgs pngs blank
    svgs=$(count_files svgs '[!.]*.svg')
    pngs=$(count_files pngs '[!.]*.png')
    ((svgs > 0 && svgs == pngs)) || die "$face: $svgs SVGs but $pngs PNGs; see the errors above"
    # Only a few glyphs, such as the space, are meant to be blank.
    blank=$(find svgs -name '[!.]*.svg' -exec grep -L '<path' {} + | wc -l)
    ((blank * 20 < svgs)) || die "$face: $blank of $svgs glyphs were exported blank"
    touch .glyphs.done
}

# Run in the face's directory. Make the distressed images for one style.
images() {
    local style=$1 want got
    [[ -e .style$style.done ]] && return
    say "$face: generating style $style images"
    mkdir -p "style$style" gegl:cell-noise
    # Try one glyph first, so a broken setup fails now and not thousands of images later.
    rm -f "style$style/A.1.png"
    timeout 300 "./style$style.sh" pngs/A.png 1 1 1 >"style$style.log" 2>&1 || true
    [[ -s style$style/A.1.png ]] || { tail -n 20 "style$style.log" >&2; die "style $style failed on its first glyph"; }
    # gen_style.sh returns Parallel's failure count, which includes .notdef (it has no image).
    ./gen_style.sh "$style" 1 $VARIANTS || true
    want=$(($(count_files pngs '[!.]*.png') * VARIANTS))
    got=$(count_files "style$style" '[!.]*.png')
    ((got == want)) || die "$face: style $style has $got of $want images; see the errors above"
    touch ".style$style.done"
}

font() {
    local style=$1 sfd ttf
    ttf=$OUT/TT2020$([[ $style == Base ]] || echo Style)$style-${face^}.ttf
    [[ -e ${ttf%.ttf}.woff2 ]] && { echo "$face: style $style is already built"; return; }
    if [[ $style == Base ]]; then
        sfd=$WORK/TT${ita:+_$ita}.sfd
    else
        (cd "$dir" && glyphs && images "$style")
        sfd=$WORK/TT${ita}_$style.sfd
        say "$face: tracing style $style"
        (cd "$WORK" && python styleChunk.py "$style" "$ita") >"$WORK/trace-$face-$style.log" 2>&1 ||
            die "tracing failed; see $WORK/trace-$face-$style.log"
    fi
    say "$face: writing ${ttf##*/}"
    python "$ROOT/build_ttf/finish_font.py" "$sfd" "$style" "$face" "$ttf"
    python "$BUILD/version_0.2_patch.py" "$ttf"
    python -m fontTools.ttLib.woff2 compress -o "${ttf%.ttf}.woff2.tmp" "$ttf"
    mv "${ttf%.ttf}.woff2.tmp" "${ttf%.ttf}.woff2"
}

prepare
for face in $FACES; do
    # list_glyphs.py and export_glyph.py read TT_SFD.
    if [[ $face == regular ]]; then
        ita=; dir=$WORK/build; export TT_SFD=../TT.sfd
    else
        ita=ita; dir=$WORK/buildI; export TT_SFD=../TT_ita.sfd
    fi
    for style in "${STYLES[@]}"; do
        if [[ $face == italic && $style == [FG] ]]; then
            echo "italic: skipping style $style, which only exists in regular"
            continue
        fi
        font "$style"
    done
done

say "Done. Fonts are in $OUT"
ls -lh "$OUT"
