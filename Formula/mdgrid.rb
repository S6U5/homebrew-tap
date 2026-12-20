# Written by scripts/bump.sh from the release v0.11.0 of S6U5/mdgrid. Run the script instead of editing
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
      url "https://github.com/S6U5/mdgrid/releases/download/v0.11.0/mdgrid-v0.11.0-aarch64-apple-darwin.tar.gz"
      sha256 "42665d284493882e2714fd428e5424833611e74d2ca4f04a042d7e6e065262b2"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.11.0/mdgrid-v0.11.0-x86_64-apple-darwin.tar.gz"
      sha256 "02569b1469b4baa2b4729cb140dac415eb8002f7649f1de1a9aa0ac8c9dc377a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.11.0/mdgrid-v0.11.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "4f984bad95fc3d17b7da030a12ef3f2464528e8cc2acb67935099c06e5de91bf"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.11.0/mdgrid-v0.11.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "958688025357473e67563b43c1499b6e885b2e67da3460d9c956d1e6d4a0d2bf"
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
