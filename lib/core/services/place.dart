/// Joylashuv: aniq koordinata + (shahar bo'lsa) UTC siljishi.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.lat,
    required this.lon,
    this.utcOffsetHours,
  });

  final String id;
  final String name;
  final double lat;
  final double lon;

  /// null bo'lsa — qurilma vaqt zonasi ishlatiladi (GPS rejimi).
  final double? utcOffsetHours;

  Duration? get utcOffset => utcOffsetHours == null
      ? null
      : Duration(minutes: (utcOffsetHours! * 60).round());
}

abstract final class Places {
  static const defaultId = 'toshkent';

  static const presets = <Place>[
    Place(
      id: 'toshkent',
      name: 'Toshkent',
      lat: 41.2995,
      lon: 69.2401,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'samarqand',
      name: 'Samarqand',
      lat: 39.6542,
      lon: 66.9597,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'buxoro',
      name: 'Buxoro',
      lat: 39.7747,
      lon: 64.4286,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'andijon',
      name: 'Andijon',
      lat: 40.7821,
      lon: 72.3442,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'namangan',
      name: 'Namangan',
      lat: 41.0011,
      lon: 71.6683,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'fargona',
      name: 'Farg\'ona',
      lat: 40.3864,
      lon: 71.7864,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'jizzax',
      name: 'Jizzax',
      lat: 40.1158,
      lon: 67.8422,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'guliston',
      name: 'Guliston',
      lat: 40.4897,
      lon: 68.7842,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'navoiy',
      name: 'Navoiy',
      lat: 40.0844,
      lon: 65.3792,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'qarshi',
      name: 'Qarshi',
      lat: 38.8606,
      lon: 65.7891,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'termiz',
      name: 'Termiz',
      lat: 37.2242,
      lon: 67.2783,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'urganch',
      name: 'Urganch',
      lat: 41.5500,
      lon: 60.6333,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'nukus',
      name: 'Nukus',
      lat: 42.4531,
      lon: 59.6103,
      utcOffsetHours: 5,
    ),
    Place(
      id: 'makka',
      name: 'Makka',
      lat: 21.4225,
      lon: 39.8262,
      utcOffsetHours: 3,
    ),
    Place(
      id: 'madina',
      name: 'Madina',
      lat: 24.4672,
      lon: 39.6024,
      utcOffsetHours: 3,
    ),
  ];

  static Place byId(String id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);
}
