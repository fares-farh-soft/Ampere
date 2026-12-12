# حاسبة فاتورة الكهرباء (Ampere)

تطبيق Flutter لحساب فاتورة الكهرباء المنزلي في مصر بنظام الشرائح، مع سجل شهري ورسم بياني.

## المميزات
- حساب الفاتورة من الاستهلاك مباشرة أو من قراءتي العداد (السابقة والحالية).
- تفاصيل الحساب لكل شريحة، وتنبيه عند الاقتراب من الشريحة الأعلى.
- سجل الفواتير الشهرية محفوظ على الجهاز مع رسم بياني (fl_chart).
- يعمل بدون إنترنت، وبدون أي صلاحيات.
- واجهة عربية RTL، ووضع داكن تلقائي.

## البنية
```
lib/
  core/            ثيم، نصوص، دوال تنسيق وتحليل الأرقام
  features/
    bill/          domain (الحساب) / data (تحميل الشرائح) / presentation (Bloc + شاشات)
    history/       سجل الفواتير (Cubit + SharedPreferences + الرسم البياني)
    about/         عرض الشرائح والتنبيه القانوني
assets/tariff/     ملف الشرائح والأسعار (JSON)
test/              Unit tests للحساب والـ Bloc والسجل
```
منطق الحساب (`features/bill/domain`) Dart خالص بدون أي اعتماد على Flutter. كل الأسعار بالقروش (أعداد صحيحة) لتفادي أخطاء الكسور.

## التشغيل لأول مرة
```bash
flutter create --org com.YOURNAME --project-name Ampere --platforms android Ampere_app
```
ثم انسخ المجلدات `lib` و`test` و`assets` والملفين `pubspec.yaml` و`analysis_options.yaml` من هذا المشروع إلى `Ampere_app` (استبدل الموجود)، وبعدها:
```bash
cd Ampere_app
flutter pub get
flutter analyze
flutter test
flutter run
```
غيّر `YOURNAME` إلى اسم خاص بك، لأن الـ applicationId (مثل `com.yourname.Ampere`) لا يمكن تغييره بعد النشر على Google Play.

## تحديث الأسعار
عدّل `assets/tariff/egypt_residential_2026_08.json` فقط (الأسعار بالقروش). عند وجود تعريفة جديدة:
1. أضف ملفاً جديداً أو عدّل الحالي، وغيّر `effective_from`.
2. حدّث `defaultAssetPath` في `tariff_repository.dart` لو غيّرت اسم الملف.
3. حدّث التست في `test/support/test_tariff.dart` و`bill_calculator_test.dart` بالأرقام الجديدة.

`flat_on_total: true` على الشريحة الأخيرة معناه أن الاستهلاك كله يُحاسب بسعرها عند تجاوز 1000 ك.و.س (وليس الجزء الزائد فقط). لو تأكدت أن الحساب تصاعدي فغيّرها إلى `false`.

## قبل النشر على Google Play
- [ ] تأكيد الأسعار وطريقة حساب الشريحة 7 من مصدر رسمي (موقع جهاز تنظيم مرفق الكهرباء أو شركة التوزيع).
- [ ] أيقونة التطبيق (`flutter_launcher_icons`) وشاشة البداية.
- [ ] توقيع التطبيق (keystore) وبناء `flutter build appbundle`.
- [ ] رفع `PRIVACY_POLICY.md` على رابط عام (مثل GitHub Pages) واستخدامه في صفحة المتجر.
- [ ] نموذج Data safety: التطبيق لا يجمع ولا يشارك أي بيانات.
- [ ] لقطات شاشة، ووصف عربي، وتصنيف Tools أو Finance.
- [ ] عدم استخدام شعارات أو أسماء جهات حكومية في الأيقونة أو الاسم (سياسة الانتحال في المتجر).
- [ ] الحساب الشخصي الجديد على Play يتطلب اختباراً مغلقاً (12 مختبراً لمدة 14 يوماً) قبل النشر العام، راجع شروط Google الحالية.
