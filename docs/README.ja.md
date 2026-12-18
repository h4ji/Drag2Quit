<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  赤い閉じるボタンを押したまま左端までドラッグして放すと、アプリをすぐに終了できます。
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md"><strong>日本語</strong></a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.it.md">Italiano</a><br>
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.nl.md">Nederlands</a> ·
  <a href="README.pl.md">Polski</a> ·
  <a href="README.tr.md">Türkçe</a> ·
  <a href="README.ar.md">العربية</a> ·
  <a href="README.hi.md">हिन्दी</a> ·
  <a href="README.id.md">Bahasa Indonesia</a>
</p>
<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-black?style=flat-square&logo=apple">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-orange?style=flat-square&logo=swift">
  <a href="../LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-8554D8?style=flat-square"></a>
</p>
<p align="center">
  <img src="images/TapDragQuit.webp" width="80%" alt="赤い閉じるボタンを押したまま左端までドラッグして放すと、アプリをすぐに終了できます。">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#ダウンロードとインストール"><strong>ダウンロードとインストール</strong></a> &nbsp;·&nbsp;
  <a href="#ソースからビルド">ソースからビルド</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">問題を報告</a>
</p>

## Drag2Quit を使う理由

1. macOS では赤いボタンをクリックしてウインドウを閉じても、アプリが動き続けることがあります。Dock に小さな点がずらっと並んでいると、つい全部消したくなるんです。（うちの Mac のメモリが 8 GB しかないからじゃありません。絶対に。😭）

2. タッチスクリーンで Mac を操作していると、アプリを完全に終了するのはひと苦労。Drag2Quit なら指を左に滑らせるだけです。

3. Drag2Quit は**無料のオープンソースアプリ**です。私の Mac ではバックグラウンドでのメモリ使用量は平均約 **14 MB** で、待機中は CPU をほとんど使いません。macOS 14 以降で動作し、表示言語は 17 言語から選べます。Swift、AppKit、SwiftUI で開発し、アップデートには [Sparkle](https://sparkle-project.org/) を使用しています。

## 主な機能

- **ドラッグで終了**（デフォルト）　赤いボタンを押したままレールの端までドラッグして放します。気が変わったら、途中で放せばキャンセルできます。
- **ホバーで終了ボタンを表示**　ウインドウ左上の 3 つのボタンにポインタを重ねると、紫色の 4 つ目のボタンが現れます。クリックするとアプリが終了します。
- **好みに合わせて調整**　ドラッグの距離を変えたり、ドラッグ後にポインタを始点に戻したり、特定のアプリを対象から外したりできます。
- **閉じるボタンと終了ボタンを入れ替える（実験的機能）**　左端のボタンをクリックするとアプリが終了し、終了用のジェスチャでウインドウが閉じます。

## ダウンロードとインストール

1. [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) に ZIP または DMG があれば、ダウンロードして開き、`Drag2Quit.app` を「アプリケーション」にドラッグします。ソースコードしかない場合は、先に[ビルド](#ソースからビルド)してください。
2. Drag2Quit を開きます。アクセスを許可する前でも、サンプルウインドウでクリック、ドラッグ、キャンセルを試せます。
3. 「システム設定を開く」をクリックします。「プライバシーとセキュリティ」の「アクセシビリティ」または「デバイス制御とデータアクセス」で Drag2Quit を許可します。一覧にない場合は **+** をクリックして、先ほど開いたアプリを選択します。
4. ステータスが「有効」になったら、Finder 以外のアプリでジェスチャを試してください。 初期設定では Finder は対象外です。

Drag2Quit は macOS のアクセシビリティ API を使って、アクティブなウインドウの標準の閉じるボタンを検出します。ボタンが表示され、操作できる必要があります。終了時にはアプリから変更の保存を求められることがあります。

## ソースからビルド

Xcode、Swift 6、macOS 26.1 以降の SDK が必要です。起動中の Drag2Quit を終了し、リポジトリのルートで次のコマンドを実行します。

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

スクリプトはリポジトリのルートに `Drag2Quit.app` を作成し、Apple Development 証明書があれば署名に使います。証明書は `SIGN_IDENTITY` で指定できます。開発用証明書がない場合はアドホック署名を使います。`SIGN_IDENTITY=- ./scripts/build.sh` で明示的に指定することもできます。アドホック署名で再ビルドした場合、アクセシビリティの許可を再度求められることがあります。

<details>
<summary>プロジェクト構成とプロセス間通信</summary>

- [Sources/Drag2Quit](../Sources/Drag2Quit) にはエントリーポイント、メニューバー、ローカライズのコードがあります。`WindowControls/` はウインドウの監視、ジェスチャの認識、ボタンの描画を担当します。`Settings/` には設定画面と操作できるプレビューが、`Resources/` には翻訳が入っています。
- [Tests/Drag2QuitTests](../Tests/Drag2QuitTests) には Swift Testing を使ったテストがあります。
- [Packaging](../Packaging) にはアプリのメタデータとアイコンが、[scripts](../scripts) にはアプリと DMG のビルドスクリプトがあります。

メインプロセスはメニューバー、アクセス権の状態、ウインドウ操作を管理します。設定を開くと、同じ実行ファイルが `--settings` 付きで起動します。両プロセスは匿名パイプを介して設定、権限の状態、ボタン画像をやり取りします。設定ウインドウを閉じると設定プロセスも終了します。

</details>

## 開発への参加

[問題を報告する](https://github.com/h4ji/Drag2Quit/issues)際は、macOS のバージョン、対象のアプリ、ジェスチャのモード、再現手順をお知らせください。スクリーンショットの個人情報は隠してください。

変更を提出する前に、上記のテストコマンドを実行してください。ジェスチャを変更した場合は、プレビューと実際のウインドウの両方で、クリック、ドラッグ、キャンセル、画面端での動作を確認してください。DMG のテスト、署名、公証、公開については[リリースガイド](RELEASE.md)をご覧ください。

## ライセンス

[MIT](../LICENSE) © 2026 h4ji
