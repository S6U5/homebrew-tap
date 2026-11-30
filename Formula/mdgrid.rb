# Written by scripts/bump.sh from the release v0.8.0 of S6U5/mdgrid. Run the script instead of editing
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
      url "https://github.com/S6U5/mdgrid/releases/download/v0.8.0/mdgrid-v0.8.0-aarch64-apple-darwin.tar.gz"
      sha256 "d4956d911b180475f24ba18d98acb5cbdc122ef9eec3984b1371d710bc9a3a09"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.8.0/mdgrid-v0.8.0-x86_64-apple-darwin.tar.gz"
      sha256 "9227c54f1ad9b9240a5585adc7f3c3283c685162eb4cb76c380fdf496f7a09ad"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.8.0/mdgrid-v0.8.0-aarch64-unknown-linux-gnu.tar.gz"
      sha256 "340aeefb6db7dd8446af3c8f9e50ad7d8ecb6a5639b2c5aef4bd7dcc4d90187c"
    end
    on_intel do
      url "https://github.com/S6U5/mdgrid/releases/download/v0.8.0/mdgrid-v0.8.0-x86_64-unknown-linux-gnu.tar.gz"
      sha256 "e0ae51da1140db1ebca56d0c4844bc630df0c48458af34d6dae1bb698bc9a303"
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
