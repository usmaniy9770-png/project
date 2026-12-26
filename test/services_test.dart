import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/guide_progress.dart';
import 'package:hidayat/core/services/location_settings.dart';
import 'package:hidayat/core/services/place.dart';
import 'package:hidayat/core/services/prayer_service.dart';
import 'package:hidayat/features/prayer_times/prayer_snapshot.dart';
import 'package:hidayat/features/qibla/qibla_math.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const london = Place(
    id: 'x',
    name: 'London',
    lat: 51.5,
    lon: -0.12,
    utcOffsetHours: 1,
  );
  List<PrayerEntry> day(Place p, DateTime d, CalculationMethod m) =>
      PrayerService.forDay(p, d, m, Madhab.hanafi);

  Duration gap(List<PrayerEntry> e) => e[5].instant.difference(e[4].instant);

  test('Umm al-Qura: Xufton Ramazonda 120, boshqa oylarda 90 daqiqa', () {
    final p = Places.byId('toshkent');
    const m = CalculationMethod.umm_al_qura;
    expect(gap(day(p, DateTime(2026, 3, 1), m)).inMinutes, 120);
    expect(gap(day(p, DateTime(2026, 5, 1), m)).inMinutes, 90);
    expect(gap(day(p, DateTime(2100, 5, 1), m)).inMinutes, 90);
  });

  test('Yarim tundan keyingi Xufton tashlab ketilmaydi', () {
    const m = CalculationMethod.muslim_world_league;
    final isha = day(london, DateTime(2026, 6, 20), m).last;
    final midnight = DateTime.utc(2026, 6, 20, 23); // 21-iyun 00:00 (UTC+1)
    expect(isha.instant.isAfter(midnight), true);
    final next = PrayerService.nextFor(
      london,
      m,
      Madhab.hanafi,
      midnight.add(const Duration(minutes: 5)),
    );
    expect(next.kind, PrayerKind.isha);
    expect(next.instant, isha.instant);
  });

  test('Xuftondan keyin: ertangi Bomdod', () {
    SharedPreferences.setMockInitialValues({});
    final now = DateTime.utc(2026, 12, 14, 17); // Toshkent 22:00
    final s = PrayerSnapshot.tryCompute(PlaceSettings.instance, now)!;
    expect(s.next.kind, PrayerKind.fajr);
    expect(s.nextIsTomorrow, true);
    final noon = PrayerSnapshot.tryCompute(
      PlaceSettings.instance,
      DateTime.utc(2026, 12, 14, 5),
    )!;
    expect(noon.nextIsTomorrow, false);
  });

  test('Kompas aniqligi faqat magnitometrga qarab baholanadi', () {
    expect(accuracyLevel(compassAccuracy(3, null)), CompassAccuracy.good);
    expect(accuracyLevel(compassAccuracy(2, 15)), CompassAccuracy.medium);
    expect(accuracyLevel(compassAccuracy(1, 15)), CompassAccuracy.low);
    expect(accuracyLevel(compassAccuracy(0, 15)), CompassAccuracy.low);
    // Magnitometr holati noma'lum: "yaxshi" deyilmaydi.
    expect(accuracyLevel(compassAccuracy(null, 15)), CompassAccuracy.medium);
    expect(accuracyLevel(compassAccuracy(null, null)), CompassAccuracy.low);
  });

  test('Qo\'llanma holati bitta: ekran qayta ochilsa ham bekor qilinadi',
      () async {
    SharedPreferences.setMockInitialValues({});
    final a = GuideProgress.of('test', 3);
    await a.load();
    await a.markDone(1);
    final undo = a.reset();
    final b = GuideProgress.of('test', 3);
    await b.load();
    expect(b.doneCount, 0);
    undo();
    expect(b.isDone(1), true);
  });
}
