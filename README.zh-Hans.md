<p align="center">
  <img src="Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  按住红色关闭按钮左滑来快速退出应用。
</p>
<p align="center" dir="ltr">
  <a href="README.zh-Hans.md"><strong>简体中文</strong></a> ·
  <a href="docs/README.zh-Hant.md">繁體中文</a> ·
  <a href="README.md">English</a> ·
  <a href="docs/README.ja.md">日本語</a> ·
  <a href="docs/README.ko.md">한국어</a> ·
  <a href="docs/README.de.md">Deutsch</a> ·
  <a href="docs/README.fr.md">Français</a> ·
  <a href="docs/README.es.md">Español</a> ·
  <a href="docs/README.it.md">Italiano</a><br>
  <a href="docs/README.pt.md">Português</a> ·
  <a href="docs/README.ru.md">Русский</a> ·
  <a href="docs/README.nl.md">Nederlands</a> ·
  <a href="docs/README.pl.md">Polski</a> ·
  <a href="docs/README.tr.md">Türkçe</a> ·
  <a href="docs/README.ar.md">العربية</a> ·
  <a href="docs/README.hi.md">हिन्दी</a> ·
  <a href="docs/README.id.md">Bahasa Indonesia</a>
</p>
<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-black?style=flat-square&logo=apple">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-orange?style=flat-square&logo=swift">
  <a href="LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-8554D8?style=flat-square"></a>
</p>
<p align="center">
  <img src="docs/images/TapDragQuit.webp" width="80%" alt="拖动模式下，将红色关闭按钮拖到轨道左端的退出按钮">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a>　·　
  <a href="#下载与安装"><strong>下载与安装</strong></a>　·　
  <a href="#从源码构建">从源码构建</a>　·　
  <a href="https://github.com/h4ji/Drag2Quit/issues">反馈问题</a>
</p>

## 为什么用 Drag2Quit

1. 在 macOS 上，点了红色关闭按钮，窗口关了，应用却可能还在运行。看着 Dock 里那一排小点点，我这个 Dock 强迫症又犯了。（绝对绝对不是因为我的 Mac 只有 8 GB 内存 😭）

2. 而且在触控屏的mac 上下彻底 退出 Mac 的应用简直是灾难，这个软件可以很轻松的解决需求.

3. Drag2Quit **免费开源**。在我的 Mac 上，后台运行时平均占用约 **14 MB** 内存，空闲时几乎不占用 CPU。它支持 macOS 14 及以上版本，提供 17 种界面语言，使用 Swift、AppKit 和 SwiftUI 开发，通过 [Sparkle](https://sparkle-project.org/) 检查和安装更新。

## 功能亮点

- **拖动退出**（默认）　按住红色按钮，沿轨道拖到底再松开。半路反悔了？松手就能取消。
- **悬停退出**　把指针移到窗口左上角的三个按钮上，第四颗紫色按钮就会冒出来。点一下，退出应用。
- **按习惯调整**　可以调节拖动距离、让指针在拖动后回到起点，也可以跳过指定的应用。
- **交换关闭和退出按钮**（实验功能）　开启后，点按最左侧按钮会退出应用，原来的退出手势则会关闭窗口。
- **软件更新**　默认每两周检查一次，可在设置中选择每天、每周、每两周、每 30 天或「从不」。选择「从不」会同时关闭自动下载安装。可在菜单栏手动检查，也可以在设置中开启自动下载并安装。

## 下载与安装

1. 如果 [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) 提供了 ZIP 或 DMG，下载并打开它，把 `Drag2Quit.app` 拖进「应用程序」。也可以直接[从源码构建](#从源码构建)。
2. 打开 Drag2Quit。授权前就可以在示例窗口里试试点按、拖动和取消。
3. 点按「打开系统设置」，在「隐私与安全性」的「辅助功能」或「设备控制与数据访问」中允许 Drag2Quit 控制窗口。如果列表中没有它，点按 **+**，选择刚打开的那份应用。
4. 状态变为「运行中」后，找个应用试试吧。记得避开访达，Drag2Quit 默认会跳过它。

Drag2Quit 通过 macOS 辅助功能 API 定位当前窗口的原生关闭按钮。按钮必须可见且可用。退出应用时，如果有未保存的更改，应用仍可提示你保存。

## 从源码构建

需要安装 Xcode、Swift 6 和 macOS 26.1 或更高版本的 SDK。先退出正在运行的 Drag2Quit，再在仓库根目录执行以下命令。

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

脚本会在仓库根目录生成 `Drag2Quit.app`，优先使用 Apple Development 证书签名。可通过 `SIGN_IDENTITY` 指定证书。没有开发证书时，脚本会使用临时签名，也可以执行 `SIGN_IDENTITY=- ./scripts/build.sh` 主动选择临时签名。重新构建后，macOS 可能要求你再次授予辅助功能权限。

<details>
<summary>项目结构与进程通信</summary>

- [Sources/Drag2Quit](Sources/Drag2Quit) 包含应用入口、菜单栏和本地化代码。`WindowControls/` 负责窗口监听、手势识别和按钮绘制，`Settings/` 包含设置界面和交互预览，`Resources/` 存放翻译。
- [Tests/Drag2QuitTests](Tests/Drag2QuitTests) 包含 Swift Testing 测试。
- [Packaging](Packaging) 存放应用元数据和图标，[scripts](scripts) 包含应用和 DMG 构建脚本。

主进程负责菜单栏、权限状态和窗口操作。打开设置时，主进程用 `--settings` 参数启动同一个可执行文件。两个进程通过匿名管道交换偏好设置、权限状态和按钮图像。关闭设置窗口后，设置进程随即退出。

</details>

## 参与贡献

[反馈问题](https://github.com/h4ji/Drag2Quit/issues)时，请附上 macOS 版本、目标应用、手势模式和复现步骤。分享截图前请遮住个人信息。

提交改动前请运行上面的测试命令。若修改了手势，请在示例窗口和真实窗口中分别测试点按、拖动、取消以及靠近屏幕边缘时的表现。有关 DMG 测试、签名、公证和发布的说明，请参阅[发布指南](docs/RELEASE.md)。

## 许可证

[MIT](LICENSE) © 2026 h4ji
