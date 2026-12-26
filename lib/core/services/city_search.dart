import 'dart:convert';

import 'package:http/http.dart' as http;

import 'place.dart';

/// Butun dunyo shaharlarini qidirish (Open-Meteo geokodlash, kalit shart emas).
/// Natija vaqt zonasi (IANA) va mamlakat kodini ham beradi.
abstract final class CitySearch {
  static const _host = 'geocoding-api.open-meteo.com';

  /// Internet yo'q yoki xato bo'lsa `null` (bo'sh ro'yxatdan farqli).
  static Future<List<Place>?> search(
    String query, {
    http.Client? client,
  }) async {
    final q = query.trim();
    if (q.length < 2) return const [];
    final c = client ?? http.Client();
    try {
      final uri = Uri.https(_host, '/v1/search', {
        'name': q,
        'count': '12',
        'language': 'en',
        'format': 'json',
      });
      final r = await c.get(uri).timeout(const Duration(seconds: 8));
      if (r.statusCode != 200) return null;
      final json = jsonDecode(utf8.decode(r.bodyBytes));
      final results = json is Map ? json['results'] : null;
      if (results == null) return const [];
      return parse(results as List);
    } on Object {
      return null;
    } finally {
      if (client == null) c.close();
    }
  }

  static List<Place> parse(List results) {
    final out = <Place>[];
    for (final r in results) {
      if (r is! Map) continue;
      final lat = r['latitude'];
      final lon = r['longitude'];
      final name = r['name'];
      if (lat is! num || lon is! num || name is! String) continue;
      final region = [
        r['admin1'],
        r['country'],
      ].whereType<String>().where((e) => e.isNotEmpty && e != name).join(', ');
      out.add(
        Place(
          id: 'c:${r['id'] ?? '${lat.toStringAsFixed(3)},${lon.toStringAsFixed(3)}'}',
          name: name,
          lat: lat.toDouble(),
          lon: lon.toDouble(),
          tzId: r['timezone'] as String?,
          country: (r['country_code'] as String?)?.toUpperCase(),
          region: region.isEmpty ? null : region,
        ),
      );
    }
    return out;
  }
}
