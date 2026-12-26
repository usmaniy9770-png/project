import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// IANA vaqt zonalari bazasi (yozgi/qishki vaqt avtomatik hisobga olinadi).
abstract final class Tz {
  static bool _ready = false;

  static void ensure() {
    if (_ready) return;
    tzdata.initializeTimeZones();
    _ready = true;
  }

  static tz.Location? location(String? id) {
    if (id == null || id.isEmpty) return null;
    ensure();
    try {
      return tz.getLocation(id);
    } on Object {
      return null;
    }
  }

  /// [id] zonasining shu mahalliy sana TUSHLIGIDAGI UTC siljishi.
  static Duration? offsetOnDate(String? id, int y, int m, int d) {
    final loc = location(id);
    if (loc == null) return null;
    return tz.TZDateTime(loc, y, m, d, 12).timeZoneOffset;
  }

  /// [id] zonasining berilgan vaqt nuqtasidagi UTC siljishi.
  static Duration? offsetAt(String? id, DateTime instant) {
    final loc = location(id);
    if (loc == null) return null;
    return tz.TZDateTime.from(instant.toUtc(), loc).timeZoneOffset;
  }
}
