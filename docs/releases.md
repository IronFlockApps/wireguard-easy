# Releasing wireguard-easy

The GitHub repository tracks the IronFlock app version in `VERSION`. The initial
value is the existing IronFlock release, `15.5.0b`, written as `15.5.0`. Merging the setup PR records
that baseline. The first patch, minor and major releases are therefore
`15.5.1`, `15.6.0` and `16.0.0` respectively.

The version is the app's own. The bundled wg-easy version is `WG_EASY_VERSION` in
the `Dockerfile`.

## Configure trusted publishing once

In the app's settings in IronFlock Cloud, an account with DEVELOP and RELEASE on
the app registers `IronFlockApps/wireguard-easy` as a GitHub trusted publisher.
Choose **CI images only (no build device)**. Restrict the workflow to
`.github/workflows/release.yml` and the ref to `refs/heads/main`.

CI uses its GitHub OIDC identity to resolve the app key. No IronFlock key is
stored in GitHub.

## Open a PR

Run these commands from a clean checkout with Git, GitHub CLI (`gh auth login`),
Python 3 and `just` installed. Commit the feature work first.

| Command | Result |
| --- | --- |
| `just merge` or `just merge "PR title"` | Open or update the feature PR, wait for its checks, then squash-merge it into main. |
| `just release-patch` | Increment the patch version and open a release PR. |
| `just release-minor` | Increment the minor version and reset the patch to zero. |
| `just release-major` | Increment the major version and reset the minor and patch to zero. |

A release recipe on current `main` creates a `release/vX.Y.Z` branch. On a
feature branch it adds the version commit to that branch. Keep the recipe
running. It waits for the PR checks on that commit, squash-merges under the
release title and follows the release workflow.

CI builds the app's images for `linux/amd64` and `linux/arm64` from the merged commit, pushes
them to the app's IronFlock staging registry and publishes their digests with
the checked-out README and templates as version `X.Y.Z`. After IronFlock confirms
that release, CI creates the annotated Git tag `vX.Y.Z` on the same commit.

If a job fails, choose **Re-run failed jobs** on that release run. It retries the
failed step for the same commit and version.
