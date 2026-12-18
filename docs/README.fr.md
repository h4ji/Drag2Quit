<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Maintenez le bouton rouge de fermeture enfoncé, faites-le glisser tout à gauche et relâchez pour quitter l’app.
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.fr.md"><strong>Français</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Maintenez le bouton rouge de fermeture enfoncé, faites-le glisser tout à gauche et relâchez pour quitter l’app.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#téléchargement-et-installation"><strong>Téléchargement et installation</strong></a> &nbsp;·&nbsp;
  <a href="#compilation-depuis-les-sources">Compilation depuis les sources</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Signaler un problème</a>
</p>

## Pourquoi Drag2Quit ?

1. Sur macOS, un clic sur le bouton rouge ferme la fenêtre, mais l’app peut continuer à tourner. Quand je vois tous ces petits points alignés dans le Dock, j’ai aussitôt envie de faire le ménage. (Ça n’a vraiment, vraiment rien à voir avec les 8 Go de mémoire de mon Mac. 😭)

2. Sur un Mac à écran tactile, quitter complètement une app est un vrai casse-tête. Avec Drag2Quit, un glissement vers la gauche suffit.

3. Drag2Quit est **gratuit et open source**. Sur mon Mac, l’app utilise en moyenne **14 Mo** de mémoire en arrière-plan et sollicite à peine le processeur au repos. Elle fonctionne sous macOS 14 ou ultérieur, propose 17 langues et utilise Swift, AppKit et SwiftUI et [Sparkle](https://sparkle-project.org/) pour les mises à jour.

## Fonctionnalités

- **Glisser (par défaut)** — Faites glisser le bouton rouge jusqu’au bout de la piste, puis relâchez. Vous changez d’avis ? Relâchez en chemin pour annuler.
- **Survol** — Survolez les trois boutons en haut à gauche de la fenêtre. Un quatrième bouton violet apparaît. Cliquez dessus pour quitter l’app.
- **À votre goût** — Réglez la distance de glissement, faites revenir le pointeur à son point de départ après le geste ou excluez certaines apps.
- **Inverser Fermer et Quitter (Expérimental)** — Un clic sur le bouton le plus à gauche quitte l’app. Le geste habituel pour quitter ferme alors la fenêtre.

## Téléchargement et installation

1. Si un ZIP ou un DMG est disponible sur [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases), ouvrez-le et faites glisser `Drag2Quit.app` dans Applications. Si vous ne disposez que des sources, [compilez d’abord l’app](#compilation-depuis-les-sources).
2. Ouvrez Drag2Quit. Testez le clic, le glissement et l’annulation dans la fenêtre de démonstration avant d’accorder l’accès.
3. Cliquez sur **Ouvrir Réglages**. Dans **Confidentialité et sécurité**, autorisez Drag2Quit sous **Accessibilité** ou **Contrôle de l’appareil et accès aux données**. Si l’app ne figure pas dans la liste, cliquez sur **+** et sélectionnez la copie que vous venez d’ouvrir.
4. Une fois le statut **Actif** affiché, essayez le geste dans une autre app que le Finder. Par défaut, Drag2Quit ignore le Finder.

Drag2Quit utilise l’API d’accessibilité de macOS pour repérer le bouton de fermeture natif de la fenêtre active. Ce bouton doit être visible et actif. L’app peut toujours vous proposer d’enregistrer vos modifications avant de quitter.

## Compilation depuis les sources

Installez Xcode, Swift 6 et le SDK macOS 26.1 ou ultérieur. Quittez Drag2Quit, puis exécutez ces commandes à la racine du dépôt.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Le script crée `Drag2Quit.app` à la racine du dépôt et utilise un certificat Apple Development si disponible. Choisissez une identité avec `SIGN_IDENTITY`. Sans certificat, la signature est ad hoc. Vous pouvez aussi la sélectionner avec `SIGN_IDENTITY=- ./scripts/build.sh`. Après recompilation, macOS peut redemander l’accès aux fonctions d’accessibilité.

<details>
<summary>Structure du projet et communication entre processus</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) contient la barre des menus et la localisation. `WindowControls/` gère les fenêtres, les gestes et le dessin des boutons. `Settings/` contient les réglages et l’aperçu interactif, et `Resources/` les traductions. Les tests se trouvent dans [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), les métadonnées et l’icône dans [Packaging](../Packaging), les scripts de compilation dans [scripts](../scripts).

Le processus principal gère la barre des menus, les autorisations et les actions sur les fenêtres. L’ouverture des réglages lance le même exécutable avec `--settings`. Les deux processus échangent préférences, état des autorisations et images des boutons via des tubes anonymes. Le processus des réglages s’arrête à la fermeture de sa fenêtre.

</details>

## Contribuer

Pour [signaler un problème](https://github.com/h4ji/Drag2Quit/issues), indiquez la version de macOS, l’app concernée, le mode et les étapes de reproduction. Masquez les données personnelles sur les captures d’écran.

Exécutez les tests ci-dessus avant de proposer vos modifications. Pour les gestes, vérifiez le clic, le glissement, l’annulation et les bords de l’écran dans l’aperçu et dans une vraie fenêtre. Consultez [docs/RELEASE.md](RELEASE.md) pour les tests du DMG, la signature, la notarisation et la publication.

## Licence

[MIT](../LICENSE) © 2026 h4ji
