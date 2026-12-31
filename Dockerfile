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
COPY --chown=node:node static/ ./static/
RUN npm run build:deps

COPY --from=sage-assets --chown=node:node /home/sage/sagecell/build/ ./build/

COPY webpack.config.js ./
COPY js/ ./js/
RUN npm run build

COPY templates/tos_default.html ./templates/
COPY assemble_static.sh ./
RUN ./assemble_static.sh


FROM sage AS runtime

USER root
RUN apt-get update && apt-get install -y --no-install-recommends tini && rm -rf /var/lib/apt/lists/*
USER sage

COPY requirements.txt /tmp/requirements.txt
RUN sage -pip install --no-cache-dir -r /tmp/requirements.txt
COPY templates/ ./templates/
COPY *.py ./
COPY --from=frontend /home/node/static/ ./static/

EXPOSE 8888
ENTRYPOINT ["/usr/bin/tini", "--", "/usr/bin/sage", "-python", "-u", "web_server.py"]
