<p align="center">
  <img src="../Packaging/Drag2Quit.svg" width="160" height="160" alt="Drag2Quit">
</p>
<h1 align="center">Drag2Quit</h1>
<p align="center">
  اضغط مطولًا على زر الإغلاق الأحمر واسحبه إلى أقصى اليسار ثم أفلته لإنهاء التطبيق.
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
  <a href="README.ar.md"><strong>العربية</strong></a> ·
  <a href="README.hi.md">हिन्दी</a> ·
  <a href="README.id.md">Bahasa Indonesia</a>
</p>
<p align="center">
  <img alt="macOS 14+" src="https://img.shields.io/badge/macOS-14%2B-black?style=flat-square&logo=apple">
  <img alt="Swift 6" src="https://img.shields.io/badge/Swift-6-orange?style=flat-square&logo=swift">
  <a href="../LICENSE"><img alt="MIT" src="https://img.shields.io/badge/license-MIT-8554D8?style=flat-square"></a>
</p>
<p align="center">
  <img src="images/TapDragQuit.webp" width="80%" alt="اضغط مطولًا على زر الإغلاق الأحمر واسحبه إلى أقصى اليسار ثم أفلته لإنهاء التطبيق.">
</p>
<p align="center">
  <a href="https://github.com/h4ji/Drag2Quit/releases">GitHub Releases</a> &nbsp;·&nbsp;
  <a href="#التنزيل-والتثبيت"><strong>التنزيل والتثبيت</strong></a> &nbsp;·&nbsp;
  <a href="#البناء-من-المصدر">البناء من المصدر</a> &nbsp;·&nbsp;
  <a href="https://github.com/h4ji/Drag2Quit/issues">الإبلاغ عن مشكلة</a>
</p>

<div dir="rtl">

## لماذا Drag2Quit؟

1. في macOS، يؤدي النقر على الزر الأحمر إلى إغلاق النافذة، لكن التطبيق قد يستمر في العمل. وما إن أرى صف النقاط الصغيرة في شريط Dock حتى أجد نفسي أرغب في ترتيب كل شيء. (وطبعًا لا علاقة للأمر إطلاقًا بكون ذاكرة جهاز Mac لدي لا تتجاوز 8 غيغابايت. 😭)

2. إنهاء تطبيق بالكامل على جهاز Mac بشاشة تعمل باللمس أمر مرهق. مع Drag2Quit، تكفي سحبة واحدة إلى اليسار.

