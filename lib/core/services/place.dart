import 'dart:convert';

import 'tz.dart';

/// Joylashuv: aniq koordinata + IANA vaqt zonasi + mamlakat.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.utcOffsetHours,
    this.tzId,
    this.country,
    this.region,
  });

  final String id;
  final String name;
  final double lat;
  final double lon;

  /// Qat'iy siljish (faqat tz yo'q bo'lganda, masalan testlarda).
  final double? utcOffsetHours;

  /// IANA vaqt zonasi (masalan "Europe/Istanbul"): yozgi vaqt avtomatik.
  /// `null` va siljish ham yo'q bo'lsa — qurilma vaqt zonasi ishlatiladi.
  final String? tzId;

  /// ISO 3166-1 alpha-2 ("TR"): hisoblash usulini avtomatik tanlash uchun.
  final String? country;

  /// Qo'shimcha aniqlik: "Ankara, Turkiya".
  final String? region;

  /// Shu mahalliy sana (tushlik)dagi UTC siljishi.
  Duration? offsetOnDate(int y, int m, int d) =>
      Tz.offsetOnDate(tzId, y, m, d) ?? _fixed;

  /// Berilgan vaqt nuqtasidagi UTC siljishi.
  Duration? offsetAt(DateTime instant) => Tz.offsetAt(tzId, instant) ?? _fixed;

  Duration? get _fixed => utcOffsetHours == null
      ? null
      : Duration(minutes: (utcOffsetHours! * 60).round());

  /// Eski nom: tz bo'lmasa qat'iy siljish.
  Duration? get utcOffset => _fixed;

  Place copyWith({
    String? name,
    double? lat,
    double? lon,
    String? tzId,
    String? country,
    String? region,
  }) => Place(
    id: id,
    name: name ?? this.name,
    lat: lat ?? this.lat,
    lon: lon ?? this.lon,
    utcOffsetHours: utcOffsetHours,
    tzId: tzId ?? this.tzId,
    country: country ?? this.country,
    region: region ?? this.region,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'lat': lat,
    'lon': lon,
    'tz': tzId,
    'cc': country,
    'region': region,
  };

  static Place? fromJson(Object? j) {
    if (j is! Map) return null;
    final lat = j['lat'];
    final lon = j['lon'];
    final id = j['id'];
    final name = j['name'];
    if (lat is! num || lon is! num || id is! String || name is! String) {
      return null;
    }
    return Place(
      id: id,
      name: name,
      lat: lat.toDouble(),
      lon: lon.toDouble(),
      tzId: j['tz'] as String?,
      country: j['cc'] as String?,
      region: j['region'] as String?,
    );
  }

  static String encodeList(List<Place> l) =>
      jsonEncode([for (final p in l) p.toJson()]);

  static List<Place> decodeList(String? s) {
    if (s == null) return const [];
    try {
      final j = jsonDecode(s);
      if (j is! List) return const [];
      return [for (final e in j) ?fromJson(e)];
    } on Object {
      return const [];
    }
  }
}

abstract final class Places {
  static const defaultId = 'toshkent';

