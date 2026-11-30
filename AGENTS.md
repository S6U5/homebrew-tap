# homebrew-tap

S6U5 の Homebrew の tap(公開リポ)。今は mdgrid の formula だけを置く。

- `Formula/mdgrid.rb` は `scripts/bump.sh` が書く。URL とハッシュを手で直さない。形(livecheck・install・test)を変えるときは、台本の雛形を直してから台本を走らせる。
- 新しい版は Bump のワークフロー(`.github/workflows/bump.yml`)が6時間おきに取りに行く。リリースの証明(`gh release verify-asset`)と、v0.8.0 より後はビルドの証明(`gh attestation verify`)を確かめ、Test のワークフローで入れて試してから main に push する。証明が無い・合わないときは止まる。止まった理由を確かめずに、確かめを外して通さない。
- 公開リポで 60 日のあいだ動きが無いと、GitHub が Bump の予定の実行を止める(mdgrid のリリースが空いたとき)。止まったら Actions の画面で Bump を有効に戻し、手で1回走らせる。
- 鍵とトークンを持たない決まり。書き込みは各ジョブの `GITHUB_TOKEN` だけで、PAT・SSH の鍵・secrets を足さない。
- ワークフローの action は `.github/workflows/actions.lock` で固める(`gh actions-lock`)。`uses:` を足したり変えたりしたら `gh actions-lock` を走らせ、ロックも同じコミットに入れる。
- formula を変えたら、README の「formula の手入れ」の手順で、手元の tap で style・install・test・audit を回す。試したあとは `brew uninstall` と `brew untap s6u5/tap` で片付ける。
- コミットは Conventional Commits(`feat:`・`fix:`・`ci:`・`docs:`)。
