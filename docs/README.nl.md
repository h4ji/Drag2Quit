<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Houd de rode sluitknop ingedrukt, sleep hem helemaal naar links en laat los om de app te stoppen.
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.es.md">Español</a> ·
  <a href="README.it.md">Italiano</a><br>
  <a href="README.pt.md">Português</a> ·
  <a href="README.ru.md">Русский</a> ·
  <a href="README.nl.md"><strong>Nederlands</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Houd de rode sluitknop ingedrukt, sleep hem helemaal naar links en laat los om de app te stoppen.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#downloaden-en-installeren"><strong>Downloaden en installeren</strong></a> &nbsp;·&nbsp;
  <a href="#bouwen-vanuit-de-broncode">Bouwen vanuit de broncode</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Probleem melden</a>
</p>

## Waarom Drag2Quit?

1. Een klik op de rode knop sluit in macOS het venster, maar de app kan gewoon blijven draaien. Zodra ik dat rijtje stippen in het Dock zie, wil ik opruimen. (Dat heeft écht helemaal niets te maken met de 8 GB geheugen van mijn Mac. 😭)

2. Op een Mac met aanraakscherm is het een heel gedoe om een app helemaal te stoppen. Met Drag2Quit hoef je alleen maar naar links te vegen.

3. Drag2Quit is **gratis en open source**. Op mijn Mac gebruikt de app op de achtergrond gemiddeld **14 MB** geheugen en in rust nauwelijks processortijd. Drag2Quit werkt vanaf macOS 14, is beschikbaar in 17 talen en gebruikt Swift, AppKit en SwiftUI en [Sparkle](https://sparkle-project.org/) voor updates.

## Functies

- **Slepen (standaard)** — Sleep de rode knop naar het einde van de baan en laat los. Toch van gedachten veranderd? Laat halverwege los om te annuleren.
- **Aanwijzen** — Beweeg de aanwijzer over de drie knoppen linksboven in het venster. Er verschijnt een vierde, paarse knop. Klik erop om de app te stoppen.
- **Naar wens instellen** — Pas de sleepafstand aan, laat de aanwijzer na het slepen terugkeren naar het beginpunt of sluit bepaalde apps uit.
- **Verwissel sluiten en stoppen (Experimenteel)** — Met een klik op de meest linkse knop stop je de app. Met het oorspronkelijke stopgebaar sluit je het venster.

## Downloaden en installeren

1. Staat er een ZIP of DMG op [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases)? Open deze en sleep `Drag2Quit.app` naar de map Apps. Heb je alleen de broncode, [bouw dan eerst de app](#bouwen-vanuit-de-broncode).
2. Open Drag2Quit. Je kunt klikken, slepen en annuleren in het voorbeeldvenster voordat je toegang geeft.
3. Klik op **Open instellingen**. Geef Drag2Quit onder **Privacy en beveiliging** toegang bij **Toegankelijkheid** of **Apparaatbeheer en gegevenstoegang**. Ontbreekt de app, klik dan op **+** en kies het exemplaar dat je net hebt geopend.
4. Probeer het gebaar in een andere app dan de Finder zodra de status **Actief** is. Drag2Quit slaat de Finder standaard over.

Drag2Quit gebruikt de toegankelijkheids-API van macOS om de standaard sluitknop van het actieve venster te vinden. De knop moet zichtbaar en ingeschakeld zijn. Bij het stoppen kan de app nog steeds vragen of je wijzigingen wilt bewaren.

## Bouwen vanuit de broncode

Je hebt Xcode, Swift 6 en de SDK voor macOS 26.1 of nieuwer nodig. Stop Drag2Quit en voer de volgende opdrachten uit in de hoofdmap van de repository.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Het script maakt `Drag2Quit.app` in de hoofdmap en gebruikt indien beschikbaar een Apple Development-certificaat. Kies een identiteit met `SIGN_IDENTITY`. Zonder certificaat gebruikt het script een ad-hocondertekening. Je kunt die ook kiezen met `SIGN_IDENTITY=- ./scripts/build.sh`. Na het opnieuw bouwen kan macOS weer om toegang tot toegankelijkheidsfuncties vragen.

<details>
<summary>Projectstructuur en communicatie tussen processen</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) bevat de menubalk en lokalisatie. `WindowControls/` verzorgt vensters, gebaren en knoppen. `Settings/` bevat de instellingen en de interactieve voorvertoning, `Resources/` de vertalingen. De tests staan in [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), de metadata en het symbool in [Packaging](../Packaging) en de bouwscripts in [scripts](../scripts).

Het hoofdproces beheert de menubalk, toegangsrechten en vensteracties. Als je de instellingen opent, start hetzelfde programma met `--settings`. De processen wisselen voorkeuren, toegangsstatus en knopafbeeldingen uit via anonieme pipes. Het instellingenproces stopt als het venster sluit.

</details>

## Bijdragen

Vermeld bij een [probleemmelding](https://github.com/h4ji/Drag2Quit/issues) de macOS-versie, app, modus en stappen om het probleem te reproduceren. Maak persoonlijke gegevens onleesbaar op schermafbeeldingen.

Voer de tests uit voordat je wijzigingen indient. Test bij gewijzigde gebaren klikken, slepen, annuleren en de schermranden in de voorvertoning en in een echt venster. Zie [docs/RELEASE.md](RELEASE.md) voor het testen van de DMG, ondertekening, notarisatie en publicatie.

## Licentie

[MIT](../LICENSE) © 2026 h4ji
