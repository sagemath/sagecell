#!/bin/sh
# Run from the SageMathCell directory with sage --sh ./copy_sage_assets.sh
set -eu

threejs="$SAGE_SHARE/threejs-sage"
version=$(cat "$threejs/version")

rm -rf build/sage
mkdir -p build/sage build/vendor
cp -RL "$SAGE_VENV/share/jupyter/nbextensions/jupyter-jsmol/jsmol/." build/sage/jsmol
cp -RL "$threejs/$version/." build/sage/threejs
cp "$SAGE_ROOT/build/pkgs/jmol/appletweb/SageMenu.mnu" build/sage/
cp build/sage/jsmol/JSmol.min.nojq.js build/vendor/JSmol.js
