import 'dart:convert';

import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geocoding/geocoding.dart' as geo;
import 'package:geolocator/geolocator.dart';

import '../data/app_prefs.dart';
import 'place.dart';
import 'prayer_kind.dart';
import 'prayer_rules.dart';
import 'tz.dart';

enum LocateResult { ok, serviceOff, denied, deniedForever, failed }

/// Joylashuv va hisoblash sozlamalari (namoz vaqtlari + qibla uchun umumiy).
class PlaceSettings extends ChangeNotifier {
  PlaceSettings._();
  static final PlaceSettings instance = PlaceSettings._();

  static const _kPlace = 'loc.place';
  static const _kGpsLat = 'loc.gps.lat';
  static const _kGpsLon = 'loc.gps.lon';
  static const _kGpsTz = 'loc.gps.tz';
  static const _kGpsCc = 'loc.gps.cc';
  static const _kGpsName = 'loc.gps.name';
  static const _kRecent = 'loc.recent';
  static const _kMethod = 'prayer.method';
  static const _kMadhab = 'prayer.madhab';
  static const _kTune = 'prayer.tune';
  static const _maxRecent = 8;

  static const methodNames = <CalculationMethod, String>{
    CalculationMethod.muslim_world_league: 'Muslim World League',
    CalculationMethod.egyptian: 'Misr (Egyptian)',
    CalculationMethod.karachi: 'Karachi',
    CalculationMethod.umm_al_qura: 'Umm al-Qura (Makka)',
    CalculationMethod.turkey: 'Turkiya (Diyonat)',
    CalculationMethod.dubai: 'Dubay',
    CalculationMethod.moon_sighting_committee: 'Moon Sighting Committee',
    CalculationMethod.north_america: 'Shimoliy Amerika (ISNA)',
    CalculationMethod.kuwait: 'Quvayt',
    CalculationMethod.qatar: 'Qatar',
    CalculationMethod.singapore: 'Singapur / Malayziya / Indoneziya',
    CalculationMethod.tehran: 'Tehron (Geofizika instituti)',
  };

  bool _loaded = false;
  bool _hasChosen = false;
  String _placeId = Places.defaultId; // preset id, 'gps' yoki 'c:...'
  double? _gpsLat;
  double? _gpsLon;
  String? _gpsTz;
  String? _gpsCc;
  String? _gpsName;
  List<Place> _recent = const [];
  CalculationMethod? _methodOverride;
  Madhab? _madhabOverride;
  Map<PrayerKind, int> _tune = const {};

  bool get isGps => _placeId == 'gps' && _gpsLat != null;
  String get placeId => _placeId;

  /// Foydalanuvchi joyni hech qachon tanlamagan (birinchi ishga tushirish).
  bool get hasChosenPlace => _hasChosen;

  /// `null` — avtomatik (mamlakat bo'yicha).
  CalculationMethod? get methodOverride => _methodOverride;
  Madhab? get madhabOverride => _madhabOverride;

  PrayerRule get _rule => PrayerRules.forCountry(
    place.country ?? PrayerRules.countryFromTimezone(place.tzId),
  );

  /// Amalda ishlatiladigan usul: qo'lda tanlangan yoki mamlakat bo'yicha.
  CalculationMethod get method => _methodOverride ?? _rule.method;
  Madhab get madhab => _madhabOverride ?? _rule.madhab;

  /// Avtomatik tanlangan usul (qo'lda tanlov bo'lmaganda ham).
  CalculationMethod get autoMethod => _rule.method;
  Madhab get autoMadhab => _rule.madhab;

  /// Har bir vaqt uchun daqiqa tuzatishi (masjid jadvaliga moslash).
  Map<PrayerKind, int> get tune => _tune;

  List<Place> get recent => _recent;

  /// Oxirgi GPS urinishi xatosi; joy yangilansa yoki shahar tanlansa — `null`.
  LocateResult? get gpsFailure => _gpsFailure;
  LocateResult? _gpsFailure;

  /// Har bir tanlov oldingi (hali tugamagan) GPS so'rovini bekor qiladi.
  int _request = 0;

