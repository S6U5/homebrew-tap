# Written by scripts/bump.sh from the release v0.10.0 of S6U5/mdgrid. Run the script instead of editing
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
      url "https://github.com/S6U5/mdgrid/releases/download/v0.10.0/mdgrid-v0.10.0-aarch64-apple-darwin.tar.gz"
      sha256 "04a9edb3a326942665c9605faafb08fdedb7f69184c68101937b28fbf8006c21"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.10.0/mdgrid-v0.10.0-x86_64-apple-darwin.tar.gz"
      sha256 "e7cc90cfaec48117117a05435f862ec665e8cf45a35025668227029c9ae21de3"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.10.0/mdgrid-v0.10.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "2b6d506d3746a04ba7474e8e38e98989bf46998bd8f6d74eb03cd823fb195f68"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.10.0/mdgrid-v0.10.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "ec4edfb5a86c47a355453956312f485bf7e47a13e8dc466057a942aba203ffa9"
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
