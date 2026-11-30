#!/usr/bin/env bash
# Point Formula/mdgrid.rb at a release of S6U5/mdgrid: the latest one, or the tag given as $1.
#
# Each archive is downloaded and checked before its hash goes into the formula:
#   1. it is an asset of that release (the attestation GitHub signs for an immutable release);
#   2. it was built from that tag by mdgrid's release workflow (the build provenance that workflow
#      signs; releases after v0.8.0, since v0.8.0 and older came out before it).
# Both checks are keyless (Sigstore through GitHub). This script holds no key or token of its own;
# gh only needs read access to a public repository.
#
# Writes changed=true|false and version=<version> to $GITHUB_OUTPUT when it is set.
set -euo pipefail

repo=S6U5/mdgrid
formula=Formula/mdgrid.rb
targets="aarch64-apple-darwin x86_64-apple-darwin aarch64-unknown-linux-gnu x86_64-unknown-linux-gnu"
last_without_provenance=0.8.0

# True when version $1 is higher than version $2.
newer() {
  [ "$1" != "$2" ] && [ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" = "$1" ]
}

output() {
  if [ -n "${GITHUB_OUTPUT:-}" ]; then
    printf 'changed=%s\nversion=%s\n' "$1" "$2" >> "$GITHUB_OUTPUT"
  fi
}

cd "$(dirname "$0")/.."

tag=${1:-$(gh release view --repo "$repo" --json tagName --jq .tagName)}
if ! printf '%s' "$tag" | grep -Eq '^v[0-9]+\.[0-9]+\.[0-9]+$'; then
  echo "not a release tag: $tag" >&2
  exit 1
fi
version=${tag#v}

current=""
if [ -f "$formula" ]; then
  current=$(sed -n 's|^ *url "https://github.com/.*/releases/download/v\([0-9.]*\)/.*|\1|p' "$formula" | head -n 1)
fi
if [ "$current" = "$version" ]; then
  echo "the formula is already at mdgrid $version"
  output false "$version"
  exit 0
fi
if [ -n "$current" ] && ! newer "$version" "$current"; then
  echo "$tag is not newer than $current in the formula" >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
sums="$work/sums"
: > "$sums"

for target in $targets; do
  name="mdgrid-$tag-$target.tar.gz"
  file="$work/$name"
  gh release download "$tag" --repo "$repo" --pattern "$name" --dir "$work"
  gh release verify-asset "$tag" "$file" --repo "$repo"
  if newer "$version" "$last_without_provenance"; then
    gh attestation verify "$file" --repo "$repo" \
      --signer-workflow "$repo/.github/workflows/release.yml" \
      --source-ref "refs/tags/$tag" \
      --deny-self-hosted-runners
  fi
  if command -v sha256sum > /dev/null; then
    sum=$(sha256sum "$file" | cut -d ' ' -f 1)
  else
    sum=$(shasum -a 256 "$file" | cut -d ' ' -f 1)
  fi
  printf '%s %s\n' "$target" "$sum" >> "$sums"
done

sum_of() {
  awk -v t="$1" '$1 == t { print $2 }' "$sums"
}

url() {
  printf 'https://github.com/%s/releases/download/%s/mdgrid-%s-%s.tar.gz' "$repo" "$tag" "$tag" "$1"
}

mkdir -p "$(dirname "$formula")"
cat > "$formula" << EOF
# Written by scripts/bump.sh from the release $tag of $repo. Run the script instead of editing
# the version, the URLs or the hashes by hand.
class Mdgrid < Formula
  desc "Browse and edit Markdown frontmatter as a table in the terminal"
  homepage "https://s6u5.github.io/mdgrid/"
  license any_of: ["MIT", "Apache-2.0"]

  livecheck do
    url :stable
    strategy :github_latest
  end

  on_macos do
    on_arm do
      url "$(url aarch64-apple-darwin)"
      sha256 "$(sum_of aarch64-apple-darwin)"
    end
    on_intel do
      url "$(url x86_64-apple-darwin)"
      sha256 "$(sum_of x86_64-apple-darwin)"
    end
  end

  on_linux do
    on_arm do
      url "$(url aarch64-unknown-linux-gnu)"
      sha256 "$(sum_of aarch64-unknown-linux-gnu)"
    end
    on_intel do
      url "$(url x86_64-unknown-linux-gnu)"
      sha256 "$(sum_of x86_64-unknown-linux-gnu)"
    end
  end

  def install
    bin.install "mdgrid"
    man1.install "mdgrid.1"
    bash_completion.install "completions/mdgrid.bash" => "mdgrid"
    zsh_completion.install "completions/mdgrid.zsh" => "_mdgrid"
    fish_completion.install "completions/mdgrid.fish"
  end

  test do
    assert_match "mdgrid #{version}", shell_output("#{bin}/mdgrid --version")
    (testpath/"notes/a.md").write "---\nstatus: open\n---\n# A\n"
    assert_match "open", shell_output("#{bin}/mdgrid --print #{testpath}/notes")
  end
end
EOF

echo "the formula now points at mdgrid $version"
output true "$version"
