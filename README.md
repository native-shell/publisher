# Native Shell publisher

Release builds run on GitHub-hosted runners in this repository. Source tags belong to the corresponding longbridge repository. Build artifacts and logs belong to the publisher run.

| Workflow | Source | Destination |
| --- | --- | --- |
| `nsh.yml` | longbridge/nsh | Six desktop archives, components, SDKs and installers in longbridge/nsh Releases |
| `nsh-web-play.yml` | longbridge/nsh | `nsh-web-play.tar.gz`, a stable release's WebAssembly player, in its longbridge/nsh Release (called by `nsh.yml`) |
| `nsh-website.yml` | longbridge/nsh | nsh.dev on this repository's GitHub Pages: every release from v0.2.0 and main; the version menu lists main and the newest patch of each minor from v0.5 |
| `nsh-homebrew.yml` | longbridge/nsh | `Formula/nsh.rb` in longbridge/homebrew-tap for the latest published stable release |
| `nsh-version.yml` | longbridge/nsh | Nothing: checks that the tag is on main or its `release/X.Y` branch, and that the tag and the `nsh-*` requirements match the workspace version (called by `nsh.yml` before the builds and by `nsh-crates.yml`) |
| `nsh-crates.yml` | longbridge/nsh | crates.io, including the separate GPUI workspace |
| `gpui-kit.yml` | longbridge/gpui-kit | crates.io |
| `release-gpui-shell.yml` | longbridge/gpui-kit | GPUI Shell binaries for macOS (arm64 and x86_64), Linux and Windows, checksums and installer in the GPUI Kit release |
| `gpui-fast.yml` | longbridge/gpui-fast | crates.io after release validation |

Pushing a version tag to a source repository dispatches its workflow here. NSH tags dispatch both distribution and crate publication. The stable draft is created in longbridge/nsh before the builds, and each platform's archives go into it as they are built. It is titled "(building)" until all of them are there: do not publish it before. Publish that draft there to refresh nightly and update the Homebrew tap: the source repository dispatches `nsh.yml` with `nightly`, which also runs `nsh-homebrew.yml`. To retry the tap alone, run `gh workflow run nsh-homebrew.yml -R native-shell/publisher -f tag=vX.Y.Z`. Publisher independently checks longbridge/nsh main every day at 18:30 UTC (02:30 the next day in Singapore). It builds a nightly whenever the current nightly tag points to a different commit or is absent.

nsh.dev never builds a release's WebAssembly player: it unpacks the `nsh-web-play.tar.gz` published with the release, so a site change only rebuilds pages. To attach the player to a release that lacks it, run `gh workflow run nsh-web-play.yml -R native-shell/publisher -f tag=vX.Y.Z -f upload=true`.

To build NSH main and inspect the artifacts without publishing, run:

```sh
gh workflow run nsh.yml -R native-shell/publisher
```

To try a change to how the distribution is built, name a branch or commit of longbridge/nsh with `-f ref=<branch>`, and a branch of this repository with `--ref <branch>`. Nothing is published.

Each platform is built in parts on several machines at once and joined by a `package` job (`release-dist.yml`); the `parts` of `nsh.yml`'s matrix say which machine builds what. A source older than `cargo xtask dist --part` (0.12.0 and before) is built whole.

The nightly and these runs also rehearse what only a stable release has: the release notes, the web player and every crate's package. Before tagging, check that the last nightly is green. If GitHub has no Mac for a job, `nsh-nightly-retry.yml` runs it again, for releases too.

An NSH tag releases in this order inside `nsh.yml`: the draft Release in longbridge/nsh, then every platform's binaries into it, then the crates (`nsh-crates.yml`, called as a job; their packages are verified beside the platform builds, before anything is uploaded), and last the release manager writes the notes and publishes the draft. Set `crates-dry-run` on a manual `nsh.yml` run to rehearse the whole order without uploading crates.

If a run built every platform and failed after that, finish the release from its archives. This builds no platform; the archives are kept for 3 days:

```sh
gh workflow run nsh.yml -R native-shell/publisher -f tag=vX.Y.Z -f from-run=<run id>
```

If only the crates fail, retry them alone. This builds no platform, leaves the draft Release as it is and skips the crates already on crates.io:

```sh
gh workflow run nsh-crates.yml -R native-shell/publisher -f tag=vX.Y.Z
```

"Re-run failed jobs" on the `nsh.yml` run keeps the builds too, but uses the workflows as they were when that run started; after a fix here, use the command above.

To rehearse only the crates of an existing NSH tag, run:

```sh
gh workflow run nsh-crates.yml -R native-shell/publisher -f tag=vX.Y.Z -f dry-run=true
```

For a manual release or retry, select the workflow under Actions here and enter the source tag. GPUI Fast defaults to rehearsal; clear its dry-run input to publish.

## Environments

Jobs that use a credential name an environment, and take it from there:

| Environment | Jobs | Protection |
| --- | --- | --- |
| `crates-io` | The upload to crates.io of NSH, GPUI Kit and GPUI Fast | Required reviewers, `main` only |
| `releases` | Draft releases, nightlies, the Homebrew tap, GPUI Shell assets | `main` only: nightlies run unattended |
| `github-pages` | The deployment of nsh.dev | `main` only |

A release waits at its upload until a reviewer approves it on the run's page, or with `gh api`. The packages are built before that, in a job without credentials.

Actions are pinned to commits, with the version in a comment. To raise one, set the commit of the new version's tag (`git ls-remote https://github.com/<owner>/<action>`) and its comment.

## Credentials and cutover

Set `CARGO_REGISTRY_TOKEN` in the `crates-io` environment with publish access to the listed packages. Set `LONGBRIDGE_RELEASE_TOKEN` in the `releases` environment with Contents write access to longbridge/nsh for draft releases, nightly tags and assets, and Contents write access to longbridge/gpui-kit for Shell release assets and source tags. It also needs Contents write access to longbridge/homebrew-tap. The source repositories use `NATIVE_SHELL_DISPATCH_TOKEN` with Actions write access to this repository to dispatch workflows on main. Direct dispatch here uses the operator's GitHub access.

Configure these secrets, merge the publisher workflows, then merge the source forwarding workflows before creating the next tag. Coordinate the scheduled jobs so only one repository runs each nightly or snapshot publication during cutover.
