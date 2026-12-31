FROM sagemath/sagemath:11.0 AS sage

WORKDIR /home/sage/sagecell

RUN sage -pip install --no-cache-dir --no-deps jupyter-jsmol==2022.1.0


FROM sage AS sage-assets

COPY copy_sage_assets.sh ./
RUN sage --sh ./copy_sage_assets.sh


FROM node:24-bookworm-slim AS frontend

USER node
WORKDIR /home/node

COPY package.json package-lock.json ./
RUN npm clean-install

COPY fetch_vendor_js.mjs ./
COPY static/sagecell.css static/fontawesome.css ./static/
COPY static/colorpicker/ ./static/colorpicker/
RUN npm run build:deps

COPY --from=sage-assets /home/sage/sagecell/build/vendor/JSmol.js build/vendor/

COPY webpack.config.js ./
COPY js/ ./js/
RUN npm run build
RUN sed 's/;/ !important;/g' static/sagecell.css > build/sagecell_embed.css


FROM sage AS runtime

USER root
RUN apt-get update && apt-get install -y --no-install-recommends tini && rm -rf /var/lib/apt/lists/*
USER sage

COPY requirements.txt /tmp/requirements.txt
RUN sage -pip install --no-cache-dir -r /tmp/requirements.txt
COPY static/ ./static/
COPY --from=sage-assets /home/sage/sagecell/build/sage/ ./static/
COPY templates/ ./templates/
COPY templates/tos_default.html ./static/tos.html
COPY *.py ./
COPY --from=frontend /home/node/build/embedded_sagecell.js* \
    /home/node/build/sagecell_embed.css \
    /home/node/build/vendor/jquery.min.js ./static/
COPY --from=frontend /home/node/node_modules/jquery-ui-themes/themes/smoothness/images/ ./static/images/

EXPOSE 8888
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/bin/sage", "-python", "-u", "web_server.py"]