  Place get place {
    if (isGps) {
      return Place(
        id: 'gps',
        name: _gpsName ?? 'Mening joyim (GPS)',
        lat: _gpsLat!,
        lon: _gpsLon!,
        tzId: _gpsTz,
        country: _gpsCc,
      );
    }
    if (_placeId.startsWith('c:')) {
      for (final p in _recent) {
        if (p.id == _placeId) return p;
      }
    }
    return Places.byId(_placeId);
  }

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final p = await AppPrefs.instance;
    _hasChosen = p.containsKey(_kPlace);
    _placeId = p.getString(_kPlace) ?? Places.defaultId;
    _gpsLat = p.getDouble(_kGpsLat);
    _gpsLon = p.getDouble(_kGpsLon);
    _gpsTz = p.getString(_kGpsTz);
    _gpsCc = p.getString(_kGpsCc);
    _gpsName = p.getString(_kGpsName);
    _recent = Place.decodeList(p.getString(_kRecent));
    final m = p.getString(_kMethod);
    _methodOverride = CalculationMethod.values
        .where((e) => e.name == m)
        .firstOrNull;
    final md = p.getString(_kMadhab);
    _madhabOverride = switch (md) {
      'shafi' => Madhab.shafi,
      'hanafi' => Madhab.hanafi,
      _ => null,
    };
    _tune = _decodeTune(p.getString(_kTune));
    _loaded = true;
    notifyListeners();
  }

  Future<void> setPlace(String id) async {
    _request++;
    _placeId = id;
    _hasChosen = true;
    _gpsFailure = null;
    notifyListeners();
    (await AppPrefs.instance).setString(_kPlace, id);
  }

  /// Qidiruvdan tanlangan istalgan shahar.
  Future<void> setCustomPlace(Place p) async {
    _recent = [
      p,
      ..._recent.where((e) => e.id != p.id),
    ].take(_maxRecent).toList();
    final prefs = await AppPrefs.instance;
    await prefs.setString(_kRecent, Place.encodeList(_recent));
    await setPlace(p.id);
  }

  /// `null` — avtomatik.
  Future<void> setMethod(CalculationMethod? m) async {
    _methodOverride = m;
    notifyListeners();
    final p = await AppPrefs.instance;
    m == null ? await p.remove(_kMethod) : await p.setString(_kMethod, m.name);
  }

  /// `null` — avtomatik.
  Future<void> setMadhab(Madhab? m) async {
    _madhabOverride = m;
    notifyListeners();
    final p = await AppPrefs.instance;
    m == null
        ? await p.remove(_kMadhab)
        : await p.setString(_kMadhab, m == Madhab.shafi ? 'shafi' : 'hanafi');
  }

  /// [minutes] — -30..+30; 0 tuzatishni o'chiradi.
  Future<void> setTune(PrayerKind k, int minutes) async {
    final v = minutes.clamp(-30, 30);
    _tune = {
      for (final e in _tune.entries)
        if (e.key != k) e.key: e.value,
      if (v != 0) k: v,
    };
    notifyListeners();
    (await AppPrefs.instance).setString(
      _kTune,
      jsonEncode({for (final e in _tune.entries) e.key.name: e.value}),
    );
  }

  static Map<PrayerKind, int> _decodeTune(String? s) {
    if (s == null) return const {};
    try {
      final j = jsonDecode(s) as Map;
      return {
        for (final k in PrayerKind.values)
          if (j[k.name] is int && j[k.name] != 0) k: j[k.name] as int,
      };
    } on Object {
      return const {};
    }
  }

  /// GPS orqali joylashuvni aniqlaydi. Kutish paytida foydalanuvchi shaharni
  /// o'zi tanlasa, natija tashlab yuboriladi: uning tanlovi ustun.
  Future<LocateResult> useGps() async {
    final request = ++_request;
    final r = await _locate(request, interactive: true);
    if (request == _request) {
      _gpsFailure = r == LocateResult.ok ? null : r;
      notifyListeners();
    }
    return r;
  }

  /// GPS rejimida ilova ochilganda joyni (va vaqt zonasini) jimgina yangilaydi:
  /// foydalanuvchi boshqa shahar/mamlakatga borsa, vaqtlar o'zi to'g'rilanadi.
  /// Ruxsat so'ralmaydi.
  Future<void> refreshGpsSilently() async {
    if (!isGps) return;
    final request = _request;
    await _locate(request, interactive: false);
  }

  Future<LocateResult> _locate(int request, {required bool interactive}) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocateResult.serviceOff;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied && interactive) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied) return LocateResult.denied;
      if (perm == LocationPermission.deniedForever) {
        return LocateResult.deniedForever;
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 20),
        ),
      );
      if (request != _request) return LocateResult.ok;

      // Vaqt zonasi: GPS qurilma turgan joy — qurilma zonasi shu joyniki.
      String? tzId = _gpsTz;
      try {
        final id = (await FlutterTimezone.getLocalTimezone()).identifier;
        if (Tz.location(id) != null) tzId = id;
      } on Object {
        // Eski qiymat qoladi.
      }

      // Mamlakat va shahar nomi (internet bo'lmasa — vaqt zonasidan taxmin).
      String? cc;
      String? city;
      try {
        final marks = await geo.Geocoding()
            .placemarkFromCoordinates(pos.latitude, pos.longitude)
            .timeout(const Duration(seconds: 8));
        if (marks.isNotEmpty) {
          cc = marks.first.isoCountryCode;
          city = marks.first.locality?.isNotEmpty == true
              ? marks.first.locality
              : marks.first.subAdministrativeArea;
        }
      } on Object {
        // Offlayn.
      }
      cc ??= PrayerRules.countryFromTimezone(tzId);
      if (request != _request) return LocateResult.ok;

      _gpsLat = pos.latitude;
      _gpsLon = pos.longitude;
      _gpsTz = tzId;
      _gpsCc = cc?.toUpperCase();
      _gpsName = city == null || city.isEmpty
          ? 'Mening joyim (GPS)'
          : '$city (GPS)';
      _placeId = 'gps';
      _hasChosen = true;
      final p = await AppPrefs.instance;
      await p.setDouble(_kGpsLat, pos.latitude);
      await p.setDouble(_kGpsLon, pos.longitude);
      tzId == null ? await p.remove(_kGpsTz) : await p.setString(_kGpsTz, tzId);
      _gpsCc == null
          ? await p.remove(_kGpsCc)
          : await p.setString(_kGpsCc, _gpsCc!);
      await p.setString(_kGpsName, _gpsName!);
      if (request == _request) await p.setString(_kPlace, 'gps');
      notifyListeners();
      return LocateResult.ok;
    } catch (_) {
      return LocateResult.failed;
    }
  }
}
