.PHONY: all static/embedded_sagecell.js

all: static/embedded_sagecell.js

build: copy_sage_assets.sh
	-rm -r build
	sage -sh ./copy_sage_assets.sh
	npm install
	npm run build:deps

build/embedded_sagecell.js: build js/*
	npm run build

static/embedded_sagecell.js: build/embedded_sagecell.js
	./assemble_static.sh
