import '../utils/formatters.dart';

/// All user facing text (Arabic). Kept in one place so a future move to
/// ARB files / multiple languages is a mechanical change.
abstract final class S {
  static const appName = 'حاسبة فاتورة الكهرباء';
  static const appTagline = 'احسب استهلاكك وشرائح الكهرباء بدقة';

  // Navigation
  static const navCalculator = 'الحاسبة';
  static const navHistory = 'السجل';
  static const navAbout = 'عن التطبيق';

  // Calculator
  static const modeDirect = 'إدخال الاستهلاك';
  static const modeReadings = 'قراءة العداد';
  static const consumptionLabel = 'استهلاك الشهر';
  static const previousReading = 'القراءة السابقة';
  static const currentReading = 'القراءة الحالية';
  static const readingOrderError =
      'يجب أن تكون القراءة الحالية أكبر من السابقة';
  static const emptyHint = 'أدخل استهلاكك الشهري لحساب قيمة الفاتورة';
  static const estimatedBill = 'قيمة الفاتورة التقديرية';
  static const currency = 'ج.م';
  static const kwh = 'ك.و.س';
  static const tier = 'الشريحة';
  static const breakdown = 'تفاصيل الحساب';
  static const total = 'الإجمالي';
  static const saveToHistory = 'حفظ في السجل';
  static const loadFailed = 'تعذر تحميل بيانات الشرائح';
  static const retry = 'إعادة المحاولة';

  // Month picker
  static const pickMonthTitle = 'اختر شهر الفاتورة';
  static const cancel = 'إلغاء';
  static const save = 'حفظ';
  static const delete = 'حذف';

  // History
  static const historyTitle = 'سجل الفواتير';
  static const historyEmptyTitle = 'لا توجد فواتير محفوظة';
  static const historyEmptyBody =
      'احسب فاتورة شهر واحفظها لتتابع استهلاكك على مدار الأشهر.';
  static const chartTitle = 'الاستهلاك الشهري (ك.و.س)';
  static const average = 'المتوسط';
  static const highest = 'الأعلى';
  static const deleteTitle = 'حذف الفاتورة؟';
  static const deleteBody = 'سيتم حذفها من السجل نهائياً.';

  // About
  static const aboutTitle = 'عن التطبيق';
  static const tariffTitle = 'الشرائح والأسعار';
  static const tariffEffective = 'سارية من';
  static const priceUnit = 'ج.م / ك.و.س';
  static const disclaimerTitle = 'تنبيه';
  static const disclaimer =
      'الحساب تقديري ويعتمد على الأسعار المعلنة للاستهلاك المنزلي. قد تختلف '
      'الفاتورة الرسمية بسبب رسوم أخرى أو نوع العداد أو تعديل الأسعار. '
      'التطبيق مستقل وغير تابع لأي جهة حكومية أو لشركات الكهرباء.';
  static const privacyNote =
      'لا يجمع التطبيق أي بيانات شخصية، وتُحفظ فواتيرك على جهازك فقط.';

  static const months = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  // Parameterised strings
  static String monthYear(int month, int year) => '${months[month - 1]} $year';

  static String savedFor(int month, int year) =>
      'تم حفظ فاتورة ${monthYear(month, year)}';

  static String tierNumber(int number) => '$tier $number';

  static String averagePrice(double piasters) =>
      'المتوسط ${formatAveragePrice(piasters)} $currency للكيلووات';

  static String tierRange(int from, int? to) => to == null
      ? 'أكثر من ${formatKwh(from - 1)} $kwh'
      : 'من ${formatKwh(from)} إلى ${formatKwh(to)} $kwh';

  static String tierProgress(int number, int from, int to) =>
      '$tier $number: من ${formatKwh(from)} إلى ${formatKwh(to)} $kwh';

  static String remainingInTier(int remaining, int number) => remaining == 0
      ? 'وصلت إلى حد الشريحة $number'
      : 'متبقي ${formatKwh(remaining)} $kwh وتبقى في الشريحة $number';

  static String nextTierMarginal(int nextPricePiasters) =>
      'بعد هذا الحد يصبح سعر الكيلووات ${formatPrice(nextPricePiasters)} '
      '$currency.';

  static String nextTierFlat(int nextPricePiasters, int crossingPiasters) =>
      'إذا تجاوزت هذا الحد يُحاسَب استهلاكك كله بسعر '
      '${formatPrice(nextPricePiasters)} $currency للكيلووات، وترتفع الفاتورة '
      'بنحو ${formatEgp(crossingPiasters)} $currency.';
}
