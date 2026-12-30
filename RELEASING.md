# Releasing SageMathCell

A new SageMath release may require changes to SageMathCell, so we check
compatibility and publish a GitHub release manually. GitHub Actions then
builds, tests, and publishes the Docker image.

## Versioning

The first two numbers give the SageMath version. The third is the
SageMathCell revision. Start at zero for each new SageMath version and
increment the revision for each subsequent release using that version.

For example, [SageMathCell 11.0.0](https://github.com/sagemath/sagecell/releases/tag/11.0.0)
was the first release using SageMath 11.0. A fix would be `11.0.1`.

We publish images to `ghcr.io/sagemath/sagecell` with the following tags.

| Docker tag | Meaning |
| --- | --- |
| `11.0.0` | This exact release. Treat the full version tag as permanent. |
| `11.0` | The latest SageMathCell revision for SageMath 11.0. |
| `latest` | Updated only if this is GitHub's latest release when the workflow runs. |

If we ever release `10.10.1` after `11.0.0`, `latest` should stay at `11.0.0`.

## Preparing a release

1. If upgrading SageMath, update the `sagemath/sagemath` tag in the
   [Dockerfile](Dockerfile).
2. Build and run the image from the repository root.

   ```bash
   docker build -t sagecell:local .
   docker run --rm -p 127.0.0.1:8888:8888 sagecell:local
   ```

3. Try SageMathCell at <http://127.0.0.1:8888/>. Press `Ctrl-C` to stop
   the server.
4. Commit any changes and push them to `master`.

Optionally, run [Build and publish Docker image](https://github.com/sagemath/sagecell/actions/workflows/docker.yml)
manually on `master`. Enter the proposed three-part version in
**Optional release version to validate**.
Leave **Publish test image to GHCR** unchecked unless you want to update
the `test` image. A manual run never publishes release tags.

## Publishing a release

Open [New release](https://github.com/sagemath/sagecell/releases/new).
GitHub uses separate fields for the tag and the title. Enter both by hand,
replacing `11.0.0` with the new version.

| Field | Example |
| --- | --- |
| Choose a tag | Enter `11.0.0` without a leading `v` and select **Create new tag**. |
| Target | `master` |
| Release title | `SageMathCell 11.0.0` |
| Describe this release | Briefly summarize the change, e.g. “Switch to SageMath 11.0.” |
| This is a pre-release | Unchecked |
| Set as latest release | Checked for a normal release |

Click **Publish release** to trigger the [workflow](.github/workflows/docker.yml).
Pushing a Git tag alone does not trigger it.

## Checking the release

Open [Actions](https://github.com/sagemath/sagecell/actions/workflows/docker.yml)
and find the run for the new release. The workflow compares the SageMath
version in the image with the first two numbers of the Git tag. It then
starts the server and checks that `2^10` returns `1024`, i.e. that the server
actually performs a computation and uses SageMath preparser.

In **Publish Docker image**, verify that all expected tags were pushed
with the same digest.

If the workflow fails, the GitHub release still exists. Check which tags
were pushed before retrying. A rerun builds the same tagged commit.
If a published image needs a fix, increment the revision and make a new
release.
