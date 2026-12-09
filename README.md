# Native Shell publisher

Release builds run on GitHub-hosted runners in this repository. Source tags belong to the corresponding longbridge repository. Build artifacts and logs belong to the publisher run.

| Workflow | Source | Destination |
| --- | --- | --- |
| `nsh.yml` | longbridge/nsh | Six desktop archives, components, SDKs and installers in longbridge/nsh Releases |
| `nsh-web-play.yml` | longbridge/nsh | `nsh-web-play.tar.gz`, a stable release's WebAssembly player, in its longbridge/nsh Release (called by `nsh.yml`) |
| `nsh-website.yml` | longbridge/nsh | nsh.dev on this repository's GitHub Pages: every release from v0.2.0 and main; the version menu lists main and the newest patch of each minor from v0.5 |
| `nsh-homebrew.yml` | longbridge/nsh | `Formula/nsh.rb` in longbridge/homebrew-tap for the latest published stable release |
| `nsh-crates.yml` | longbridge/nsh | crates.io, including the separate GPUI workspace |
| `gpui-kit.yml` | longbridge/gpui-kit | crates.io |
| `release-gpui-shell.yml` | longbridge/gpui-kit | GPUI Shell binaries for macOS (arm64 and x86_64), Linux and Windows, checksums and installer in the GPUI Kit release |
| `gpui-fast.yml` | longbridge/gpui-fast | crates.io after release validation |
| `gpui-pre.yml` | longbridge/gpui-kit snapshot tooling | gpui-pre crates on crates.io, Mondays at 00:00 UTC |

Pushing a version tag to a source repository dispatches its workflow here. NSH tags dispatch both distribution and crate publication. All six platform builds must succeed before the stable draft is created in longbridge/nsh. Publish that draft there to refresh nightly and update the Homebrew tap: the source repository dispatches `nsh.yml` with `nightly`, which also runs `nsh-homebrew.yml`. To retry the tap alone, run `gh workflow run nsh-homebrew.yml -R native-shell/publisher -f tag=vX.Y.Z`. Publisher independently checks longbridge/nsh main every day at 18:30 UTC (02:30 the next day in Singapore). It builds a nightly whenever the current nightly tag points to a different commit or is absent.

nsh.dev never builds a release's WebAssembly player: it unpacks the `nsh-web-play.tar.gz` published with the release, so a site change only rebuilds pages. To attach the player to a release that lacks it, run `gh workflow run nsh-web-play.yml -R native-shell/publisher -f tag=vX.Y.Z -f upload=true`.

To build NSH main and inspect the artifacts without publishing, run:

```sh
gh workflow run nsh.yml -R native-shell/publisher
```

To rehearse an existing NSH crate release, run:

```sh
gh workflow run nsh-crates.yml -R native-shell/publisher -f tag=vX.Y.Z -f dry-run=true
```

For a manual release or retry, select the workflow under Actions here and enter the source tag. GPUI Fast defaults to rehearsal; clear its dry-run input to publish.

## Credentials and cutover

Set `CARGO_REGISTRY_TOKEN` here with publish access to the listed packages. Set `LONGBRIDGE_RELEASE_TOKEN` here with Contents write access to longbridge/nsh for draft releases, nightly tags and assets, and Contents write access to longbridge/gpui-kit for Shell release assets and source tags. Set `HOMEBREW_TAP_TOKEN` here with Contents write access to longbridge/homebrew-tap. The source repositories use `NATIVE_SHELL_DISPATCH_TOKEN` with Actions write access to this repository to dispatch workflows on main. Direct dispatch here uses the operator's GitHub access.

Configure these secrets, merge the publisher workflows, then merge the source forwarding workflows before creating the next tag. Coordinate the scheduled jobs so only one repository runs each nightly or snapshot publication during cutover.
