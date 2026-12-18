<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Kırmızı kapatma düğmesini basılı tutup en sola sürükleyin ve uygulamadan çıkmak için bırakın.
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
  <a href="README.pl.md">Polski</a> ·
  <a href="README.tr.md"><strong>Türkçe</strong></a> ·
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
  <img src="images/TapDragQuit.webp" width="80%" alt="Kırmızı kapatma düğmesini basılı tutup en sola sürükleyin ve uygulamadan çıkmak için bırakın.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#i̇ndirme-ve-kurulum"><strong>İndirme ve kurulum</strong></a> &nbsp;·&nbsp;
  <a href="#kaynak-koddan-derleme">Kaynak koddan derleme</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Sorun bildir</a>
</p>

## Neden Drag2Quit?

1. macOS’te kırmızı düğmeye tıklayınca pencere kapanır ama uygulama çalışmaya devam edebilir. Dock’ta yan yana dizilmiş o küçük noktaları görünce içimden hemen ortalığı toplamak geliyor. (Bunun Mac’imin sadece 8 GB belleği olmasıyla hiç ama hiç ilgisi yok. 😭)

2. Dokunmatik ekranlı bir Mac’te uygulamadan tamamen çıkmak tam bir çile. Drag2Quit ile parmağınızı sola kaydırmanız yeterli.

3. Drag2Quit **ücretsiz ve açık kaynaklıdır**. Benim Mac’imde arka planda ortalama **14 MB** bellek kullanıyor ve boştayken işlemciyi neredeyse hiç yormuyor. macOS 14 ve üzeri sürümlerde çalışıyor ve 17 dili destekliyor. Swift, AppKit ve SwiftUI ile geliştirildi ve güncellemeler için [Sparkle](https://sparkle-project.org/) kullanıyor.

## Özellikler

- **Sürükle (varsayılan)** — Kırmızı düğmeyi yolun sonuna kadar sürükleyip bırakın. Vazgeçtiniz mi? İptal etmek için yarı yolda bırakın.
- **Üzerine gel** — İmleci pencerenin sol üst köşesindeki üç düğmenin üzerine getirin. Mor renkli dördüncü bir düğme belirecek. Uygulamadan çıkmak için ona tıklayın.
- **İstediğiniz gibi ayarlayın** — Sürükleme mesafesini değiştirebilir, sürüklemeden sonra imleci başlangıç noktasına döndürebilir veya belirli uygulamaları hariç tutabilirsiniz.
- **Kapat ve çık düğmelerini değiştir (Deneysel)** — En soldaki düğmeye tıklamak uygulamadan çıkar. Önceden çıkış için kullandığınız hareket pencereyi kapatır.

## İndirme ve kurulum

1. [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases) sayfasında ZIP veya DMG varsa açıp `Drag2Quit.app` dosyasını Uygulamalar klasörüne sürükleyin. Yalnızca kaynak kodunuz varsa [önce uygulamayı derleyin](#kaynak-koddan-derleme).
2. Drag2Quit’i açın. İzin vermeden önce örnek pencerede tıklamayı, sürüklemeyi ve iptal etmeyi deneyin.
3. **Ayarları aç** düğmesine tıklayın. **Gizlilik ve Güvenlik** altında **Erişilebilirlik** veya **Aygıt Denetimi ve Veri Erişimi** bölümünde Drag2Quit’e izin verin. Listede yoksa **+** düğmesine tıklayıp az önce açtığınız kopyayı seçin.
4. Durum **Etkin** olduğunda hareketi Finder dışında bir uygulamada deneyin. Drag2Quit varsayılan olarak Finder’ı atlar.

Drag2Quit, etkin pencerenin yerleşik kapatma düğmesini macOS Erişilebilirlik API’si ile bulur. Düğme görünür ve etkin olmalıdır. Çıkarken uygulama değişiklikleri kaydetmenizi isteyebilir.

## Kaynak koddan derleme

Xcode, Swift 6 ve macOS 26.1 veya daha yeni bir SDK gerekir. Drag2Quit’ten çıkıp depo kökünde şu komutları çalıştırın.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Betik kök dizinde `Drag2Quit.app` oluşturur ve varsa Apple Development sertifikasını kullanır. Kimliği `SIGN_IDENTITY` ile seçebilirsiniz. Sertifika yoksa geçici imza kullanılır. Bunu `SIGN_IDENTITY=- ./scripts/build.sh` ile de seçebilirsiniz. Derleme sonrasında macOS yeniden erişilebilirlik izni isteyebilir.

<details>
<summary>Proje yapısı ve süreçler arası iletişim</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) menü çubuğu ve yerelleştirme kodunu içerir. `WindowControls/` pencereleri, hareketleri ve düğmeleri yönetir. `Settings/` ayarları ve etkileşimli önizlemeyi, `Resources/` çevirileri içerir. Testler [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), üst veriler ve simge [Packaging](../Packaging), derleme betikleri [scripts](../scripts) dizinindedir.

Ana süreç menü çubuğunu, izinleri ve pencere işlemlerini yönetir. Ayarlar açıldığında aynı program `--settings` ile başlar. Süreçler tercihleri, izin durumunu ve düğme görsellerini anonim kanallar üzerinden paylaşır. Ayarlar penceresi kapanınca ilgili süreç sona erer.

</details>

## Katkıda bulunma

[Sorun bildirirken](https://github.com/h4ji/Drag2Quit/issues) macOS sürümünü, uygulamayı, modu ve sorunu tekrarlama adımlarını belirtin. Ekran görüntülerindeki kişisel bilgileri gizleyin.

Değişiklik göndermeden önce testleri çalıştırın. Hareketleri değiştirdiyseniz tıklamayı, sürüklemeyi, iptali ve ekran kenarlarını önizlemede ve gerçek bir pencerede sınayın. DMG testi, imzalama, noter onayı ve yayımlama için [docs/RELEASE.md](RELEASE.md) dosyasına bakın.

## Lisans

[MIT](../LICENSE) © 2026 h4ji
