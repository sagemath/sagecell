# SageMathCell

SageMathCell is a [SageMath](https://www.sagemath.org/) computation web service.
You can [try it on our public servers](https://sagecell.sagemath.org/) or
[embed interactive Sage cells in your own web pages](doc/embedding.rst).

Our mailing list is [sage-cell](https://groups.google.com/g/sage-cell).

## Security considerations

By design, **anyone who can access a SageMathCell server can execute
arbitrary code**. For personal use, restrict access to yourself and run
only code you trust. Other users and programs on the same computer may
still be able to reach a local server.

If you are going to run a publicly accessible SageMathCell server, you must
isolate the accounts that execute untrusted code. See [Production](#production)
for our setup.

## Running with Docker

[Docker](https://docs.docker.com/get-docker/) is the easiest way to try
SageMathCell on your computer. You don't need to install SageMath or clone
this repository.

```bash
docker run --rm --name sagecell -p 127.0.0.1:8888:8888 \
    ghcr.io/sagemath/sagecell:latest
```

**Keep `127.0.0.1` in the command.** It restricts the published port to the
loopback interface. If you omit it, Docker publishes the port on all host
interfaces by default.

Once the server has started, open [http://127.0.0.1:8888/](http://127.0.0.1:8888/).
Enter your code and press **Evaluate**.

When you want to shut down the server, press `Ctrl-C` in the same terminal.
With `--rm`, Docker removes the container when it stops, including any
packages you installed and the local permalink database.

To use a particular SageMath release, replace `latest` with the SageMath
version (`major.minor`). A third number selects a specific SageMathCell
revision for that release.

### Trying additional packages

While the server is running, open a shell in the container from another terminal.

```bash
docker exec -it sagecell bash
```

The shell, the server, and your computations all run as `sage`. This account
has passwordless `sudo` access inside the container. Use
`sage -pip install` for Python packages and `sudo apt-get update` followed
by `sudo apt-get install` for system packages.

## Installation from source

For local development on Linux, you will need Git, GNU Make 4.3 or newer,
a current LTS release of Node.js with npm, and Internet access to download
dependencies.

[Build SageMath from source](https://github.com/sagemath/sage#instructions-to-build-from-source)
using its `configure` and `make` build system. Keep the source tree in place.
SageMathCell copies some files from it during the build.

Run these commands from the parent of your `sage` directory to build
SageMathCell alongside SageMath.

```bash
git clone https://github.com/sagemath/sagecell.git
cd sagecell
../sage/sage -i jupyter_jsmol
../sage/sage -pip install -r requirements.txt
../sage/sage -sh -c make
```

By default, the web server starts the kernel provider as a local subprocess.
No SSH setup or configuration file is required. **Computations run under
your own account.** Use a firewalled machine. The `--address` option below
restricts HTTP access to the local machine. Some internal messaging sockets
still listen on all network interfaces.

```bash
../sage/sage -python web_server.py --address 127.0.0.1
```

Open [http://127.0.0.1:8888/](http://127.0.0.1:8888/). To use a different
port, add `-p PORT` to the command. Press `Ctrl-C` to shut down the server.

### Configuration

To change the defaults, create `config.py` in the `sagecell` directory.
You can copy [config_default.py](config_default.py) or include only the
settings you wish to change. Restart the server after editing the file.

- `providers` specifies where and how to start kernel providers.
- `provider_settings` controls the number of kernels and their resource limits.
- `db_config["uri"]` specifies where to store permalinks. By default this
  is a local SQLite database. If you use separate server and worker
  accounts, keep the database files readable only by the server account.

You may want to adjust [log.py](log.py) to suit your needs. By default,
logging goes to syslog if `/dev/log` is available and to standard error
otherwise.

### JavaScript development

Edit JavaScript modules in `js/` and files served unchanged in `assets/`.
For example, `assets/root.css` is served at `/static/root.css`.
[webpack](https://webpack.js.org/) also imports stylesheets and the color
picker directly from `assets/` when it builds the JavaScript bundle.

Both Make and Docker stage SageMath files and downloaded dependencies in
`build/`. After webpack runs, `assemble_static.sh` combines the build products
and assets into `static/`. Each assembly replaces the entire directory.
To override the default terms of service in a local build, create
`templates/tos.html` before running Make. Docker uses the default terms.

In the Sage shell, run `make` to refresh the served files or `make -B` to
also reinstall npm packages, recopy SageMath files, and fetch dependencies
again. The `make clean` target removes `build/` and `static/`.

You can also rebuild the bundle and refresh the served files from the
`sagecell` directory with this command.

```bash
../sage/sage -sh -c 'make static/embedded_sagecell.js'
```

To rebuild automatically as you edit, have webpack write the bundle directly
to the `static` directory served by SageMathCell.

```bash
npm run watch -- --output-path "$PWD/static"
```

Without the output path override, `npm run watch` writes to `build/`.

## Production

Our public servers use LXC containers. The web server starts kernel
providers over SSH under a separate worker account. See the
[compute node configuration](contrib/vm/compute_node/config.py) for an example.

The [production scripts](contrib/vm/) include
[container_manager.py](contrib/vm/container_manager.py), which builds and
manages the containers and lists the system packages installed in them.

## License

See the [LICENSE.txt](LICENSE.txt) file for terms and conditions for usage and a
DISCLAIMER OF ALL WARRANTIES.
