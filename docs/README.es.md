<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Mantén pulsado el botón rojo de cierre, arrástralo hasta el extremo izquierdo y suéltalo para salir de la app.
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md">한국어</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.es.md"><strong>Español</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Mantén pulsado el botón rojo de cierre, arrástralo hasta el extremo izquierdo y suéltalo para salir de la app.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#descarga-e-instalación"><strong>Descarga e instalación</strong></a> &nbsp;·&nbsp;
  <a href="#compilar-desde-el-código-fuente">Compilar desde el código fuente</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Informar de un problema</a>
</p>

## ¿Por qué Drag2Quit?

1. En macOS, hacer clic en el botón rojo cierra la ventana, pero la app puede seguir abierta. En cuanto veo esa fila de puntitos en el Dock, me entran ganas de poner orden. (Te aseguro que no tiene nada, pero nada que ver con que mi Mac solo tenga 8 GB de memoria. 😭)

2. Salir del todo de una app en un Mac con pantalla táctil puede ser un suplicio. Con Drag2Quit basta con deslizar el dedo hacia la izquierda.

3. Drag2Quit es **gratis y de código abierto**. En mi Mac usa una media de **14 MB** de memoria en segundo plano y apenas consume CPU en reposo. Funciona en macOS 14 o posterior, ofrece 17 idiomas y utiliza Swift, AppKit y SwiftUI y [Sparkle](https://sparkle-project.org/) para las actualizaciones.

## Funciones

- **Arrastrar (por omisión)** — Arrastra el botón rojo hasta el final de la guía y suéltalo. ¿Has cambiado de idea? Suéltalo a medio camino para cancelar.
- **Pasar el cursor** — Pasa el cursor por los tres botones de la esquina superior izquierda de la ventana. Aparecerá un cuarto botón de color morado. Haz clic en él para salir de la app.
- **A tu gusto** — Ajusta la distancia de arrastre, haz que el puntero vuelva al punto de partida al terminar o excluye las apps que quieras.
- **Intercambiar Cerrar y Salir (Experimental)** — Un clic en el botón del extremo izquierdo sale de la app y el gesto de salida cierra la ventana.

## Descarga e instalación

1. Si hay un ZIP o DMG en [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases), ábrelo y arrastra `Drag2Quit.app` a Aplicaciones. Si solo tienes el código fuente, [compila primero la app](#compilar-desde-el-código-fuente).
2. Abre Drag2Quit. Puedes practicar cómo hacer clic, arrastrar y cancelar en la ventana de ejemplo antes de conceder acceso.
3. Haz clic en **Abrir Ajustes**. En **Privacidad y seguridad**, activa Drag2Quit en **Accesibilidad** o **Control del dispositivo y acceso a los datos**. Si no figura en la lista, pulsa **+** y selecciona la copia que acabas de abrir.
4. Cuando el estado sea **Activo**, prueba el gesto en una app distinta de Finder. Drag2Quit omite Finder por omisión.

Drag2Quit usa la API de accesibilidad de macOS para localizar el botón de cierre nativo de la ventana activa. Debe estar visible y habilitado. Al salir, la app puede pedirte que guardes los cambios.

## Compilar desde el código fuente

Necesitas Xcode, Swift 6 y el SDK de macOS 26.1 o posterior. Sal de Drag2Quit y ejecuta estos comandos en la raíz del repositorio.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

El script crea `Drag2Quit.app` en la raíz y usa un certificado Apple Development si está disponible. Puedes elegir la identidad con `SIGN_IDENTITY`. Sin certificado, usa una firma ad hoc. También puedes elegirla con `SIGN_IDENTITY=- ./scripts/build.sh`. Tras recompilar, macOS puede volver a pedir permiso de accesibilidad.

<details>
<summary>Estructura del proyecto y comunicación entre procesos</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) contiene la barra de menús y la localización. `WindowControls/` gestiona ventanas, gestos y botones. `Settings/` incluye los ajustes y la vista previa interactiva, y `Resources/` las traducciones. Las pruebas están en [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), los metadatos y el icono en [Packaging](../Packaging) y los scripts de compilación en [scripts](../scripts).

El proceso principal gestiona la barra de menús, los permisos y las acciones de ventana. Al abrir los ajustes se inicia el mismo ejecutable con `--settings`. Los procesos intercambian preferencias, estado de permisos e imágenes de botones por canales anónimos. El proceso de ajustes termina al cerrar su ventana.

</details>

## Cómo contribuir

Al [informar de un problema](https://github.com/h4ji/Drag2Quit/issues), indica la versión de macOS, la app, el modo y los pasos para reproducirlo. Oculta los datos personales de las capturas.

Ejecuta las pruebas antes de enviar cambios. Si modificas los gestos, comprueba los clics, el arrastre, la cancelación y los bordes de pantalla en la vista previa y en una ventana real. Consulta [docs/RELEASE.md](RELEASE.md) para las pruebas del DMG, la firma, la notarización y la publicación.

## Licencia

[MIT](../LICENSE) © 2026 h4ji
