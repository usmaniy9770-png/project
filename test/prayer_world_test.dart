import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/services/city_search.dart';
import 'package:hidayat/core/services/location_settings.dart';
import 'package:hidayat/core/services/notification_service.dart';
import 'package:hidayat/core/services/notify_settings.dart';
import 'package:hidayat/core/services/place.dart';
import 'package:hidayat/core/services/prayer_rules.dart';
import 'package:hidayat/core/services/prayer_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  List<String> clocks(Place p, DateTime d, CalculationMethod m, Madhab a,
          {Map<PrayerKind, int> tune = const {}}) =>
      [for (final e in PrayerService.forDay(p, d, m, a, tune: tune)) e.clock];

  test('Ankara 18-dek-2026: Diyonat (Aladhan method 13) bilan bir xil', () {
    final ankara = Places.byId('ankara');
    final c = clocks(
      ankara,
      DateTime(2026, 12, 18),
      CalculationMethod.turkey,
      Madhab.shafi,
    );
    expect(c, ['06:27', '07:58', '12:50', '15:12', '17:32', '18:57']);
  });

  test('Turkiya avtomatik: Diyonat + standart Asr', () {
    expect(PrayerRules.forCountry('TR').method, CalculationMethod.turkey);
    expect(PrayerRules.forCountry('TR').madhab, Madhab.shafi);
    expect(PrayerRules.forCountry('UZ').madhab, Madhab.hanafi);
    expect(PrayerRules.forCountry('SA').method, CalculationMethod.umm_al_qura);
    expect(PrayerRules.forCountry(null).method,
        CalculationMethod.muslim_world_league);
    expect(PrayerRules.countryFromTimezone('Europe/Istanbul'), 'TR');
  });

  test('Joy tanlansa usul o\'zi almashadi, qo\'lda tanlov ustun', () async {
    SharedPreferences.setMockInitialValues({});
    final s = PlaceSettings.instance;
    await s.setMethod(null);
    await s.setMadhab(null);
    await s.setPlace('ankara');
    expect(s.method, CalculationMethod.turkey);
    expect(s.madhab, Madhab.shafi);
    await s.setPlace('toshkent');
    expect(s.method, CalculationMethod.muslim_world_league);
    expect(s.madhab, Madhab.hanafi);
    await s.setMethod(CalculationMethod.karachi);
    expect(s.method, CalculationMethod.karachi);
    await s.setMethod(null);
    await s.setPlace('toshkent');
  });

  test('Yozgi/qishki vaqt: London yozda UTC+1, qishda UTC+0', () {
    final london = Places.byId('london');
    expect(london.offsetOnDate(2026, 7, 1), const Duration(hours: 1));
    expect(london.offsetOnDate(2026, 1, 1), Duration.zero);
    final summer = PrayerService.forDay(
      london,
      DateTime(2026, 7, 1),
      CalculationMethod.muslim_world_league,
      Madhab.shafi,
    );
    // Iyulda Peshin ~13:00 (BST), qishdagi 12:00 emas.
    expect(summer[2].instant.toUtc().hour, 12);
    expect(summer[2].clock.startsWith('13:'), true);
  });

  test('Daqiqa tuzatish ishlaydi', () {
    final p = Places.byId('ankara');
    final d = DateTime(2026, 12, 18);
    final base = PrayerService.forDay(
      p,
      d,
      CalculationMethod.turkey,
      Madhab.shafi,
    );
    final tuned = PrayerService.forDay(
      p,
      d,
      CalculationMethod.turkey,
      Madhab.shafi,
      tune: const {PrayerKind.fajr: 5, PrayerKind.isha: -3},
    );
    expect(tuned[0].instant.difference(base[0].instant).inMinutes, 5);
    expect(tuned[5].instant.difference(base[5].instant).inMinutes, -3);
    expect(tuned[2].instant, base[2].instant);
  });

  group('Bildirishnoma rejasi', () {
    Future<NotifySettings> notify({int lead = 10}) async {
      SharedPreferences.setMockInitialValues({});
      final n = NotifySettings.instance;
      await n.setEnabled(true);
      await n.setLead(lead);
      for (final k in PrayerKind.values) {
        await n.setKind(k, NotifySettings.defaultKinds.contains(k));
      }
      return n;
    }

    test('Namoz vaqti va eslatma ikkalasi bor, hammasi kelajakda, tartibli',
        () async {
      final n = await notify();
      final s = PlaceSettings.instance;
      await s.setPlace('ankara');
      // Ankara 18-dek 05:00 (UTC+3) = 02:00 UTC.
      final now = DateTime.utc(2026, 12, 18, 2);
      final plan = NotificationService.buildPlan(s, n, now);
      expect(plan.first.title, 'Bomdodga 10 daqiqa qoldi');
      expect(plan[1].title, 'Bomdod vaqti kirdi');
      expect(plan[0].isReminder, true);
      expect(plan[1].isReminder, false);
      // Bomdod 06:27 (UTC+3) = 03:27 UTC; eslatma 03:17 UTC.
      expect(plan[0].at, DateTime.utc(2026, 12, 18, 3, 17));
      expect(plan[1].at, DateTime.utc(2026, 12, 18, 3, 27));
      for (var i = 1; i < plan.length; i++) {
        expect(plan[i].at.isBefore(plan[i - 1].at), false);
      }
      expect(plan.every((e) => e.at.isAfter(now)), true);
      expect(plan.length <= 60, true);
      // Quyosh chiqishi uchun xabar yo'q.
      expect(plan.any((e) => e.title.contains('Quyosh')), false);
      await s.setPlace('toshkent');
    });

    test('Eslatma o\'chiq (0) bo\'lsa faqat vaqt kirganda', () async {
      final n = await notify(lead: 0);
      final plan = NotificationService.buildPlan(
        PlaceSettings.instance,
        n,
        DateTime.utc(2026, 12, 18),
      );
      expect(plan.every((e) => e.title.endsWith('vaqti kirdi')), true);
    });

    test('Maxsus daqiqa (7) va o\'chirilgan namoz hisobga olinadi', () async {
      final n = await notify(lead: 7);
      await n.setKind(PrayerKind.dhuhr, false);
      final plan = NotificationService.buildPlan(
        PlaceSettings.instance,
        n,
        DateTime.utc(2026, 12, 18),
      );
      expect(plan.any((e) => e.title == 'Asrga 7 daqiqa qoldi'), true);
      expect(plan.any((e) => e.title.contains('Peshin')), false);
    });
  });

  test('Qidiruv natijasi o\'qiladi (Open-Meteo formati)', () {
    final r = CitySearch.parse([
      {
        'id': 323786,
        'name': 'Ankara',
        'latitude': 39.91987,
        'longitude': 32.85427,
        'country_code': 'TR',
        'timezone': 'Europe/Istanbul',
        'country': 'Republic of Türkiye',
        'admin1': 'Ankara',
      },
      {'bad': true},
    ]);
    expect(r.length, 1);
    expect(r.first.id, 'c:323786');
    expect(r.first.country, 'TR');
    expect(r.first.tzId, 'Europe/Istanbul');
    expect(r.first.region, 'Republic of Türkiye');
    final back = Place.fromJson(r.first.toJson())!;
    expect(back.tzId, 'Europe/Istanbul');
    expect(back.lat, closeTo(39.91987, 1e-9));
  });
}
