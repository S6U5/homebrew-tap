# S6U5's Homebrew tap

[日本語](README.ja.md)

```sh
brew install s6u5/tap/mdgrid
```

[mdgrid](https://github.com/S6U5/mdgrid) opens a folder of Markdown notes as a table in the terminal, so you can sort, filter and edit their frontmatter. This formula installs the prebuilt binary from mdgrid's GitHub release on macOS (Apple silicon and Intel) and Linux (x86_64 and arm64), together with the man page and completions for bash, zsh and fish. Nothing is compiled on your machine.

`brew upgrade` picks up new versions. They usually reach the tap within six hours of a release.

## How a new version gets here

The Bump workflow looks at mdgrid's latest release every six hours. Before a version goes into the formula, each archive has to pass two checks:

1. `gh release verify-asset`: the file is an asset of that release. mdgrid's releases are immutable, and GitHub signs a record of what each one contains.
2. `gh attestation verify`: mdgrid's release workflow built the file from that tag. This applies to releases after v0.8.0, which came out before the workflow started signing its builds.

The Test workflow then installs the new formula and runs `brew test` on macOS and Linux. Only after that is the formula pushed to `main`.

Both checks are keyless: GitHub signs them through Sigstore. No token or key is stored in this repository or in mdgrid. Every job uses only the short-lived token GitHub gives it, and only the job that pushes the formula can write. The actions the workflows use are pinned to commits in `.github/workflows/actions.lock`.

## Check an archive yourself

```sh
gh release verify-asset v0.9.0 mdgrid-v0.9.0-aarch64-apple-darwin.tar.gz --repo S6U5/mdgrid
gh attestation verify mdgrid-v0.9.0-aarch64-apple-darwin.tar.gz --repo S6U5/mdgrid \
  --signer-workflow S6U5/mdgrid/.github/workflows/release.yml --source-ref refs/tags/v0.9.0
```

## Maintaining the formula

GitHub pauses scheduled workflows in a public repository after 60 days without activity. If mdgrid goes that long without a release, re-enable Bump on the Actions tab and run it once by hand.

`scripts/bump.sh [tag]` runs the same checks and writes `Formula/mdgrid.rb`. Don't edit the URLs or the hashes by hand. To try the formula locally, copy `Formula/` into `$(brew --repository)/Library/Taps/s6u5/homebrew-tap/` and run `brew install s6u5/tap/mdgrid`, `brew test s6u5/tap/mdgrid` and `brew audit --strict --online s6u5/tap/mdgrid`.
