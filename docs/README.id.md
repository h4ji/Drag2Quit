<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  Tekan dan tahan tombol tutup berwarna merah, seret ke ujung kiri, lalu lepaskan untuk keluar dari app.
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
  <a href="README.tr.md">Türkçe</a> ·
  <a href="README.ar.md">العربية</a> ·
  <a href="README.hi.md">हिन्दी</a> ·
  <a href="README.id.md"><strong>Bahasa Indonesia</strong></a>
</p>
<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-black?style=flat-square&logo=apple">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-orange?style=flat-square&logo=swift">
  <a href="../LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-8554D8?style=flat-square"></a>
</p>
<p align="center">
  <img src="images/TapDragQuit.webp" width="80%" alt="Tekan dan tahan tombol tutup berwarna merah, seret ke ujung kiri, lalu lepaskan untuk keluar dari app.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#unduh-dan-instal"><strong>Unduh dan instal</strong></a> &nbsp;·&nbsp;
  <a href="#kompilasi-dari-kode-sumber">Kompilasi dari kode sumber</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">Laporkan masalah</a>
</p>

## Mengapa Drag2Quit?

1. Di macOS, mengeklik tombol merah akan menutup jendela, tetapi app bisa tetap berjalan. Begitu melihat deretan titik kecil di Dock, saya langsung ingin merapikannya. (Sumpah, ini sama sekali bukan karena Mac saya cuma punya memori 8 GB. 😭)

2. Keluar sepenuhnya dari app di Mac dengan layar sentuh itu merepotkan. Dengan Drag2Quit, cukup geser jari ke kiri.

3. Drag2Quit **gratis dan bersumber terbuka**. Di Mac saya, app ini rata-rata menggunakan sekitar **14 MB** memori di latar belakang dan hampir tidak memakai CPU saat menganggur. Drag2Quit berjalan di macOS 14 atau lebih baru dan mendukung 17 bahasa. App ini dibuat dengan Swift, AppKit, dan SwiftUI dan menggunakan [Sparkle](https://sparkle-project.org/) untuk pembaruan.

## Fitur utama

- **Seret (default)** — Seret tombol merah hingga ke ujung jalur, lalu lepaskan. Berubah pikiran? Lepaskan di tengah jalan untuk membatalkan.
- **Arahkan** — Arahkan penunjuk ke tiga tombol di sudut kiri atas jendela. Tombol keempat berwarna ungu akan muncul. Klik tombol itu untuk keluar dari app.
- **Sesuaikan dengan kebiasaan Anda** — Atur jarak seret, kembalikan penunjuk ke titik awal setelah menyeret, atau kecualikan app tertentu.
- **Tukar tombol Tutup dan Keluar (Eksperimental)** — Klik tombol paling kiri untuk keluar dari app. Gerakan yang sebelumnya digunakan untuk keluar kini menutup jendela.

## Unduh dan instal

1. Jika ZIP atau DMG tersedia di [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases), buka berkas tersebut dan seret `Drag2Quit.app` ke folder Aplikasi. Jika hanya ada kode sumber, ikuti petunjuk [kompilasi](#kompilasi-dari-kode-sumber).
2. Buka Drag2Quit. Sebelum memberikan izin, coba klik, seret, dan batalkan gerakan di jendela contoh.
3. Klik **Buka Pengaturan**. Di bagian **Privasi & Keamanan**, aktifkan Drag2Quit di **Aksesibilitas** atau **Kontrol Perangkat & Akses Data**. Jika belum terdaftar, klik **+** dan pilih app yang baru Anda buka.
4. Setelah status berubah menjadi **Aktif**, coba gerakan di app selain Finder. Secara default, Drag2Quit melewati Finder.

Drag2Quit menggunakan API Aksesibilitas macOS untuk menemukan tombol tutup bawaan di jendela aktif. Tombol harus terlihat dan dapat digunakan. Saat Anda keluar, app tetap bisa meminta Anda menyimpan perubahan.

## Kompilasi dari kode sumber

Siapkan Xcode, Swift 6, dan SDK macOS 26.1 atau lebih baru. Keluar dari Drag2Quit, lalu jalankan perintah berikut di direktori utama repositori.

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

Skrip membuat `Drag2Quit.app` di direktori utama dan menggunakan sertifikat Apple Development jika tersedia. Pilih identitas lain dengan `SIGN_IDENTITY`. Tanpa sertifikat, skrip menggunakan tanda tangan ad hoc. Anda juga bisa memilihnya dengan `SIGN_IDENTITY=- ./scripts/build.sh`. Setelah kompilasi ulang, macOS mungkin meminta izin Aksesibilitas lagi.

<details>
<summary>Struktur proyek dan komunikasi antarproses</summary>

[Sources/Drag2Quit](../Sources/Drag2Quit) memuat kode bar menu dan pelokalan. `WindowControls/` menangani jendela, gerakan, dan tombol. `Settings/` berisi pengaturan dan pratinjau interaktif, sedangkan `Resources/` berisi terjemahan. Pengujian ada di [Tests/Drag2QuitTests](../Tests/Drag2QuitTests), metadata dan ikon di [Packaging](../Packaging), serta skrip pembuatan app dan DMG di [scripts](../scripts).

Proses utama mengelola bar menu, izin, dan tindakan jendela. Membuka pengaturan menjalankan berkas yang sama dengan argumen `--settings`. Kedua proses bertukar preferensi, status izin, dan gambar tombol melalui pipa anonim. Proses pengaturan berhenti saat jendelanya ditutup.

</details>

## Kontribusi

[Laporkan masalah](https://github.com/h4ji/Drag2Quit/issues) dengan menyertakan versi macOS, nama app, mode gerakan, dan langkah untuk mengulangi masalah. Samarkan informasi pribadi pada tangkapan layar.

Jalankan pengujian di atas sebelum mengirim perubahan. Jika mengubah gerakan, uji klik, seret, pembatalan, dan perilaku di tepi layar pada pratinjau dan jendela app lain. Panduan pengujian DMG, penandatanganan, notarisasi, dan penerbitan tersedia di [docs/RELEASE.md](RELEASE.md).

## Lisensi

[MIT](../LICENSE) © 2026 h4ji
