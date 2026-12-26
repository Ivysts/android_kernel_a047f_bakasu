# Upstream sync and releases

## What it checks
Daily at 06:00 UTC, against the version files on `BASE_BRANCH` (`perf-exynos850`):
- BakaSU: the newest upstream commit, recorded in `bakasu/version.txt`.
- SuSFS: the version on `gki-android12-5.10`, against `susfs/version.txt`.

Manual runs have a `dry_run` option that only reports. PR creation needs
"Allow GitHub Actions to create and approve pull requests" in Settings > Actions > General.

## PRs and CI
PRs opened with `GITHUB_TOKEN` do not trigger other workflows. For that, add a `SYNC_TOKEN`
secret (GitHub App token or PAT with contents and pull request write access) and give the
build workflow a `pull_request` trigger; `build.yml` currently runs only by manual dispatch.

## Sync pre-releases
Each new sync PR also gets a notes-only pre-release (`bakasu-sync-<commit>` or `susfs-drift-v<version>`).
A newer sync PR closes the older open one for the same component.
Nothing is built. If the tag already exists, no release is created. Closing the PR does not delete it.

## Releases
Push a tag such as `v1-o2-20261226` on `perf-exynos850`, or dispatch "Release -O2 kernel".
Releases are always pre-releases. After on-device checks, untick "Set as a pre-release" by hand.
The build produces `Image` and an AnyKernel3 zip, not `boot.img` or an Odin `.tar`.

`bakasu/version.txt` only records a version. The release build uses `BAKASU_REF` in `release.yml`.
Change `BASE_BRANCH` at the top of `upstream-sync.yml` if `perf-exynos850` is merged or renamed.

## Rollback
Keep the `BLK_WBT` (`0b6205fc`) zip offline and flash it from recovery if the `-O2` build fails.
Nothing reverts to it automatically. To publish it, dispatch the release workflow with
`ref=0b6205fc`, a tag such as `v1-wbt-rollback`, and `allow_non_o2` on.
Actions artifacts expire, so keep a local copy.
