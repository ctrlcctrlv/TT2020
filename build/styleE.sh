#!/bin/bash
ALT="$3" SEED=$((100000+$2+($4-1))) GIMPIMAGE="$1" "${GIMP:-gimp}" -idf --batch-interpreter=python-fu-eval -b - < styleE.py
