<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Mantenha premido o botão vermelho de fechar, arraste-o até à extremidade esquerda e solte-o para sair da aplicação.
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
  <a href="README.pt.md"><strong>Português</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Mantenha premido o botão vermelho de fechar, arraste-o até à extremidade esquerda e solte-o para sair da aplicação.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#descarga-e-instalação"><strong>Descarga e instalação</strong></a> &nbsp;·&nbsp;
  <a href="#compilar-a-partir-do-código-fonte">Compilar a partir do código fonte</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Comunicar um problema</a>
</p>

## Porquê usar o Drag2Quit?

1. No macOS, um clique no botão vermelho fecha a janela, mas a aplicação pode continuar aberta. Basta ver aquela fila de pontinhos na Dock para me dar vontade de arrumar tudo. (Não tem mesmo, mesmo nada a ver com o facto de o meu Mac só ter 8 GB de memória. 😭)

2. Sair por completo de uma aplicação num Mac com ecrã tátil é uma dor de cabeça. Com o Drag2Quit basta deslizar o dedo para a esquerda.

3. O Drag2Quit é **gratuito e de código aberto**. No meu Mac, usa em média **14 MB** de memória em segundo plano e quase não utiliza o processador em repouso. Funciona no macOS 14 ou posterior, está disponível em 17 idiomas e usa Swift, AppKit e SwiftUI e [Sparkle](https://sparkle-project.org/) para as atualizações.

## Funcionalidades

- **Arrastar (por predefinição)** — Arraste o botão vermelho até ao fim da guia e solte-o. Mudou de ideias? Solte-o a meio para cancelar.
- **Passar o cursor** — Passe o cursor sobre os três botões no canto superior esquerdo da janela. Aparece um quarto botão roxo. Clique nele para sair da aplicação.
- **Ao seu gosto** — Ajuste a distância de arrasto, faça o cursor regressar ao ponto inicial após o gesto ou exclua as aplicações que quiser.
- **Trocar Fechar e Sair (Experimental)** — Um clique no botão mais à esquerda encerra a aplicação e o gesto de saída fecha a janela.

## Descarga e instalação

1. Se houver um ZIP ou DMG em [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases), abra-o e arraste `Drag2Quit.app` para Aplicações. Se só tiver o código fonte, [compile a aplicação](#compilar-a-partir-do-código-fonte).
2. Abra o Drag2Quit. Pode experimentar o clique, o arrasto e o cancelamento na janela de exemplo antes de conceder acesso.
3. Clique em **Abrir Definições**. Em **Privacidade e segurança**, ative o Drag2Quit em **Acessibilidade** ou **Controlo do dispositivo e acesso aos dados**. Se não estiver na lista, clique em **+** e escolha a cópia que acabou de abrir.
4. Quando o estado for **Ativo**, experimente o gesto noutra aplicação que não o Finder. Por predefinição, o Drag2Quit ignora o Finder.

O Drag2Quit usa a API de acessibilidade do macOS para localizar o botão de fechar nativo da janela ativa. O botão tem de estar visível e ativo. Ao sair, a aplicação pode pedir-lhe que guarde as alterações.

## Compilar a partir do código fonte

Precisa do Xcode, do Swift 6 e do SDK do macOS 26.1 ou posterior. Saia do Drag2Quit e execute estes comandos na raiz do repositório.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

O script cria `Drag2Quit.app` na raiz e usa um certificado Apple Development se estiver disponível. Escolha a identidade com `SIGN_IDENTITY`. Sem certificado, é usada uma assinatura ad hoc, que também pode selecionar com `SIGN_IDENTITY=- ./scripts/build.sh`. Após a recompilação, o macOS pode voltar a pedir autorização de acessibilidade.

<details>
<summary>Estrutura do projeto e comunicação entre processos</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) contém a barra de menus e a localização. `WindowControls/` gere janelas, gestos e botões. `Settings/` inclui as definições e a pré-visualização interativa e `Resources/` as traduções. Os testes estão em [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), os metadados e o ícone em [Packaging](../Packaging) e os scripts de compilação em [scripts](../scripts).

O processo principal gere a barra de menus, as permissões e as ações nas janelas. Ao abrir as definições, o mesmo executável inicia-se com `--settings`. Os processos trocam preferências, estado das permissões e imagens dos botões através de canais anónimos. O processo das definições termina ao fechar a janela.

</details>

## Como contribuir

Ao [comunicar um problema](https://github.com/h4ji/Drag2Quit/issues), indique a versão do macOS, a aplicação, o modo e os passos para reproduzir o problema. Oculte os dados pessoais nas capturas de ecrã.

Execute os testes antes de enviar alterações. Se alterar os gestos, verifique o clique, o arrasto, o cancelamento e as margens do ecrã na pré-visualização e numa janela real. Consulte [docs/RELEASE.md](RELEASE.md) para testar o DMG, assinar, obter a autenticação da Apple e publicar.

## Licença

[MIT](../LICENSE) © 2026 h4ji
