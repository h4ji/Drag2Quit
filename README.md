<p align="center">
  <img src="Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Hold the red close button and drag it all the way left to quit the app.
</p>
<p align="center" dir="ltr">
  <a href="README.zh-Hans.md">简体中文</a> ·
  <a href="docs/README.zh-Hant.md">繁體中文</a> ·
  <a href="README.md"><strong>English</strong></a> ·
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
  <img src="docs/images/TapDragQuit.webp" width="80%" alt="Hold the red close button and drag it all the way left to quit the app.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#download-and-install"><strong>Download and install</strong></a> &nbsp;·&nbsp;
  <a href="#build-from-source">Build from source</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Report an issue</a>
</p>

## Why Drag2Quit?

1. On macOS, clicking the red button closes the window, but the app can keep running. One look at that row of little dots in the Dock and I have to tidy it up. (This has absolutely, positively nothing to do with my Mac having only 8 GB of RAM. 😭)

2. Quitting an app on a Mac with a touchscreen is a pain. Drag2Quit makes it a single gesture.

3. Drag2Quit is **free and open source**. On my Mac, it averages about **14 MB** of memory in the background and uses almost no CPU when idle. It runs on macOS 14 or later, supports 17 interface languages and is built with Swift, AppKit and SwiftUI. It uses [Sparkle](https://sparkle-project.org/) for updates.

## Features

- **Drag to quit (default)** — Hold the red button, drag it to the end of the track and release. Changed your mind? Let go partway to cancel.
- **Hover to reveal a quit button** — Move the pointer over the three window controls in the top left. A fourth, purple button pops up. Click it to quit.
- **Make it yours** — Adjust the drag distance, return the pointer to its starting position after a drag or exclude specific apps.
- **Swap close and quit button (experimental)** — Click the leftmost button to quit the app and use the quit gesture to close the window.
- **Software Update** — Drag2Quit checks for updates every two weeks by default. Choose an interval of 1, 7, 14 or 30 days in Settings, or select Never to disable both automatic checks and downloads. Check manually from the menu bar or opt into automatic downloads and installation in Settings.

## Download and install

1. Check [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) for a ZIP or DMG. Extract the ZIP or open the DMG and drag `Drag2Quit.app` into Applications. If you only have the source code, [build the app first](#build-from-source).
2. Open Drag2Quit. Try clicking, dragging and cancelling in the sample window before granting access.
3. Click **Open Settings**. In **Privacy & Security**, enable Drag2Quit under **Accessibility** or **Device Control & Data Access**. If it’s missing, click **+** and select the copy you just opened.
4. Once the status reads **Active**, try the gesture in an app other than Finder. Drag2Quit skips Finder by default.

Drag2Quit uses the macOS Accessibility API to locate the active window’s native close button. The button must be visible and enabled. Apps can still prompt you to save changes when you quit.

## Build from source

Use a Mac with Xcode, Swift 6 and the macOS 26.1 SDK or later. Quit any running copy of Drag2Quit, then run these commands from the repository root.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

The script creates `Drag2Quit.app` in the repository root and uses an Apple Development certificate when available. Set `SIGN_IDENTITY` to choose a specific identity. Without a development certificate, the script uses ad hoc signing. You can also select it explicitly with `SIGN_IDENTITY=- ./scripts/build.sh`. After an ad hoc rebuild, macOS may ask for Accessibility access again.

<details>
<summary>Project layout and process communication</summary>

- [Sources/Drag2Quit](Sources/Drag2Quit) contains the entry point, menu bar and localization code. `WindowControls/` handles window monitoring, gestures and button rendering. `Settings/` contains the settings UI and interactive preview. Translations live in `Resources/`.
- [Tests/Drag2QuitTests](Tests/Drag2QuitTests) contains the Swift Testing suite.
- [Packaging](Packaging) holds the app metadata and icon. [scripts](scripts) contains the app and DMG build scripts.

The main process handles the menu bar, Accessibility status and window actions. Opening settings starts the same executable with `--settings`. The processes exchange preferences, permission status and button images through anonymous pipes. The settings process exits when its window closes.

</details>

## Contributing

When [reporting an issue](https://github.com/h4ji/Drag2Quit/issues), include your macOS version, target app, gesture mode and steps to reproduce. Redact personal information from screenshots.

Run the test command above before submitting changes. For gesture changes, check clicks, drags, cancellation and screen edges in both the preview and a real window. See the [release guide](docs/RELEASE.md) for DMG testing, signing, notarization and publishing.

## License

[MIT](LICENSE) © 2026 h4ji