3. تطبيق Drag2Quit **مجاني ومفتوح المصدر**. على جهاز Mac لدي، يستهلك في الخلفية نحو **14 ميغابايت** من الذاكرة في المتوسط، ولا يكاد يستخدم المعالج في وضع الخمول. يعمل على macOS 14 أو أحدث، وتتوفر واجهته بـ 17 لغة. يعتمد على Swift وAppKit وSwiftUI، ويستخدم [Sparkle](https://sparkle-project.org/) للتحديثات.

## الميزات

- **السحب (الوضع الافتراضي)** — اسحب الزر الأحمر حتى نهاية المسار ثم أفلته. غيّرت رأيك؟ أفلته في منتصف الطريق لإلغاء العملية.
- **تمرير المؤشر** — مرّر المؤشر فوق الأزرار الثلاثة أعلى يسار النافذة. سيظهر زر رابع باللون البنفسجي. انقر عليه لإنهاء التطبيق.
- **اضبطه كما تحب** — يمكنك ضبط مسافة السحب، أو إعادة المؤشر إلى نقطة البداية بعد السحب، أو استثناء تطبيقات محددة.
- **تبديل زري الإغلاق والإنهاء (ميزة تجريبية)** — يؤدي النقر على الزر الموجود في أقصى اليسار إلى إنهاء التطبيق، وتغلق إيماءة الإنهاء السابقة النافذة.

## التنزيل والتثبيت

1. إذا توفر ملف ZIP أو DMG في [GitHub Releases](https://github.com/h4ji/Drag2Quit/releases)، فافتحه واسحب `Drag2Quit.app` إلى مجلد التطبيقات. إذا كانت لديك الشيفرة المصدرية فقط، فاتبع خطوات [البناء من المصدر](#البناء-من-المصدر).
2. افتح Drag2Quit. يمكنك تجربة النقر والسحب والإلغاء في النافذة التجريبية قبل منح الإذن.
3. انقر على **فتح الإعدادات**. في قسم **الخصوصية والأمن**، اسمح لـ Drag2Quit بالوصول ضمن **تسهيلات الاستخدام** أو **التحكم بالجهاز والوصول إلى البيانات**. إذا لم تجده في القائمة، فانقر على **+** وحدد النسخة التي فتحتها للتو.
4. عندما تظهر الحالة **نشط**، جرّب الإيماءة في تطبيق آخر غير Finder. يستثني Drag2Quit تطبيق Finder تلقائيًا في الإعدادات الافتراضية.

يستخدم Drag2Quit واجهة تسهيلات الاستخدام في macOS لتحديد موقع زر الإغلاق الأصلي للنافذة النشطة. يجب أن يكون الزر ظاهرًا ومفعّلًا. قد يطلب منك التطبيق حفظ التغييرات عند إنهائه.

## البناء من المصدر

تحتاج إلى Xcode وSwift 6 وحزمة تطوير macOS 26.1 أو أحدث. أنهِ تشغيل Drag2Quit ثم نفّذ الأوامر التالية من المجلد الرئيسي للمستودع.

<div dir="ltr">

```sh
swift test --scratch-path "$HOME/Library/Caches/app.fourthdot.mac/swiftpm"
./scripts/build.sh
open Drag2Quit.app
```

</div>

ينشئ البرنامج النصي `Drag2Quit.app` في المجلد الرئيسي ويستخدم شهادة Apple Development إن توفرت. استخدم `SIGN_IDENTITY` لتحديد هوية التوقيع. عند غياب الشهادة يُستخدم توقيع محلي مؤقت، ويمكنك اختياره أيضًا بالأمر `SIGN_IDENTITY=- ./scripts/build.sh`. قد يطلب macOS إذن تسهيلات الاستخدام مجددًا بعد إعادة البناء.

<details>
<summary>بنية المشروع والتواصل بين العمليات</summary>

يحتوي [Sources/Drag2Quit](../Sources/Drag2Quit) على شيفرة شريط القوائم والتوطين. يتولى `WindowControls/` إدارة النوافذ والإيماءات ورسم الأزرار. يضم `Settings/` الإعدادات والمعاينة التفاعلية، و`Resources/` الترجمات. توجد الاختبارات في [Tests/Drag2QuitTests](../Tests/Drag2QuitTests)، والبيانات الوصفية والأيقونة في [Packaging](../Packaging)، وبرامج البناء في [scripts](../scripts).

تدير العملية الرئيسية شريط القوائم والأذونات وإجراءات النوافذ. عند فتح الإعدادات يعمل الملف التنفيذي نفسه مع الخيار `--settings`. تتبادل العمليتان التفضيلات وحالة الأذونات وصور الأزرار عبر قنوات غير مسماة. تنتهي عملية الإعدادات عند إغلاق نافذتها.

</details>

## المساهمة

عند [الإبلاغ عن مشكلة](https://github.com/h4ji/Drag2Quit/issues)، اذكر إصدار macOS والتطبيق ووضع الإيماءة وخطوات تكرار المشكلة. أخفِ المعلومات الشخصية في لقطات الشاشة.

شغّل الاختبارات قبل إرسال التغييرات. عند تعديل الإيماءات، اختبر النقر والسحب والإلغاء وحواف الشاشة في المعاينة ونافذة حقيقية. راجع [docs/RELEASE.md](RELEASE.md) لمعرفة كيفية اختبار ملف DMG والتوقيع والتوثيق لدى Apple والنشر.

</div>

## الترخيص

[MIT](../LICENSE) © 2026 h4ji
