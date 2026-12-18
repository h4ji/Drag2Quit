<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  按住紅色關閉按鈕往左滑，就能快速結束 App。
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md"><strong>繁體中文</strong></a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="按住紅色關閉按鈕往左滑，就能快速結束 App。">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#下載與安裝"><strong>下載與安裝</strong></a> &nbsp;·&nbsp;
  <a href="#從原始碼建置">從原始碼建置</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">回報問題</a>
</p>

## 為什麼使用 Drag2Quit

1. 在 macOS 上，按一下紅色關閉按鈕，視窗關了，App 卻可能還在執行。看著 Dock 裡那一排小點點，我這個 Dock 強迫症又發作了。（絕對絕對不是因為我的 Mac 只有 8 GB 記憶體 😭）

2. 在配備觸控螢幕的 Mac 上，要完全結束一個 App 實在有點麻煩。有了 Drag2Quit，往左一滑就搞定了。

3. Drag2Quit **免費且開放原始碼**。在我的 Mac 上，背景執行時平均使用約 **14 MB** 記憶體，閒置時幾乎不占用 CPU。支援 macOS 14 以上版本，提供 17 種介面語言，採用 Swift、AppKit 和 SwiftUI 開發，使用 [Sparkle](https://sparkle-project.org/) 檢查及安裝更新。

## 功能特色

- **拖移結束**（預設）　按住紅色按鈕，沿著軌道拖到底再放開。臨時改變心意？中途放開就能取消。
- **停留顯示結束按鈕**　把指標移到視窗左上角的三個按鈕上，旁邊就會冒出第四個紫色按鈕。按一下就能結束 App。
- **依習慣調整**　可以調整拖曳距離、讓游標在拖曳後回到起點，也可以略過指定的 App。
- **對調關閉與結束按鈕 (實驗功能)** — 啟用後，按一下最左邊的按鈕會結束 App，原本用來結束 App 的手勢則會關閉視窗。

## 下載與安裝

1. 若 [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) 提供 ZIP 或 DMG，請下載並開啟，將 `Drag2Quit.app` 拖到「應用程式」。若只有原始碼，請先[建置 App](#從原始碼建置)。
2. 開啟 Drag2Quit。授權前就能在範例視窗試用點按、拖曳與取消操作。
3. 按一下「開啟系統設定」，在「隱私權與安全性」的「輔助使用」或「裝置控制與資料取用」中允許 Drag2Quit。若清單中沒有它，請按 **+** 選取剛開啟的 App。
4. 狀態顯示「執行中」後，請在 Finder 以外的 App 試用手勢。Drag2Quit 預設會略過 Finder。

Drag2Quit 透過 macOS 輔助使用 API 找到目前視窗的原生關閉按鈕。按鈕必須看得見且可操作。結束 App 時，App 仍可詢問是否要儲存變更。

## 從原始碼建置

需要 Xcode、Swift 6 和 macOS 26.1 或更新版本的 SDK。結束 Drag2Quit 後，在儲存庫根目錄執行以下指令。

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

腳本會在根目錄產生 `Drag2Quit.app`，優先使用 Apple Development 憑證簽署。可用 `SIGN_IDENTITY` 指定憑證。沒有開發憑證時會採用臨時簽署，也可以執行 `SIGN_IDENTITY=- ./scripts/build.sh` 主動選用。重新建置後可能需要再次授予輔助使用權限。

<details>
<summary>專案結構與程序間通訊</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) 包含選單列和在地化程式碼。`WindowControls/` 負責視窗監控、手勢和按鈕繪製，`Settings/` 包含設定和互動預覽，`Resources/` 儲存翻譯。測試位於 [Tests/Drag2QuitTests](../Tests/Drag2QuitTests)，App 資訊與圖示位於 [Packaging](../Packaging)，建置腳本位於 [scripts](../scripts)。

主程序管理選單列、權限和視窗操作。開啟設定時會以 `--settings` 啟動同一個執行檔。兩個程序透過匿名管道交換偏好設定、權限狀態和按鈕影像。關閉設定視窗後，設定程序隨即結束。

</details>

## 參與貢獻

[回報問題](https://github.com/h4ji/Drag2Quit/issues)時，請附上 macOS 版本、目標 App、手勢模式和重現步驟。分享螢幕截圖前請遮住個人資訊。

提交變更前請執行上述測試。若有修改手勢，請在範例視窗和實際視窗測試點按、拖曳、取消與螢幕邊緣的行為。DMG 測試、簽署、公證與發佈流程請參閱 [docs/RELEASE.md](RELEASE.md)。

## 授權條款

[MIT](../LICENSE) © 2026 h4ji
