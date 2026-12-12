# ⚡ Ampere
 
**Ampere** is a Flutter app that calculates Egyptian household electricity bills using the tiered tariff, with a monthly history and consumption chart.
 
**أمبير** تطبيق Flutter لحساب فاتورة الكهرباء المنزلي في مصر بنظام الشرائح، مع سجل شهري ورسم بياني للاستهلاك.
 
<!-- Add screenshots here, e.g.:
<p align="center">
  <img src="screenshots/splash.png" width="200" />
  <img src="screenshots/calculator.png" width="200" />
  <img src="screenshots/history.png" width="200" />
  <img src="screenshots/tablet.png" width="400" />
</p>
-->
 
## Features | المميزات
 
- Calculate the bill from the monthly consumption, or from the previous and current meter readings.
- Per-tier cost breakdown, and a hint showing how close you are to the next, more expensive tier.
- Monthly history saved on the device, with a bar chart (`fl_chart`).
- Animated intro, responsive layout (phone, tablet, landscape), light and dark themes.
- Arabic RTL interface. Works fully offline, needs no permissions, collects no data.
 
---
 
- حساب الفاتورة من الاستهلاك مباشرة أو من قراءتي العداد (السابقة والحالية).
- تفاصيل التكلفة لكل شريحة، وتنبيه عند الاقتراب من الشريحة الأغلى.
- سجل شهري محفوظ على الجهاز مع رسم بياني.
- افتتاحية متحركة وتصميم متجاوب (موبايل وتابلت)، ووضعين فاتح وداكن.
- واجهة عربية، تعمل بدون إنترنت وبدون أي صلاحيات ولا تجمع أي بيانات.
 
## Tech stack
 
| Area | Choice |
| --- | --- |
| Framework | Flutter (Material 3) |
| State management | `flutter_bloc` (Bloc + Cubit) |
| Local storage | `shared_preferences` |
| Charts | `fl_chart` |
| Testing | `flutter_test`, `bloc_test` |
 
## Architecture
 
```
lib/
  core/              theme, strings, formatters, number parsing, responsive helpers
  features/
    bill/            domain (calculation) / data (tariff loading) / presentation (Bloc + UI)
    history/         saved bills (Cubit + local storage + chart)
    about/           tariff table and disclaimer
assets/tariff/       tariff prices as JSON
test/                unit tests
```
 
Design decisions:
- The calculation logic (`features/bill/domain`) is **pure Dart** with no Flutter dependency, so it is easy to test.
- All money is handled as **integer piasters**, which avoids floating point rounding errors.
- Tariff prices live in a **JSON asset**, so a price change does not touch the code.
 
## Getting started
 
```bash
git clone https://github.com/fares-farh-soft/Ampere.git
cd Ampere
flutter pub get
flutter run
```
 
Run the checks:
 
```bash
flutter analyze
flutter test
```
 
## Updating the tariff
 
Edit `assets/tariff/egypt_residential_2026_08.json` (prices are in piasters per kWh), then update the expected values in `test/support/test_tariff.dart` and `test/bill/bill_calculator_test.dart`.
 
On the last tier, `"flat_on_total": true` means the **whole** consumption is billed at that tier's price once it is reached. Set it to `false` if only the part above the limit should be billed at that price.
 
## Disclaimer
 
Results are estimates based on the published household tariff. The official bill may differ because of other charges, meter type, or tariff changes. This is an independent app and is not affiliated with any government body or electricity company.
 
## Privacy
 
The app collects no personal data and never connects to a server. Saved bills stay on your device. See [PRIVACY_POLICY.md](PRIVACY_POLICY.md).
 
## Author
 
**Fares Mohamed Farh**, Flutter developer. [GitHub](https://github.com/fares-farh-soft)
 
