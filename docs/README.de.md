<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Halte die rote Schließtaste gedrückt, ziehe sie ganz nach links und lass los, um die App zu beenden.
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.de.md"><strong>Deutsch</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Halte die rote Schließtaste gedrückt, ziehe sie ganz nach links und lass los, um die App zu beenden.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#download-und-installation"><strong>Download und Installation</strong></a> &nbsp;·&nbsp;
  <a href="#aus-dem-quellcode-bauen">Aus dem Quellcode bauen</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Problem melden</a>
</p>

## Warum Drag2Quit?

1. Unter macOS schließt ein Klick auf die rote Taste das Fenster, aber die App kann weiterlaufen. Wenn ich die vielen kleinen Punkte im Dock sehe, muss ich sofort aufräumen. (Das hat ganz, ganz sicher nichts damit zu tun, dass mein Mac nur 8 GB RAM hat. 😭)

2. Auf einem Mac mit Touchscreen ist es ziemlich umständlich, eine App ganz zu beenden. Mit Drag2Quit reicht eine einzige Bewegung nach links.

3. Drag2Quit ist **kostenlos und quelloffen**. Auf meinem Mac belegt die App im Hintergrund durchschnittlich etwa **14 MB** Arbeitsspeicher und benötigt im Leerlauf kaum CPU-Leistung. Sie läuft ab macOS 14, unterstützt 17 Sprachen und verwendet Swift, AppKit und SwiftUI sowie [Sparkle](https://sparkle-project.org/) für Updates.

## Funktionen

- **Ziehen (Standard)** — Ziehe die rote Taste bis zum Ende der Leiste und lass los. Doch anders überlegt? Lass einfach vorher los, um abzubrechen.
- **Zeigen** — Bewege den Zeiger über die drei Fenstertasten oben links. Eine vierte, violette Taste erscheint. Klicke darauf, um die App zu beenden.
- **Nach Wunsch anpassen** — Lege die Ziehstrecke fest, lass den Zeiger danach zum Ausgangspunkt zurückkehren oder schließe einzelne Apps aus.
- **Schließen und Beenden tauschen (experimentell)** — Ein Klick auf die Taste ganz links beendet die App. Die bisherige Geste zum Beenden schließt dann das Fenster.

## Download und Installation

1. Sieh unter [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) nach, ob eine ZIP- oder DMG-Datei verfügbar ist. Öffne sie und ziehe `Drag2Quit.app` in den Ordner „Programme“. Falls du nur den Quellcode hast, [baue zuerst die App](#aus-dem-quellcode-bauen).
2. Öffne Drag2Quit. Im Testfenster kannst du das Klicken, Ziehen und Abbrechen schon vor der Freigabe ausprobieren.
3. Klicke auf „Einstellungen öffnen“. Erlaube Drag2Quit unter „Datenschutz & Sicherheit“ den Zugriff im Bereich „Bedienungshilfen“ oder „Gerätesteuerung & Datenzugriff“. Fehlt der Eintrag, klicke auf **+** und wähle die gerade geöffnete App aus.
4. Sobald „Aktiv“ angezeigt wird, probiere die Geste in einer anderen App als dem Finder aus. Drag2Quit überspringt den Finder standardmäßig.

Drag2Quit findet die native Schließtaste des aktiven Fensters über die Bedienungshilfen-API von macOS. Die Taste muss sichtbar und aktiviert sein. Beim Beenden kann dich die App weiterhin fragen, ob du Änderungen sichern möchtest.

## Aus dem Quellcode bauen

Du brauchst Xcode, Swift 6 und das macOS SDK ab Version 26.1. Beende Drag2Quit und führe im Stammverzeichnis des Repositorys die folgenden Befehle aus.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Das Skript erstellt `Drag2Quit.app` im Stammverzeichnis und verwendet nach Möglichkeit ein Apple Development-Zertifikat. Mit `SIGN_IDENTITY` wählst du ein bestimmtes Zertifikat. Ohne Entwicklungszertifikat signiert das Skript die App ad hoc. Das kannst du auch mit `SIGN_IDENTITY=- ./scripts/build.sh` erzwingen. Nach einem erneuten Build mit Ad-hoc-Signatur musst du den Zugriff auf die Bedienungshilfen eventuell erneut erlauben.

<details>
<summary>Projektstruktur und Kommunikation zwischen Prozessen</summary>

- [Sources/Drag2Quit](../Sources/Drag2Quit) enthält den Einstiegspunkt, die Menüleiste und die Lokalisierung. `WindowControls/` übernimmt die Fensterüberwachung, Gestenerkennung und Darstellung der Tasten. In `Settings/` liegen die Einstellungen und die interaktive Vorschau, in `Resources/` die Übersetzungen.
- [Tests/Drag2QuitTests](../Tests/Drag2QuitTests) enthält die Tests mit Swift Testing.
- [Packaging](../Packaging) enthält Metadaten und App-Symbol, [scripts](../scripts) die Skripte zum Erstellen der App und der DMG-Datei.

Der Hauptprozess verwaltet die Menüleiste, den Berechtigungsstatus und die Fensteraktionen. Beim Öffnen der Einstellungen startet dieselbe ausführbare Datei mit `--settings`. Die Prozesse tauschen Einstellungen, Berechtigungsstatus und Tastenbilder über anonyme Pipes aus. Beim Schließen des Einstellungsfensters endet der zugehörige Prozess.

</details>

## Mitwirken

Gib bei einer [Fehlermeldung](https://github.com/h4ji/Drag2Quit/issues) die macOS-Version, die betroffene App, den Gestenmodus und die Schritte zum Reproduzieren an. Mache persönliche Daten auf Bildschirmfotos unkenntlich.

Führe vor dem Einreichen von Änderungen den obigen Testbefehl aus. Wenn du Gesten änderst, prüfe Klicks, Ziehen, Abbrechen und das Verhalten am Bildschirmrand in der Vorschau und in einem echten Fenster. Die [Anleitung zur Veröffentlichung](RELEASE.md) erklärt, wie du das DMG testest und die App signierst, notariell beglaubigen lässt und veröffentlichst.

## Lizenz

[MIT](../LICENSE) © 2026 h4ji
