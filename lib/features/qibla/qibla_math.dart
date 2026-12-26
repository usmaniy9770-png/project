import 'dart:math' as math;

import 'package:adhan/adhan.dart';

/// Burchakni 0..360 oralig'iga keltiradi.
double normalizeDegrees(double d) => ((d % 360) + 360) % 360;

/// [from] dan [to] ga eng qisqa burilish: -180..180, musbat — o'ngga.
double shortestTurn(double from, double to) {
  final d = normalizeDegrees(to - from);
  return d > 180 ? d - 360 : d;
}

/// Ko'rsatiladigan butun daraja: 359.7 -> 0 (360 emas).
int wholeDegrees(double d) => normalizeDegrees(d).round() % 360;

/// Qibla burchagi: HAQIQIY (geografik) shimoldan soat mili bo'yicha.
double qiblaBearing(double lat, double lon) =>
    normalizeDegrees(Qibla(Coordinates(lat, lon)).direction);

/// Makkagacha katta doira bo'yicha masofa, km.
double distanceToMakkahKm(double lat, double lon) {
  const earthKm = 6371.0088;
  double rad(double d) => d * math.pi / 180;
  final m = Qibla.MAKKAH;
  final dLat = rad(m.latitude - lat);
  final dLon = rad(m.longitude - lon);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(rad(lat)) *
          math.cos(rad(m.latitude)) *
          math.pow(math.sin(dLon / 2), 2);
  return 2 * earthKm * math.asin(math.min(1, math.sqrt(a)));
}

/// Shu masofadan yaqinda shahar koordinatasi bo'yicha burchak ma'nosiz.
const nearMakkahKm = 5.0;

/// "3 521 km" (mingliklar ingichka bo'shliq bilan).
String formatKm(double km) {
  if (km < 1) return '1 km dan kam';
  final s = km.round().toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write('\u2009');
    b.write(s[i]);
  }
  return '$b km';
}

/// Sakkiz tomondan eng yaqini: "janubi-g'arb".
String directionName(double bearing) => const [
  'shimol',
  'shimoli-sharq',
  'sharq',
  'janubi-sharq',
  'janub',
  'janubi-g\'arb',
  'g\'arb',
  'shimoli-g\'arb',
][(normalizeDegrees(bearing) / 45).round() % 8];

enum CompassAccuracy { good, medium, low }

/// flutter_compass'ning o'z aniqligi barcha sensorlar (akselerometr ham)
/// holatini aralashtiradi: magnit buzilgan bo'lsa ham "yuqori" chiqishi mumkin.
/// Shuning uchun [magnet] — faqat magnitometr holati (0..3) — ishlatiladi; u
/// noma'lum bo'lsa natija "o'rta" dan yuqori ko'rsatilmaydi.
double? compassAccuracy(int? magnet, double? plugin) => switch (magnet) {
  3 => 15,
  2 => 30,
  1 => 45,
  null => plugin == null ? null : math.max(30.0, plugin),
  _ => null,
};

/// Shartli son: 15 (yuqori), 30 (o'rta), 45 (past), null (ishonchsiz yoki
/// noma'lum). Noma'lum ham past deb olinadi.
CompassAccuracy accuracyLevel(double? accuracy) => switch (accuracy) {
  null => CompassAccuracy.low,
  <= 20 => CompassAccuracy.good,
  <= 35 => CompassAccuracy.medium,
  _ => CompassAccuracy.low,
};

/// "Qiblaga qaradi" holati. Chegarada titramasligi uchun kirish va chiqish
/// chegaralari har xil: 4 gradusda kiradi, 6 dan oshsa chiqadi.
class AlignmentTracker {
  static const enter = 4.0;
  static const leave = 6.0;

  bool aligned = false;

  /// Holat endigina "qaradi" ga o'tgan bo'lsa `true` qaytaradi.
  bool update(double? turn, {required bool reliable}) {
    final was = aligned;
    aligned = turn != null && reliable && turn.abs() <= (was ? leave : enter);
    return aligned && !was;
  }
}
