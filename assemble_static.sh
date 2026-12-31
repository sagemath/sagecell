#!/bin/sh
# Assemble the files served under /static/ after webpack has finished.
set -eu

rm -rf build/static
cp -R assets build/static
cp -R build/sage/. build/static/
cp -R node_modules/jquery-ui-themes/themes/smoothness/images build/static/
cp build/embedded_sagecell.js build/embedded_sagecell.js.map \
    build/embedded_sagecell.js.LICENSE.txt build/static/

# Older embedding instructions load jQuery separately.
cp build/vendor/jquery.min.js build/static/
ln -s jquery.min.js build/static/jquery-1.5.min.js
sed 's/;/ !important;/g' assets/sagecell.css > build/static/sagecell_embed.css

if [ -f templates/tos.html ]; then
    cp templates/tos.html build/static/tos.html
else
    cp templates/tos_default.html build/static/tos.html
fi

rm -rf static
mv build/static static