  /// O'zbekiston shaharlari + mashhur jahon shaharlari. Boshqa istalgan joy
  /// qidiruv orqali topiladi.
  static const presets = <Place>[
    Place(
      id: 'toshkent',
      name: 'Toshkent',
      lat: 41.2995,
      lon: 69.2401,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'samarqand',
      name: 'Samarqand',
      lat: 39.6542,
      lon: 66.9597,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'buxoro',
      name: 'Buxoro',
      lat: 39.7747,
      lon: 64.4286,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'andijon',
      name: 'Andijon',
      lat: 40.7821,
      lon: 72.3442,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'namangan',
      name: 'Namangan',
      lat: 41.0011,
      lon: 71.6683,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'fargona',
      name: 'Farg\'ona',
      lat: 40.3864,
      lon: 71.7864,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'jizzax',
      name: 'Jizzax',
      lat: 40.1158,
      lon: 67.8422,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'guliston',
      name: 'Guliston',
      lat: 40.4897,
      lon: 68.7842,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'navoiy',
      name: 'Navoiy',
      lat: 40.0844,
      lon: 65.3792,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'qarshi',
      name: 'Qarshi',
      lat: 38.8606,
      lon: 65.7891,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'termiz',
      name: 'Termiz',
      lat: 37.2242,
      lon: 67.2783,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'urganch',
      name: 'Urganch',
      lat: 41.55,
      lon: 60.6333,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'nukus',
      name: 'Nukus',
      lat: 42.4531,
      lon: 59.6103,
      tzId: 'Asia/Tashkent',
      country: 'UZ',
    ),
    Place(
      id: 'makka',
      name: 'Makka',
      lat: 21.4225,
      lon: 39.8262,
      tzId: 'Asia/Riyadh',
      country: 'SA',
    ),
    Place(
      id: 'madina',
      name: 'Madina',
      lat: 24.4672,
      lon: 39.6024,
      tzId: 'Asia/Riyadh',
      country: 'SA',
    ),
    Place(
      id: 'istanbul',
      name: 'Istanbul',
      lat: 41.0082,
      lon: 28.9784,
      tzId: 'Europe/Istanbul',
      country: 'TR',
    ),
    Place(
      id: 'ankara',
      name: 'Ankara',
      lat: 39.9334,
      lon: 32.8597,
      tzId: 'Europe/Istanbul',
      country: 'TR',
    ),
    Place(
      id: 'qohira',
      name: 'Qohira',
      lat: 30.0444,
      lon: 31.2357,
      tzId: 'Africa/Cairo',
      country: 'EG',
    ),
    Place(
      id: 'dubay',
      name: 'Dubay',
      lat: 25.2048,
      lon: 55.2708,
      tzId: 'Asia/Dubai',
      country: 'AE',
    ),
    Place(
      id: 'riyod',
      name: 'Riyod',
      lat: 24.7136,
      lon: 46.6753,
      tzId: 'Asia/Riyadh',
      country: 'SA',
    ),
    Place(
      id: 'quddus',
      name: 'Quddus',
      lat: 31.7683,
      lon: 35.2137,
      tzId: 'Asia/Jerusalem',
      country: 'PS',
    ),
    Place(
      id: 'bagdod',
      name: 'Bag\'dod',
      lat: 33.3152,
      lon: 44.3661,
      tzId: 'Asia/Baghdad',
      country: 'IQ',
    ),
    Place(
      id: 'tehron',
      name: 'Tehron',
      lat: 35.6892,
      lon: 51.389,
      tzId: 'Asia/Tehran',
      country: 'IR',
    ),
    Place(
      id: 'karachi',
      name: 'Karachi',
      lat: 24.8607,
      lon: 67.0011,
      tzId: 'Asia/Karachi',
      country: 'PK',
    ),
    Place(
      id: 'dehli',
      name: 'Dehli',
      lat: 28.6139,
      lon: 77.209,
      tzId: 'Asia/Kolkata',
      country: 'IN',
    ),
    Place(
      id: 'dakka',
      name: 'Dakka',
      lat: 23.8103,
      lon: 90.4125,
      tzId: 'Asia/Dhaka',
      country: 'BD',
    ),
    Place(
      id: 'jakarta',
      name: 'Jakarta',
      lat: -6.2088,
      lon: 106.8456,
      tzId: 'Asia/Jakarta',
      country: 'ID',
    ),
    Place(
      id: 'kualalumpur',
      name: 'Kuala-Lumpur',
      lat: 3.139,
      lon: 101.6869,
      tzId: 'Asia/Kuala_Lumpur',
      country: 'MY',
    ),
    Place(
      id: 'olmaota',
      name: 'Olmaota',
      lat: 43.2389,
      lon: 76.8897,
      tzId: 'Asia/Almaty',
      country: 'KZ',
    ),
    Place(
      id: 'bishkek',
      name: 'Bishkek',
      lat: 42.8746,
      lon: 74.5698,
      tzId: 'Asia/Bishkek',
      country: 'KG',
    ),
    Place(
      id: 'dushanbe',
      name: 'Dushanbe',
      lat: 38.5598,
      lon: 68.787,
      tzId: 'Asia/Dushanbe',
      country: 'TJ',
    ),
    Place(
      id: 'ashgabat',
      name: 'Ashgabat',
      lat: 37.9601,
      lon: 58.3261,
      tzId: 'Asia/Ashgabat',
      country: 'TM',
    ),
    Place(
      id: 'boku',
      name: 'Boku',
      lat: 40.4093,
      lon: 49.8671,
      tzId: 'Asia/Baku',
      country: 'AZ',
    ),
    Place(
      id: 'moskva',
      name: 'Moskva',
      lat: 55.7558,
      lon: 37.6173,
      tzId: 'Europe/Moscow',
      country: 'RU',
    ),
    Place(
      id: 'london',
      name: 'London',
      lat: 51.5074,
      lon: -0.1278,
      tzId: 'Europe/London',
      country: 'GB',
    ),
    Place(
      id: 'parij',
      name: 'Parij',
      lat: 48.8566,
      lon: 2.3522,
      tzId: 'Europe/Paris',
      country: 'FR',
    ),
    Place(
      id: 'berlin',
      name: 'Berlin',
      lat: 52.52,
      lon: 13.405,
      tzId: 'Europe/Berlin',
      country: 'DE',
    ),
    Place(
      id: 'nyuyork',
      name: 'Nyu-York',
      lat: 40.7128,
      lon: -74.006,
      tzId: 'America/New_York',
      country: 'US',
    ),
    Place(
      id: 'toronto',
      name: 'Toronto',
      lat: 43.6532,
      lon: -79.3832,
      tzId: 'America/Toronto',
      country: 'CA',
    ),
    Place(
      id: 'seul',
      name: 'Seul',
      lat: 37.5665,
      lon: 126.978,
      tzId: 'Asia/Seoul',
      country: 'KR',
    ),
    Place(
      id: 'tokio',
      name: 'Tokio',
      lat: 35.6762,
      lon: 139.6503,
      tzId: 'Asia/Tokyo',
      country: 'JP',
    ),
  ];

  static Place byId(String id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);

  static bool isPreset(String id) => presets.any((p) => p.id == id);
}
