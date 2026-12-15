# TT2020 build prerequisites

You only need these to rebuild the fonts. To just use TT2020, take the finished files from [dist/](../dist/).

The build runs on Linux. The steps below are for Debian, Ubuntu and Linux Mint; other distributions have the same tools under similar package names.

## What each style needs

| Building | System packages | GIMP 2.10 with Python-Fu |
| --- | --- | --- |
| Base | FontForge's Python module, venv | no |
| D | everything in step 1 | no |
| B, E, F, G | everything in step 1 | **yes** |

## 1. System packages

```sh
sudo apt install git python3-venv fontforge python3-fontforge python3-gi \
    gir1.2-gegl-0.4 inkscape parallel potrace
```

| Package | Used for |
| --- | --- |
| `git` | Fetching `python-gegl`, which isn't on PyPI |
| `python3-venv` | The virtual environment `gen_all.sh` creates |
| `fontforge`, `python3-fontforge` | Exporting glyphs, tracing the images, writing the fonts |
| `python3-gi`, `gir1.2-gegl-0.4` | [GEGL](https://www.gegl.org/) image processing from Python |
| `inkscape` | Rendering glyph SVGs to PNG. Needs version 1.0 or later |
| `parallel` | Running the per-glyph jobs on every CPU core |
| `potrace` | FontForge's autotrace calls this program (`autotrace` also works) |

## 2. Python packages

`gen_all.sh` installs [requirements.txt](requirements.txt) into `build/.venv` for you:

* [fontTools](https://github.com/fonttools/fonttools), with WOFF2 support
* [python-gegl](https://github.com/jsbueno/python-gegl), the `gegl` module the scripts import

The FontForge and GEGL bindings are compiled for your system's Python and can't be installed with `pip`. The virtual environment is therefore created with `--system-site-packages`, and must use the system Python. If `python3` is something else on your machine (pyenv, conda), run the script with `PYTHON=/usr/bin/python3`.

## 3. GIMP 2.10 with Python-Fu

Styles B, E, F and G are Python-Fu scripts written for GIMP 2.10, which ran them on Python 2. They don't work with:

* **GIMP 3**, which changed the scripting API. This includes the current Flathub version.
* **GIMP 2.10 from Debian or Ubuntu**, which is packaged without Python-Fu.

The original fonts were made with a GIMP 2.10.8 AppImage, which can still be downloaded:

```sh
mkdir -p ~/Applications && cd ~/Applications
wget https://github.com/aferrero2707/gimp-appimage/releases/download/continuous/GIMP_AppImage-release-2.10.8-withplugins-x86_64.AppImage
chmod +x GIMP_AppImage-release-2.10.8-withplugins-x86_64.AppImage
```

This is an unofficial build from 2018, so use it for this job and not as your everyday GIMP. The download had this SHA-256 in December 2026:

```
ef9e0e045248ef805b90e1a436066b95e33636b590c434a72217e3ba3ddcb285
```

AppImages need FUSE 2: install `libfuse2t64` on Ubuntu 24.04 and Mint 22 or later, or `libfuse2` on older releases.

Then tell the build where it is:

```sh
export GIMP=~/Applications/GIMP_AppImage-release-2.10.8-withplugins-x86_64.AppImage
```

## 4. Check your setup

```sh
cd build
./gen_all.sh --check
```

This creates the virtual environment and reports anything missing, without building. To check only what one style needs, name it: `./gen_all.sh --check D`.
