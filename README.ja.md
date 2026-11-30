# S6U5 の Homebrew の tap

[English](README.md)

```sh
brew install s6u5/tap/mdgrid
```

[mdgrid](https://github.com/S6U5/mdgrid) は、Markdown のノートのフォルダを端末の中で表にして開き、フロントマターを並べ替えたり、絞り込んだり、直したりできる道具です。この formula は、mdgrid の GitHub のリリースにあるビルド済みのバイナリを入れます。対応するのは macOS(Apple シリコンと Intel)と Linux(x86_64 と arm64)です。man ページと、bash・zsh・fish の補完も一緒に入ります。手元でビルドはしません。

新しい版は `brew upgrade` で入ります。リリースからたいてい6時間以内に tap へ届きます。

## 新しい版が届くまで

Bump のワークフローが6時間おきに mdgrid の最新のリリースを見に行きます。新しい版の formula にする前に、アーカイブを1つずつ2つの方法で確かめます。

1. `gh release verify-asset`: そのリリースに入っていたファイルであること。mdgrid のリリースは後から差し替えられない設定(immutable)で、中身の一覧には GitHub が署名しています。
2. `gh attestation verify`: mdgrid のリリースのワークフローが、そのタグから作ったファイルであること。v0.8.0 より後のリリースで確かめます(v0.8.0 までは、ワークフローがビルドに署名する前に出したものです)。

そのあと Test のワークフローが、macOS と Linux で新しい formula を入れて `brew test` を回します。これが通ってはじめて、formula を `main` に push します。

2つの署名はどちらも鍵を使いません。GitHub が Sigstore で署名します。このリポにも mdgrid にも、トークンや鍵は預けていません。どのジョブも GitHub がそのジョブだけに出す短い命のトークンを使い、書き込めるのは formula を push するジョブだけです。ワークフローが使う action は、`.github/workflows/actions.lock` でコミットに固めています。

## 自分で確かめる

```sh
gh release verify-asset v0.9.0 mdgrid-v0.9.0-aarch64-apple-darwin.tar.gz --repo S6U5/mdgrid
gh attestation verify mdgrid-v0.9.0-aarch64-apple-darwin.tar.gz --repo S6U5/mdgrid \
  --signer-workflow S6U5/mdgrid/.github/workflows/release.yml --source-ref refs/tags/v0.9.0
```

## formula の手入れ

公開リポで 60 日のあいだ動きが無いと、GitHub は予定の実行を止めます。mdgrid のリリースがそれだけ空いたら、Actions の画面で Bump を有効に戻し、手で1回走らせます。

`scripts/bump.sh [タグ]` が同じ確かめをして `Formula/mdgrid.rb` を書きます。URL とハッシュは手で直しません。手元で試すときは、`Formula/` を `$(brew --repository)/Library/Taps/s6u5/homebrew-tap/` に写して、`brew install s6u5/tap/mdgrid`・`brew test s6u5/tap/mdgrid`・`brew audit --strict --online s6u5/tap/mdgrid` を回します。
