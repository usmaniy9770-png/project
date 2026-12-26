import 'package:flutter/foundation.dart';

import '../../core/util/dates.dart';

/// Hijriy oy (yil + oy) va uning chegaralari.
@immutable
class HijriMonth implements Comparable<HijriMonth> {
  const HijriMonth(this.year, this.month);

  /// `hijri` 3.x jadvali: 1356-yil Muharramdan 1500-yil Zulhijjagacha.
  /// Undan tashqarida paket ArgumentError tashlaydi.
  static const first = HijriMonth(1356, 1);
  static const last = HijriMonth(1500, 12);

  final int year;
  final int month;

  int get _index => year * 12 + month - 1;

  bool get inRange => compareTo(first) >= 0 && compareTo(last) <= 0;

  HijriMonth shift(int months) {
    final i = _index + months;
    return HijriMonth(i ~/ 12, i % 12 + 1);
  }

  HijriMonth clamped() => compareTo(first) < 0
      ? first
      : compareTo(last) > 0
      ? last
      : this;

  String get name => hijriMonths[month - 1];
  String get title => '$name $year';
  int get days => HijriDate.daysInMonth(year, month);
  DateTime get firstDay => HijriDate(year, month, 1).toGregorian();

  @override
  int compareTo(HijriMonth other) => _index - other._index;

  @override
  bool operator ==(Object other) =>
      other is HijriMonth && other._index == _index;

  @override
  int get hashCode => _index;
}

/// Setkadagi bitta katak.
class CalendarDay {
  const CalendarDay(this.hijri, this.gregorian, {required this.inMonth});
  final HijriDate hijri;
  final DateTime gregorian;
  final bool inMonth;
}

/// Oy setkasi: dushanbadan boshlanadi, to'liq haftalar. Jadval chegarasidan
/// tashqaridagi qo'shni kunlar `null`.
List<CalendarDay?> monthGrid(HijriMonth m) {
  final firstDay = m.firstDay;
  final lead = firstDay.weekday - DateTime.monday;
  final days = m.days;
  final total = ((lead + days) / 7).ceil() * 7;
  final prev = m.shift(-1);
  final next = m.shift(1);
  final prevDays = prev.inRange ? prev.days : 0;

  return [
    for (var i = 0; i < total; i++)
      () {
        final d = i - lead + 1;
        final g = DateTime(firstDay.year, firstDay.month, firstDay.day + d - 1);
        if (d < 1) {
          return prev.inRange
              ? CalendarDay(
                  HijriDate(prev.year, prev.month, prevDays + d),
                  g,
                  inMonth: false,
                )
              : null;
        }
        if (d > days) {
          return next.inRange
              ? CalendarDay(
                  HijriDate(next.year, next.month, d - days),
                  g,
                  inMonth: false,
                )
              : null;
        }
        return CalendarDay(HijriDate(m.year, m.month, d), g, inMonth: true);
      }(),
  ];
}

/// Sanani hijriyga o'giradi; jadval chegarasidan tashqarida — `null`.
HijriDate? tryHijri(DateTime d) {
  try {
    return HijriDate.fromGregorian(d);
  } on ArgumentError {
    return null;
  }
}

/// Kalendar holati: ko'rsatilayotgan oy va tanlangan kun.
class CalendarController extends ChangeNotifier {
  CalendarController(DateTime today)
    : _today = DateTime(today.year, today.month, today.day) {
    final h = tryHijri(_today);
    if (h != null) {
      _selected = h;
      _month = HijriMonth(h.year, h.month);
    } else {
      // Telefon sanasi noto'g'ri (masalan 1970): eng yaqin chegara.
      _month = _today.year < 2000 ? HijriMonth.first : HijriMonth.last;
      _selected = HijriDate(_month.year, _month.month, 1);
    }
  }

  DateTime _today;
  late HijriMonth _month;
  late HijriDate _selected;

  /// Oxirgi almashish yo'nalishi (animatsiya uchun): 1 oldinga, -1 orqaga.
  int direction = 1;

  HijriMonth get month => _month;
  HijriDate get selected => _selected;
  DateTime get today => _today;
  HijriDate? get todayHijri => tryHijri(_today);

  bool get canGoBack => _month != HijriMonth.first;
  bool get canGoForward => _month != HijriMonth.last;

  /// Bugun ko'rinib va tanlanib turibdimi.
  bool get atToday {
    final t = todayHijri;
    return t != null && _selected == t && _month == HijriMonth(t.year, t.month);
  }

  void goTo(HijriMonth m) {
    final to = m.clamped();
    if (to == _month) return;
    direction = to.compareTo(_month) > 0 ? 1 : -1;
    _month = to;
    notifyListeners();
  }

  void shift(int months) => goTo(_month.shift(months));

  void select(HijriDate d) {
    _selected = d;
    goTo(HijriMonth(d.year, d.month));
    notifyListeners();
  }

  void backToToday() {
    final t = todayHijri;
    if (t != null) select(t);
  }

  /// Kun almashdi (yarim tun, joylashuv yoki telefon sanasi o'zgardi).
  void updateToday(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    if (day == _today) return;
    final follow = atToday || todayHijri == null;
    _today = day;
    if (follow && todayHijri != null) {
      backToToday();
    } else {
      notifyListeners();
    }
  }
}
