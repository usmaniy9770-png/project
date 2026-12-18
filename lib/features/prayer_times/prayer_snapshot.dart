import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/util/app_clock.dart';
import '../../core/util/dates.dart';

/// Bir lahzadagi namoz vaqtlari holati. Bosh sahifa va "Namoz" ekrani aynan
/// shu hisobdan foydalanadi — ikki joyda har xil vaqt chiqib qolmasligi uchun.
class PrayerSnapshot {
  const PrayerSnapshot._({
    required this.now,
    required this.today,
    required this.entries,
    required this.next,
    required this.progress,
    required this.nextIsTomorrow,
  });

  /// Hisoblab bo'lmasa `null`: qutb doirasidan narida ayrim kunlari quyosh
  /// chiqmaydi/botmaydi va `adhan` xato tashlaydi.
  static PrayerSnapshot? tryCompute(PlaceSettings s, DateTime now) {
    try {
      final today = PrayerService.placeToday(s.place, now: now);
      final next = PrayerService.next(s, now: now);
      return PrayerSnapshot._(
        now: now,
        today: today,
        entries: PrayerService.forDay(
          s.place,
          today,
          s.method,
          s.madhab,
          tune: s.tune,
        ),
        next: next,
        nextIsTomorrow: PrayerService.placeToday(
          s.place,
          now: next.instant,
        ).isAfter(today),
        progress: PrayerService.progress(s, now: now),
      );
    } on Object {
      return null;
    }
  }

  final DateTime now;

  /// Tanlangan joyning mahalliy sanasi.
  final DateTime today;
  final List<PrayerEntry> entries;
  final PrayerEntry next;
  final double progress;

  String get remaining => durationWords(next.instant.difference(now));

  /// Navbatdagi vaqt ertangi sanaga to'g'ri keladi (odatda Xuftondan keyin).
  final bool nextIsTomorrow;

  bool isNext(PrayerEntry e) =>
      e.kind == next.kind && e.instant == next.instant;

  bool isPast(PrayerEntry e) => !e.instant.isAfter(now);
}

/// Daqiqa boshida yangilanadigan vaqt. Soniyalar ko'rsatilmagani uchun har
/// soniyada qayta chizilmaydi. Ilova fondan qaytganda darhol yangilanadi.
mixin MinuteTicker<T extends StatefulWidget> on State<T> {
  Timer? _timer;
  late final AppLifecycleListener _lifecycle;
  DateTime now = AppClock.now();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: refreshNow);
    _schedule();
  }

  void _schedule() {
    _timer?.cancel();
    final t = AppClock.now();
    final passed = t.second * 1000 + t.millisecond;
    _timer = Timer(Duration(milliseconds: 60000 - passed + 20), refreshNow);
  }

  void refreshNow() {
    if (!mounted) return;
    setState(() => now = AppClock.now());
    _schedule();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }
}
