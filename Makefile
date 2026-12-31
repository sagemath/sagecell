all-min-js = static/embedded_sagecell.js
all-min-js-map = static/embedded_sagecell.js.map
all-min-js-license = static/embedded_sagecell.js.LICENSE.txt

sagecell-css = static/sagecell.css
embed-css = static/sagecell_embed.css

tos-default = templates/tos_default.html
tos = templates/tos.html
tos-static = static/tos.html

all: $(all-min-js) $(embed-css) $(tos-static)

.PHONY: $(tos-static)

build: copy_sage_assets.sh
	-rm -r build
	sage -sh ./copy_sage_assets.sh
	cp -R build/sage/. static/
	npm install
	cp -r node_modules/jquery-ui-themes/themes/smoothness/images static/
	npm run build:deps

$(all-min-js): build js/*
	npm run build
	cp build/embedded_sagecell.js $(all-min-js)
	cp build/embedded_sagecell.js.map $(all-min-js-map)
	cp build/embedded_sagecell.js.LICENSE.txt $(all-min-js-license)
	# Host standalone jquery for compatibility with old instructions
	cp build/vendor/jquery*.min.js static/jquery.min.js

$(embed-css): $(sagecell-css)
	sed -e 's/;/ !important;/g' < $(sagecell-css) > $(embed-css)

$(tos-static): $(tos-default)
	@[ -e $(tos) ] && cp $(tos) $(tos-static) || cp $(tos-default) $(tos-static)
