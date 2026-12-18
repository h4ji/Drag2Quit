<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  빨간 닫기 버튼을 누른 채 왼쪽 끝까지 드래그한 다음 놓으면 앱이 바로 종료됩니다.
</p>
<p align="center" dir="ltr">
  <a href="../README.zh-Hans.md">简体中文</a> ·
  <a href="README.zh-Hant.md">繁體中文</a> ·
  <a href="../README.md">English</a> ·
  <a href="README.ja.md">日本語</a> ·
  <a href="README.ko.md"><strong>한국어</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="빨간 닫기 버튼을 누른 채 왼쪽 끝까지 드래그한 다음 놓으면 앱이 바로 종료됩니다.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#다운로드-및-설치"><strong>다운로드 및 설치</strong></a> &nbsp;·&nbsp;
  <a href="#소스에서-빌드">소스에서 빌드</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">문제 신고</a>
</p>

## Drag2Quit을 사용하는 이유

1. macOS에서 빨간 버튼을 클릭하면 윈도우는 닫혀도 앱은 계속 실행될 수 있어요. Dock에 작은 점들이 줄지어 있는 걸 보면 또 하나하나 정리하고 싶어지죠. (제 Mac의 메모리가 8 GB밖에 안 돼서 그런 건 절대, 절대 아니에요. 😭)

2. 터치스크린으로 Mac을 쓸 때는 앱을 완전히 종료하는 게 꽤 번거로워요. Drag2Quit을 쓰면 왼쪽으로 한 번 밀면 돼요.

3. Drag2Quit은 **무료 오픈 소스 앱**입니다. 제 Mac에서는 백그라운드에서 메모리를 평균 약 **14 MB** 사용하고 대기 중에는 CPU를 거의 쓰지 않습니다. macOS 14 이상에서 17개 언어를 지원하며 Swift, AppKit, SwiftUI로 만들었으며 업데이트에는 [Sparkle](https://sparkle-project.org/)을 사용합니다.

## 주요 기능

- **드래그로 종료하기(기본값)** — 빨간 버튼을 누른 채 트랙 끝까지 드래그한 다음 놓으세요. 마음이 바뀌었다면 중간에 놓기만 하면 취소됩니다.
- **포인터를 올려 종료 버튼 보기** — 윈도우 왼쪽 위의 버튼 세 개에 포인터를 올리면 네 번째 보라색 버튼이 나타납니다. 클릭하면 앱이 종료됩니다.
- **내게 맞게 설정하기** — 드래그 거리를 조절하거나 드래그 후 포인터를 시작점으로 되돌릴 수 있습니다. 특정 앱을 제외할 수도 있습니다.
- **닫기와 종료 버튼 바꾸기 (실험 기능)** — 맨 왼쪽 버튼을 클릭하면 앱이 종료되고 기존 종료 동작으로 윈도우를 닫을 수 있습니다.

## 다운로드 및 설치

1. [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases)에 ZIP 또는 DMG가 있으면 다운로드해 열고 `Drag2Quit.app`을 응용 프로그램 폴더로 드래그하세요. 소스 코드만 있다면 먼저 [앱을 빌드하세요](#소스에서-빌드).
2. Drag2Quit을 여세요. 권한을 허용하기 전에 예제 윈도우에서 클릭, 드래그, 취소를 연습할 수 있습니다.
3. **시스템 설정 열기** 버튼을 클릭하세요. **개인정보 보호 및 보안**의 **손쉬운 사용** 또는 **기기 제어 및 데이터 접근**에서 Drag2Quit을 허용하세요. 목록에 없다면 **+** 버튼으로 방금 연 앱을 선택하세요.
4. 상태가 **실행 중**으로 바뀌면 Finder가 아닌 다른 앱에서 동작을 확인하세요. 기본 설정에서는 Finder가 제외됩니다.

Drag2Quit은 macOS 손쉬운 사용 API로 활성 윈도우의 기본 닫기 버튼을 찾습니다. 버튼이 보이고 활성화되어 있어야 합니다. 앱 종료 시 변경 사항을 저장할지 묻는 메시지가 표시될 수 있습니다.

## 소스에서 빌드

Xcode, Swift 6, macOS 26.1 이상 SDK가 필요합니다. 실행 중인 Drag2Quit을 종료한 다음 저장소 루트에서 아래 명령을 실행하세요.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

스크립트는 저장소 루트에 `Drag2Quit.app`을 만들고 Apple Development 인증서가 있으면 서명에 사용합니다. `SIGN_IDENTITY`로 인증서를 지정할 수 있습니다. 인증서가 없으면 임시 서명을 사용하며 `SIGN_IDENTITY=- ./scripts/build.sh` 명령으로 직접 선택할 수도 있습니다. 다시 빌드하면 손쉬운 사용 권한을 다시 허용해야 할 수 있습니다.

<details>
<summary>프로젝트 구조와 프로세스 간 통신</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit)에는 메뉴 막대와 현지화 코드가 있습니다. `WindowControls/`는 윈도우 감지, 동작 처리와 버튼 그리기를 담당합니다. `Settings/`에는 설정과 미리보기가, `Resources/`에는 번역이 있습니다. 테스트는 [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), 메타데이터와 아이콘은 [Packaging](../Packaging), 빌드 스크립트는 [scripts](../scripts)에 있습니다.

메인 프로세스는 메뉴 막대, 권한과 윈도우 동작을 관리합니다. 설정을 열면 같은 실행 파일이 `--settings` 옵션으로 시작됩니다. 두 프로세스는 익명 파이프로 환경설정, 권한 상태와 버튼 이미지를 교환합니다. 설정 창을 닫으면 설정 프로세스도 종료됩니다.

</details>

## 기여하기

[문제를 신고할 때](https://github.com/h4ji/Drag2Quit/issues)는 macOS 버전, 대상 앱, 동작 방식과 재현 절차를 알려 주세요. 스크린샷에서 개인 정보를 가려 주세요.

변경 사항을 제출하기 전에 위 테스트를 실행하세요. 동작을 수정했다면 미리보기와 실제 윈도우에서 클릭, 드래그, 취소와 화면 가장자리 동작을 확인하세요. DMG 테스트, 서명, 공증과 배포 절차는 [docs/RELEASE.md](RELEASE.md) 문서를 참고하세요.

## 라이선스

[MIT](../LICENSE) © 2026 h4ji
