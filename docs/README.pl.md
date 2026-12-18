<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Przytrzymaj czerwony przycisk zamykania, przeciągnij go do końca w lewo i puść, aby zakończyć aplikację.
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
  <a href="README.nl.md">Nederlands</a> ·
  <a href="README.pl.md"><strong>Polski</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Przytrzymaj czerwony przycisk zamykania, przeciągnij go do końca w lewo i puść, aby zakończyć aplikację.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#pobieranie-i-instalacja"><strong>Pobieranie i instalacja</strong></a> &nbsp;·&nbsp;
  <a href="#kompilacja-ze-źródeł">Kompilacja ze źródeł</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Zgłoś problem</a>
</p>

## Dlaczego Drag2Quit?

1. W macOS kliknięcie czerwonego przycisku zamyka okno, ale aplikacja może nadal działać. Wystarczy, że zobaczę ten rządek kropek w Docku, a już mam ochotę zrobić porządek. (To naprawdę, ale to naprawdę nie ma nic wspólnego z tym, że mój Mac ma tylko 8 GB pamięci. 😭)

2. Na Macu z ekranem dotykowym zakończenie pracy aplikacji bywa uciążliwe. Z Drag2Quit wystarczy przesunąć palcem w lewo.

3. Drag2Quit to **bezpłatna aplikacja o otwartym kodzie źródłowym**. Na moim Macu zajmuje w tle średnio **14 MB** pamięci, a w spoczynku prawie nie obciąża procesora. Działa w macOS 14 lub nowszym, obsługuje 17 języków i korzysta ze Swift, AppKit i SwiftUI oraz ze [Sparkle](https://sparkle-project.org/) do obsługi uaktualnień.

## Funkcje

- **Przeciąganie (domyślnie)** — Przeciągnij czerwony przycisk do końca prowadnicy i puść. Zmiana planów? Puść w połowie drogi, aby anulować.
- **Wskazanie** — Przesuń wskaźnik nad trzy przyciski w lewym górnym rogu okna. Pojawi się czwarty, fioletowy przycisk. Kliknij go, aby zakończyć aplikację.
- **Dostosuj do siebie** — Ustaw odległość przeciągania, włącz powrót wskaźnika do punktu początkowego po przeciągnięciu lub wyklucz wybrane aplikacje.
- **Zamień przyciski zamykania i kończenia (Eksperymentalne)** — Kliknięcie skrajnego lewego przycisku kończy działanie aplikacji, a dotychczasowy gest zakończenia zamyka okno.

## Pobieranie i instalacja

1. Jeśli w [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) jest dostępny plik ZIP lub DMG, otwórz go i przeciągnij `Drag2Quit.app` do folderu Aplikacje. Jeśli masz tylko kod źródłowy, [najpierw skompiluj aplikację](#kompilacja-ze-źródeł).
2. Otwórz Drag2Quit. Przed przyznaniem dostępu możesz przećwiczyć klikanie, przeciąganie i anulowanie w przykładowym oknie.
3. Kliknij **Otwórz ustawienia**. W sekcji **Prywatność i ochrona** zezwól Drag2Quit na dostęp w części **Dostępność** lub **Sterowanie urządzeniem i dostęp do danych**. Jeśli aplikacji nie ma na liście, kliknij **+** i wskaż otwartą kopię.
4. Gdy pojawi się stan **Aktywne**, wypróbuj gest w aplikacji innej niż Finder. Domyślnie Drag2Quit pomija Findera.

Drag2Quit używa interfejsu dostępności macOS do znalezienia standardowego przycisku zamykania aktywnego okna. Przycisk musi być widoczny i aktywny. Przy kończeniu pracy aplikacja może poprosić o zachowanie zmian.

## Kompilacja ze źródeł

Potrzebujesz Xcode, Swift 6 oraz SDK macOS 26.1 lub nowszego. Zakończ Drag2Quit i wykonaj poniższe polecenia w głównym katalogu repozytorium.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Skrypt tworzy `Drag2Quit.app` w głównym katalogu i korzysta z certyfikatu Apple Development, jeśli jest dostępny. Użyj `SIGN_IDENTITY`, aby wskazać tożsamość. Bez certyfikatu skrypt stosuje podpis ad hoc. Możesz go też wybrać poleceniem `SIGN_IDENTITY=- ./scripts/build.sh`. Po ponownej kompilacji macOS może ponownie poprosić o uprawnienia dostępności.

<details>
<summary>Struktura projektu i komunikacja między procesami</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) zawiera kod paska menu i lokalizacji. `WindowControls/` obsługuje okna, gesty i przyciski. W `Settings/` są ustawienia i interaktywny podgląd, a w `Resources/` tłumaczenia. Testy są w [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), metadane i ikona w [Packaging](../Packaging), a skrypty kompilacji w [scripts](../scripts).

Główny proces zarządza paskiem menu, uprawnieniami i działaniami na oknach. Otwarcie ustawień uruchamia ten sam program z argumentem `--settings`. Procesy wymieniają preferencje, stan uprawnień i obrazy przycisków przez potoki anonimowe. Zamknięcie okna ustawień kończy jego proces.

</details>

## Współpraca

W [zgłoszeniu problemu](https://github.com/h4ji/Drag2Quit/issues) podaj wersję macOS, aplikację, tryb i kroki potrzebne do odtworzenia problemu. Ukryj dane osobowe na zrzutach ekranu.

Przed przesłaniem zmian uruchom testy. Przy zmianach gestów sprawdź klikanie, przeciąganie, anulowanie i krawędzie ekranu w podglądzie i rzeczywistym oknie. Testowanie DMG, podpisywanie, notaryzację i publikację opisano w [docs/RELEASE.md](RELEASE.md).

## Licencja

[MIT](../LICENSE) © 2026 h4ji
