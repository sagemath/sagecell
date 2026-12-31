bundle = build/embedded_sagecell.js
bundle-files = $(bundle) $(bundle).map $(bundle).LICENSE.txt
bundle-sources = js/* webpack.config.js assets/sagecell.css assets/fontawesome.css \
                 assets/colorpicker/css/colorpicker.css assets/colorpicker/js/colorpicker.js
bundle-deps = node_modules/.installed build/vendor/.downloaded build/vendor/JSmol.js

.PHONY: all build static/embedded_sagecell.js clean

all: static/embedded_sagecell.js

build: $(bundle-deps) build/sage

node_modules/.installed: package.json package-lock.json
	npm clean-install
	touch $@

build/vendor/.downloaded: fetch_vendor_js.mjs | node_modules/.installed
	rm -f $@
	npm run build:deps
	touch $@

build/sage build/vendor/JSmol.js &: copy_sage_assets.sh
	sage -sh ./copy_sage_assets.sh

# Update all timestamps together, even when webpack leaves a file unchanged.
$(bundle-files) &: $(bundle-sources) $(bundle-deps)
	npm run build
	touch -c $(bundle-files)

# Refresh the served tree even when only a copied asset or the ToS override changed.
static/embedded_sagecell.js: $(bundle-files) build/sage
	./assemble_static.sh

static/sagecell_embed.css static/tos.html: static/embedded_sagecell.js

clean:
	rm -rf build static
