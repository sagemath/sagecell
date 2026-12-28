#!/bin/sh
# Run from the SageMathCell directory with sage --sh ./copy_sage_assets.sh
set -eu

threejs="$SAGE_SHARE/threejs-sage"
version=$(cat "$threejs/version")

mkdir -p static
cp -RL "$SAGE_VENV/share/jupyter/nbextensions/jupyter-jsmol/jsmol/." static/jsmol
cp -RL "$threejs/$version/." static/threejs
cp "$SAGE_ROOT/build/pkgs/jmol/appletweb/SageMenu.mnu" static/
