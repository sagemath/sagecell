#!/bin/sh
# Assemble the files served under /static/ after webpack has finished.
set -eu

cp -R build/sage/. static/
cp -R node_modules/jquery-ui-themes/themes/smoothness/images static/
cp build/embedded_sagecell.js build/embedded_sagecell.js.map \
    build/embedded_sagecell.js.LICENSE.txt static/

# Older embedding instructions load jQuery separately.
cp build/vendor/jquery.min.js static/
sed 's/;/ !important;/g' static/sagecell.css > static/sagecell_embed.css

if [ -f templates/tos.html ]; then
    cp templates/tos.html static/tos.html
else
    cp templates/tos_default.html static/tos.html
fi
