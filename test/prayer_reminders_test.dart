import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/services/place.dart';
import 'package:hidayat/core/services/prayer_reminders.dart';
import 'package:hidayat/core/services/prayer_service.dart';

void main() {
  soundTests();
  final tashkent = Places.presets.first;
  // Toshkent 2026-06-01 12:00 UTC+5 = 07:00 UTC
  final now = DateTime.utc(2026, 6, 1, 7);

  List<PlannedReminder> plan(Set<PrayerKind> k, {int days = 7}) =>
      planReminders(
        place: tashkent,
        method: CalculationMethod.muslim_world_league,
        madhab: Madhab.hanafi,
        kinds: k,
        now: now,
        days: days,
      );

  test('faqat tanlangan namozlar va faqat kelajakdagilar', () {
    final p = plan({PrayerKind.fajr, PrayerKind.asr}, days: 2);
    expect(p.every((r) => r.instant.isAfter(now)), isTrue);
    expect(
      p.map((r) => r.kind).toSet().difference({
        PrayerKind.fajr,
        PrayerKind.asr,
      }),
      isEmpty,
    );
    // Bugun Bomdod o'tib ketgan: bugun faqat Asr, ertaga Bomdod va Asr.
    expect(p.length, 3);
  });

  test('quyosh chiqishi hech qachon rejalashtirilmaydi', () {
    final p = plan({...PrayerKind.values});
    expect(p.any((r) => r.kind == PrayerKind.sunrise), isFalse);
  });

  test('IDlar takrorlanmaydi va int32 ichida', () {
    final p = plan({...PrayerKind.values});
    expect(p.map((r) => r.id).toSet().length, p.length);
    expect(p.every((r) => r.id < 2147483647), isTrue);
  });

  test('tanlov bo\'sh bo\'lsa reja bo\'sh', () {
    expect(plan({}), isEmpty);
  });
}

// Har bir ovozning fayli Android va iOS uchun mavjud bo'lishi shart.
void soundTests() {
  test('har bir ovoz fayli ikkala platformada bor', () {
    for (final s in ReminderSound.values) {
      final f = s.file;
      if (f == null) continue;
      expect(File('android/app/src/main/res/raw/$f.wav').existsSync(), isTrue);
      expect(File('ios/Runner/Sounds/$f.wav').existsSync(), isTrue);
    }
  });

  test('har bir ovozga alohida Android kanali', () {
    final ids = {
      for (final s in ReminderSound.values)
        reminderDetails(s).android!.channelId,
    };
    expect(ids.length, ReminderSound.values.length);
  });
}
