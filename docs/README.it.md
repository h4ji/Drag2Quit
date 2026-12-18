<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Tieni premuto il pulsante rosso di chiusura, trascinalo fino in fondo a sinistra e rilascialo per uscire dall’app.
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
  <a href="README.it.md"><strong>Italiano</strong></a><br>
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Tieni premuto il pulsante rosso di chiusura, trascinalo fino in fondo a sinistra e rilascialo per uscire dall’app.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#download-e-installazione"><strong>Download e installazione</strong></a> &nbsp;·&nbsp;
  <a href="#compilazione-dai-sorgenti">Compilazione dai sorgenti</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Segnala un problema</a>
</p>

## Perché Drag2Quit?

1. Su macOS un clic sul pulsante rosso chiude la finestra, ma l’app può restare aperta. Appena vedo quella fila di puntini nel Dock, mi viene voglia di fare ordine. (Giuro che il fatto che il mio Mac abbia solo 8 GB di memoria non c’entra proprio niente. 😭)

2. Uscire del tutto da un’app su un Mac con schermo touch è un’impresa. Con Drag2Quit basta far scorrere il dito verso sinistra.

3. Drag2Quit è **gratuita e open source**. Sul mio Mac usa in media **14 MB** di memoria in background e a riposo impegna a malapena la CPU. Funziona su macOS 14 e versioni successive, è disponibile in 17 lingue e usa Swift, AppKit e SwiftUI e [Sparkle](https://sparkle-project.org/) per gli aggiornamenti.

## Funzioni principali

- **Trascinamento (predefinito)** — Trascina il pulsante rosso fino alla fine della guida e rilascialo. Hai cambiato idea? Rilascialo a metà strada per annullare.
- **Passaggio** — Passa il puntatore sui tre pulsanti in alto a sinistra nella finestra. Comparirà un quarto pulsante viola. Fai clic per uscire dall’app.
- **Come preferisci** — Regola la distanza di trascinamento, fai tornare il puntatore al punto di partenza dopo il gesto o escludi alcune app.
- **Inverti Chiudi ed Esci (Sperimentale)** — Un clic sul pulsante più a sinistra fa uscire dall’app e il gesto di uscita chiude la finestra.

## Download e installazione

1. Se è disponibile un ZIP o un DMG su [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases), aprilo e trascina `Drag2Quit.app` in Applicazioni. Se hai solo i sorgenti, [compila prima l’app](#compilazione-dai-sorgenti).
2. Apri Drag2Quit. Prima di concedere l’accesso puoi provare il clic, il trascinamento e l’annullamento nella finestra di esempio.
3. Fai clic su **Apri Impostazioni**. In **Privacy e sicurezza**, abilita Drag2Quit in **Accessibilità** o **Controllo dispositivo e accesso ai dati**. Se manca, fai clic su **+** e scegli la copia appena aperta.
4. Quando lo stato diventa **Attivo**, prova il gesto in un’app diversa dal Finder. Per impostazione predefinita, Drag2Quit ignora il Finder.

Drag2Quit usa l’API di accessibilità di macOS per individuare il pulsante di chiusura nativo della finestra attiva. Il pulsante deve essere visibile e abilitato. All’uscita l’app può ancora chiederti di salvare le modifiche.

## Compilazione dai sorgenti

Servono Xcode, Swift 6 e l’SDK di macOS 26.1 o successivo. Esci da Drag2Quit ed esegui questi comandi nella cartella principale del repository.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Lo script crea `Drag2Quit.app` nella cartella principale e usa un certificato Apple Development, se disponibile. Scegli l’identità con `SIGN_IDENTITY`. In assenza di certificato usa la firma ad hoc, selezionabile anche con `SIGN_IDENTITY=- ./scripts/build.sh`. Dopo una nuova compilazione macOS potrebbe richiedere di nuovo il permesso di accessibilità.

<details>
<summary>Struttura del progetto e comunicazione tra processi</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) contiene la barra dei menu e la localizzazione. `WindowControls/` gestisce finestre, gesti e pulsanti. `Settings/` contiene impostazioni e anteprima interattiva, `Resources/` le traduzioni. I test sono in [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), i metadati e l’icona in [Packaging](../Packaging) e gli script di compilazione in [scripts](../scripts).

Il processo principale gestisce barra dei menu, permessi e azioni sulle finestre. Aprendo le impostazioni si avvia lo stesso eseguibile con `--settings`. I processi scambiano preferenze, stato dei permessi e immagini dei pulsanti tramite pipe anonime. Il processo delle impostazioni termina alla chiusura della finestra.

</details>

## Come contribuire

Quando [segnali un problema](https://github.com/h4ji/Drag2Quit/issues), indica versione di macOS, app, modalità e passaggi per riprodurlo. Oscura i dati personali nelle schermate.

Esegui i test prima di inviare modifiche. Se modifichi i gesti, verifica clic, trascinamento, annullamento e bordi dello schermo nell’anteprima e in una finestra reale. Consulta [docs/RELEASE.md](RELEASE.md) per i test del DMG, la firma, l’autenticazione e la pubblicazione.

## Licenza

[MIT](../LICENSE) © 2026 h4ji
