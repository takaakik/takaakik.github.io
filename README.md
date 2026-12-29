# GIGO

2014年のOctopress記事を引き継いだJekyllブログです。公開先は
[https://takaakik.github.io/](https://takaakik.github.io/) です。

## 初回セットアップ

macOSではHomebrew版のRuby 3.3を使います。コマンドはリポジトリのルートで実行します。
システムRubyを変更する必要はありません。

```bash
brew install ruby@3.3
export PATH="$(brew --prefix ruby@3.3)/bin:$PATH"
bundle config set --local path vendor/bundle
bundle install
```

依存関係は `Gemfile.lock` で固定しています。LinuxではRuby 3.3とBundler 4.1.4を用意し、
Homebrewの2行を省略してください。

## 記事を書く

`_posts/YYYY-MM-DD-english-slug.md` を作成します。たとえば
`_posts/2026-12-01-swift-notes.md` には次のように書きます。

````markdown
---
layout: post
title: "Swiftのメモ"
date: "2026-12-01T10:00:00+09:00"
lang: ja
---

## サンプル

```swift
print("こんにちは")
```
````

日付とファイル名は日本時間で揃え、英語なら `lang: en` を指定します。
URLは `/blog/2026/12/01/swift-notes/` になります。既存記事の `permalink` は維持してください。
目次、アーカイブ、10件単位の一覧、最新20件のAtomとサイトマップは自動で更新されます。
画像は `images/posts/` に置き、`![説明](/images/posts/example.png)` のように参照します。
公開日時が未来の記事は通常のビルドに含まれません。指定時刻を過ぎた後の再ビルドが必要です。

## プレビューと本番用ビルド

```bash
./tools/preview
```

[ローカルプレビュー](http://127.0.0.1:4000/) を開きます。保存時に再生成されるので、
ブラウザを再読み込みします。終了はCtrl+C、未来の記事も確認する場合は
`./tools/preview --future` を使います。

```bash
export PATH="$(brew --prefix ruby@3.3)/bin:$PATH"  # macOS
JEKYLL_ENV=production bundle exec jekyll build --strict_front_matter
```

出力先は `_site/` です。生成物や `vendor/bundle/` はコミットしません。
ビルドが成功していれば、Faradayの再試行機能についての警告に対してGemを追加する必要はありません。

## 検証

```bash
./tools/check
```

日常の検証です。空の一時ディレクトリに本番設定でビルドし、原稿との対応、リンク、画像などの
参照、一覧の順序、ページ送り、Atom、サイトマップ、公開ファイルと代表的な機密情報のパターンを
調べます。コピーしたサイトで一時的な日本語記事を追加し、1件追加時と次ページ発生時を確認します。
元の原稿と `_site/` は変わりません。外部URLの疎通やすべての機密情報の検出は対象外です。
新しい静的ファイル形式や公開ディレクトリを使う場合は `tools/check.rb` の許可条件と
テスト用コピーの対象も確認してください。

```bash
./tools/check --migration
```

こちらは移行時点専用です。旧45ページ、36記事の本文・日時・タイトル、63コードブロックの
内容と行番号、59画像を旧HTMLと `_migration/baseline.json` に照合します。
2回のビルドで出力ファイルとSHA-256が一致することも確認します。
新記事追加後は固定件数が変わるので、通常の `./tools/check` を使います。
`blog/2014/` は検証用の旧HTMLです。原稿は `_posts/` で管理します。

## 公開手順

1. 作業ブランチでプレビューと `./tools/check` を実行し、記事や画像などの差分を確認します。
2. 意図した変更だけをコミットし、公開承認後に作業ブランチをpushしてプルリクエストを作成します。
3. GitHub Actions の **Verify GIGO** が成功したことを確認し、レビュー後に `master` にマージします。
4. GitHubの **Settings → Pages** で公開元を **Deploy from a branch** の `master`、`/(root)`
   に設定する想定です。初回は実際の設定を確認してください。公開元への反映後、Pagesのビルド結果、
   記事URL、トップページ、`/atom.xml`、`/sitemap.xml` を確認します。

`.github/workflows/verify.yml` はpushとプルリクエストで検証だけを実行します。
手動実行の `migration` を選ぶと固定データの照合も行います。検証失敗時のマージを防ぐには
リポジトリ側で必須チェックを設定してください。検証自体にデプロイ権限はありません。
