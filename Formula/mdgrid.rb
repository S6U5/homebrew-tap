# Written by scripts/bump.sh from the release v0.9.0 of S6U5/mdgrid. Run the script instead of editing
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
      url "https://github.com/S6U5/mdgrid/releases/download/v0.9.0/mdgrid-v0.9.0-aarch64-apple-darwin.tar.gz"
      sha256 "e252bb28a19615b4db69e09b0825b61e8b0f8adce96ace66bce5a967e3f6e9aa"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.9.0/mdgrid-v0.9.0-x86_64-apple-darwin.tar.gz"
      sha256 "146724d2d6dc8caa5b9504d322becd3cc1822a1a9afd5b9a93fbbe376bbbeef3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.9.0/mdgrid-v0.9.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "26dc4a74bb5efdf00f3590193cb237dbe0c3442799dae75086d11fd108271cef"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.9.0/mdgrid-v0.9.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "1d643daf49d977ac71b06d48240a8011a98baf08843963c638b50e6e7543fcb7"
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
