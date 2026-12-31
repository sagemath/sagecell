/**
 * Script to download all required vendor javascript files.
 */

import fs from "fs/promises";
import path from "path";
import fetch from "node-fetch";
import { fileURLToPath } from "url";

const __dirname = path.dirname(fileURLToPath(import.meta.url));

const TARGET_DIR = path.resolve(__dirname, "build/vendor");

const URLS = {
    "jquery.min.js":
        "https://code.jquery.com/jquery-3.7.1.min.js",
    "base/js/utils.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/base/js/utils.js",
    "base/js/namespace.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/base/js/namespace.js",
    "base/js/events.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/base/js/events.js",
    "services/kernels/kernel.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/services/kernels/kernel.js",
    "services/kernels/comm.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/services/kernels/comm.js",
    "services/kernels/serialize.js":
        "https://raw.githubusercontent.com/jupyter/nbclassic/master/nbclassic/static/services/kernels/serialize.js",
    "mpl.js":
        "https://raw.githubusercontent.com/matplotlib/matplotlib/main/lib/matplotlib/backends/web_backend/js/mpl.js",
};

async function fetchFile(fileName, url) {
    const resp = await fetch(url);
    if (!resp.ok) {
        throw new Error(`Failed to download ${url}: HTTP ${resp.status}`);
    }
    const body = await resp.text();

    const fullPath = path.join(TARGET_DIR, fileName);
    await fs.mkdir(path.dirname(fullPath), { recursive: true });
    await fs.writeFile(fullPath, body);
    console.log(`Downloaded ${fileName}`);
}

await Promise.all(Object.entries(URLS).map(([name, url]) => fetchFile(name, url)));
