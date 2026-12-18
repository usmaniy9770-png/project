import 'package:adhan/adhan.dart';

/// Mamlakat bo'yicha odatiy hisoblash usuli va Asr qoidasi.
class PrayerRule {
  const PrayerRule(this.method, this.madhab);
  final CalculationMethod method;
  final Madhab madhab;
}

/// Har bir mamlakatda masjidlar odatda qaysi rasmiy jadvalga amal qilishi.
/// Foydalanuvchi bu tanlovni sozlamalarda o'zgartira oladi.
///
/// Turkiya: Diyonat formulasi (Bomdod 18°, Xufton 17°, Diyonat tuzatishlari,
/// Asr — 1 soya). Aladhan API (method 13) bilan Ankara uchun daqiqasigacha mos.
abstract final class PrayerRules {
  static const fallback = PrayerRule(
    CalculationMethod.muslim_world_league,
    Madhab.shafi,
  );

  static const _hanafiMwl = PrayerRule(
    CalculationMethod.muslim_world_league,
    Madhab.hanafi,
  );
  static const _karachi = PrayerRule(CalculationMethod.karachi, Madhab.hanafi);

  static const _byCountry = <String, PrayerRule>{
    // Turkiya
    'TR': PrayerRule(CalculationMethod.turkey, Madhab.shafi),
    // Markaziy Osiyo va MDH: Hanafiy Asr
    'UZ': _hanafiMwl,
    'KZ': _hanafiMwl,
    'KG': _hanafiMwl,
    'TJ': _hanafiMwl,
    'TM': _hanafiMwl,
    'AZ': _hanafiMwl,
    'RU': _hanafiMwl,
    // Janubiy Osiyo
    'PK': _karachi,
    'IN': _karachi,
    'BD': _karachi,
    'AF': _karachi,
    // Arabiston yarim oroli
    'SA': PrayerRule(CalculationMethod.umm_al_qura, Madhab.shafi),
    'YE': PrayerRule(CalculationMethod.umm_al_qura, Madhab.shafi),
    'OM': PrayerRule(CalculationMethod.umm_al_qura, Madhab.shafi),
    'BH': PrayerRule(CalculationMethod.umm_al_qura, Madhab.shafi),
    'AE': PrayerRule(CalculationMethod.dubai, Madhab.shafi),
    'KW': PrayerRule(CalculationMethod.kuwait, Madhab.shafi),
    'QA': PrayerRule(CalculationMethod.qatar, Madhab.shafi),
    // Misr va Shom
    'EG': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'SD': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'LY': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'SY': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'IQ': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'LB': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'JO': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    'PS': PrayerRule(CalculationMethod.egyptian, Madhab.shafi),
    // Janubi-Sharqiy Osiyo
    'SG': PrayerRule(CalculationMethod.singapore, Madhab.shafi),
    'MY': PrayerRule(CalculationMethod.singapore, Madhab.shafi),
    'ID': PrayerRule(CalculationMethod.singapore, Madhab.shafi),
    'BN': PrayerRule(CalculationMethod.singapore, Madhab.shafi),
    // Eron
    'IR': PrayerRule(CalculationMethod.tehran, Madhab.shafi),
    // Shimoliy Amerika va Buyuk Britaniya
    'US': PrayerRule(CalculationMethod.north_america, Madhab.shafi),
    'CA': PrayerRule(CalculationMethod.north_america, Madhab.shafi),
    'GB': PrayerRule(CalculationMethod.moon_sighting_committee, Madhab.shafi),
  };

  /// [country] — ISO 3166-1 alpha-2 (masalan "TR"). Noma'lum bo'lsa MWL.
  static PrayerRule forCountry(String? country) =>
      _byCountry[country?.toUpperCase()] ?? fallback;

  /// Mamlakat noma'lum (GPS, internet yo'q) bo'lganda vaqt zonasidan taxmin.
  static String? countryFromTimezone(String? tzId) => switch (tzId) {
    'Europe/Istanbul' => 'TR',
    'Asia/Tashkent' || 'Asia/Samarkand' => 'UZ',
    'Asia/Almaty' || 'Asia/Aqtobe' || 'Asia/Aqtau' => 'KZ',
    'Asia/Bishkek' => 'KG',
    'Asia/Dushanbe' => 'TJ',
    'Asia/Ashgabat' => 'TM',
    'Asia/Baku' => 'AZ',
    'Asia/Riyadh' => 'SA',
    'Asia/Dubai' => 'AE',
    'Asia/Kuwait' => 'KW',
    'Asia/Qatar' => 'QA',
    'Africa/Cairo' => 'EG',
    'Asia/Karachi' => 'PK',
    'Asia/Kolkata' || 'Asia/Calcutta' => 'IN',
    'Asia/Dhaka' => 'BD',
    'Asia/Kabul' => 'AF',
    'Asia/Tehran' => 'IR',
    'Asia/Baghdad' => 'IQ',
    'Asia/Amman' => 'JO',
    'Asia/Jakarta' => 'ID',
    'Asia/Kuala_Lumpur' => 'MY',
    'Asia/Singapore' => 'SG',
    'Europe/London' => 'GB',
    'Europe/Moscow' => 'RU',
    'America/New_York' ||
    'America/Chicago' ||
    'America/Denver' ||
    'America/Los_Angeles' => 'US',
    'America/Toronto' => 'CA',
    _ => null,
  };
}
