import 'package:adhan/adhan.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import '../data/app_prefs.dart';
import 'place.dart';

enum LocateResult { ok, serviceOff, denied, deniedForever, failed }

/// Joylashuv va hisoblash sozlamalari (namoz vaqtlari + qibla uchun umumiy).
class PlaceSettings extends ChangeNotifier {
  PlaceSettings._();
  static final PlaceSettings instance = PlaceSettings._();

  static const _kPlace = 'loc.place';
  static const _kGpsLat = 'loc.gps.lat';
  static const _kGpsLon = 'loc.gps.lon';
  static const _kMethod = 'prayer.method';
  static const _kMadhab = 'prayer.madhab';

  /// Foydalanuvchi tanlamasa: MWL + Hanafiy Asr. Sozlamalarda o'zgartiriladi.
  static const defaultMethod = CalculationMethod.muslim_world_league;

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
  };

  bool _loaded = false;
  String _placeId = Places.defaultId; // yoki 'gps'
  double? _gpsLat;
  double? _gpsLon;
  CalculationMethod _method = defaultMethod;
  Madhab _madhab = Madhab.hanafi;

  bool get isGps => _placeId == 'gps' && _gpsLat != null;
  CalculationMethod get method => _method;
  Madhab get madhab => _madhab;
  String get placeId => _placeId;

  Place get place => isGps
      ? Place(
          id: 'gps',
          name: 'Mening joyim (GPS)',
          lat: _gpsLat!,
          lon: _gpsLon!,
        )
      : Places.byId(_placeId);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final p = await AppPrefs.instance;
    _placeId = p.getString(_kPlace) ?? Places.defaultId;
    _gpsLat = p.getDouble(_kGpsLat);
    _gpsLon = p.getDouble(_kGpsLon);
    final m = p.getString(_kMethod);
    _method = CalculationMethod.values.firstWhere(
      (e) => e.name == m,
      orElse: () => defaultMethod,
    );
    _madhab = p.getString(_kMadhab) == 'shafi' ? Madhab.shafi : Madhab.hanafi;
    _loaded = true;
    notifyListeners();
  }

  Future<void> setPlace(String id) async {
    _placeId = id;
    notifyListeners();
    (await AppPrefs.instance).setString(_kPlace, id);
  }

  Future<void> setMethod(CalculationMethod m) async {
    _method = m;
    notifyListeners();
    (await AppPrefs.instance).setString(_kMethod, m.name);
  }

  Future<void> setMadhab(Madhab m) async {
    _madhab = m;
    notifyListeners();
    (await AppPrefs.instance).setString(
      _kMadhab,
      m == Madhab.shafi ? 'shafi' : 'hanafi',
    );
  }

  /// GPS orqali joylashuvni aniqlaydi.
  Future<LocateResult> useGps() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocateResult.serviceOff;
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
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
      _gpsLat = pos.latitude;
      _gpsLon = pos.longitude;
      _placeId = 'gps';
      notifyListeners();
      final p = await AppPrefs.instance;
      await p.setDouble(_kGpsLat, pos.latitude);
      await p.setDouble(_kGpsLon, pos.longitude);
      await p.setString(_kPlace, 'gps');
      return LocateResult.ok;
    } catch (_) {
      return LocateResult.failed;
    }
  }
}
