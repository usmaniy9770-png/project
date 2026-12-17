import 'package:hijri/hijri_calendar.dart';

/// Hijriy sana (Umm al-Qura astronomik jadvali, `hijri` paketi).
/// Ru'yat (oyni ko'rish) bo'yicha e'lon qilingan sana 1-2 kunga farq qilishi mumkin.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  factory HijriDate.fromGregorian(DateTime d) {
    final h = HijriCalendar.fromDate(DateTime(d.year, d.month, d.day));
    return HijriDate(h.hYear, h.hMonth, h.hDay);
  }

  final int year;
  final int month;
  final int day;

  String get monthName => hijriMonths[month - 1];

  /// "23 Jumadul-avval 1448"
  String get long => '$day $monthName $year';

  /// "23 Jumadul-avval"
  String get short => '$day $monthName';

  DateTime toGregorian() {
    final g = HijriCalendar().hijriToGregorian(year, month, day);
    return DateTime(g.year, g.month, g.day);
  }

  static int daysInMonth(int year, int month) =>
      HijriCalendar().getDaysInMonth(year, month);

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

const hijriMonths = [
  'Muharram',
  'Safar',
  'Rabiul-avval',
  'Rabius-soniy',
  'Jumadul-avval',
  'Jumadus-soniy',
  'Rajab',
  'Sha\'bon',
  'Ramazon',
  'Shavvol',
  'Zulqa\'da',
  'Zulhijja',
];

const gregorianMonths = [
  'yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', //
  'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr',
];

const _gregorianShort = [
  'yan', 'fev', 'mar', 'apr', 'may', 'iyn', //
  'iyl', 'avg', 'sen', 'okt', 'noy', 'dek',
];

const weekdays = [
  'Dushanba', 'Seshanba', 'Chorshanba', 'Payshanba', //
  'Juma', 'Shanba', 'Yakshanba',
];

const weekdaysShort = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

/// "14-dekabr, 2026"
String gregorianLong(DateTime d) =>
    '${d.day}-${gregorianMonths[d.month - 1]}, ${d.year}';

/// "14-dek"
String gregorianShort(DateTime d) => '${d.day}-${_gregorianShort[d.month - 1]}';

String weekdayName(DateTime d) => weekdays[d.weekday - 1];

/// "2 soat 14 daqiqa", "14 daqiqa", "1 daqiqadan kam".
String durationWords(Duration d) {
  if (d.isNegative) d = Duration.zero;
  // Daqiqa yuqoriga yaxlitlanadi: 12:18 gacha 00:30 qolsa "1 daqiqa".
  final total = (d.inSeconds / 60).ceil();
  final h = total ~/ 60;
  final m = total % 60;
  if (h == 0) return '$m daqiqa';
  if (m == 0) return '$h soat';
  return '$h soat $m daqiqa';
}

/// Oyat raqami uchun arab-hind raqamlari: 255 -> ٢٥٥
String arabicDigits(int n) => n
    .toString()
    .split('')
    .map((c) => String.fromCharCode(0x0660 + int.parse(c)))
    .join();
