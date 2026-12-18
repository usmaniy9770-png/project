import 'package:adhan/adhan.dart';

import '../util/app_clock.dart';
import '../util/dates.dart';
import 'location_settings.dart';
import 'place.dart';
import 'prayer_kind.dart';

export 'prayer_kind.dart';

class PrayerEntry {
  const PrayerEntry(this.kind, this.instant, this.clock);
  final PrayerKind kind;

  /// Haqiqiy vaqt nuqtasi (taymer uchun).
  final DateTime instant;

  /// Ko'rsatiladigan "HH:mm" (tanlangan joyning mahalliy vaqti).
  final String clock;
}

class PrayerService {
  /// [date] — joyning mahalliy sanasi (faqat yil/oy/kun hisobga olinadi).
  static List<PrayerEntry> forDay(
    Place place,
    DateTime date,
    CalculationMethod method,
    Madhab madhab, {
    Map<PrayerKind, int> tune = const {},
  }) {
    final params = method.getParameters()..madhab = madhab;
    // Foydalanuvchining qo'lda tuzatishi (daqiqa): mahalliy masjid jadvaliga moslash.
    params.adjustments
      ..fajr += tune[PrayerKind.fajr] ?? 0
      ..sunrise += tune[PrayerKind.sunrise] ?? 0
      ..dhuhr += tune[PrayerKind.dhuhr] ?? 0
      ..asr += tune[PrayerKind.asr] ?? 0
      ..maghrib += tune[PrayerKind.maghrib] ?? 0
      ..isha += tune[PrayerKind.isha] ?? 0;
    // Umm al-Qura: Xufton Shomdan 90 daqiqa, Ramazonda 120 daqiqa keyin.
    if (method == CalculationMethod.umm_al_qura && _isRamadan(date)) {
      params.adjustments.isha += 30;
    }
    final offset = place.offsetOnDate(date.year, date.month, date.day);
    final times = PrayerTimes(
      Coordinates(place.lat, place.lon),
      DateComponents(date.year, date.month, date.day),
      params,
      utcOffset: offset,
    );

    PrayerEntry make(PrayerKind k, DateTime t) {
      // offset berilganda t — soat maydonlari mahalliy vaqtni bildiruvchi UTC.
      final instant = offset == null ? t : t.subtract(offset);
      return PrayerEntry(k, instant, _hm(t));
    }

    return [
      make(PrayerKind.fajr, times.fajr),
      make(PrayerKind.sunrise, times.sunrise),
      make(PrayerKind.dhuhr, times.dhuhr),
      make(PrayerKind.asr, times.asr),
      make(PrayerKind.maghrib, times.maghrib),
      make(PrayerKind.isha, times.isha),
    ];
  }

  static bool _isRamadan(DateTime date) {
    try {
      return HijriDate.fromGregorian(date).month == 9;
    } on Object {
      return false; // Hijriy jadval chegarasidan tashqarida.
    }
  }

  static String _hm(DateTime t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  /// Hozirdan keyingi vaqt (quyosh chiqishi ham hisobga olinadi).
  static PrayerEntry next(PlaceSettings s, {DateTime? now}) =>
      nextFor(s.place, s.method, s.madhab, now ?? AppClock.now(), tune: s.tune);

  static PrayerEntry nextFor(
    Place place,
    CalculationMethod method,
    Madhab madhab,
    DateTime now, {
    Map<PrayerKind, int> tune = const {},
  }) {
    final today = _placeToday(place, now);
    // Kechadan boshlanadi: shimoliy joylarda yozda Xufton yarim tundan keyin
    // kiradi, 00:10 da kechagi Xufton hali oldinda bo'ladi.
    for (var d = -1; d < 1; d++) {
      final day = DateTime(today.year, today.month, today.day + d);
      for (final e in forDay(place, day, method, madhab, tune: tune)) {
        if (e.instant.isAfter(now)) return e;
      }
    }
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    return forDay(place, tomorrow, method, madhab, tune: tune).first;
  }

  /// Oldingi vaqtdan keyingisigacha o'tgan ulush (0..1).
  static double progress(PlaceSettings s, {DateTime? now}) {
    final n = now ?? AppClock.now();
    final today = _placeToday(s.place, n);
    final upcoming = next(s, now: n);
    DateTime? prev;
    for (final d in [DateTime(today.year, today.month, today.day - 1), today]) {
      for (final e in forDay(s.place, d, s.method, s.madhab, tune: s.tune)) {
        if (!e.instant.isAfter(n)) prev = e.instant;
      }
    }
    if (prev == null) return 0;
    final total = upcoming.instant.difference(prev).inSeconds;
    if (total <= 0) return 0;
    return (n.difference(prev).inSeconds / total).clamp(0.0, 1.0);
  }

  /// Joyning hozirgi mahalliy sanasi.
  static DateTime placeToday(Place place, {DateTime? now}) =>
      _placeToday(place, now ?? AppClock.now());

  static DateTime _placeToday(Place place, DateTime now) {
    final off = place.offsetAt(now);
    final t = off == null ? now : now.toUtc().add(off);
    return DateTime(t.year, t.month, t.day);
  }
}
