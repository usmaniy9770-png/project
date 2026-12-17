import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tasbeh hisoblagich holati. Hech qanday diniy matn yo'q — faqat son.
/// Maqsad (target) foydalanuvchi tomonidan kiritiladi; 0 = cheksiz.
class TasbehController extends ChangeNotifier {
  TasbehController(this._prefs) {
    _count = _prefs.getInt(_kCount) ?? 0;
    _target = _prefs.getInt(_kTarget) ?? 0;
    final today = _dayKey(DateTime.now());
    _today = _prefs.getString(_kDay) == today ? (_prefs.getInt(_kToday) ?? 0) : 0;
  }

  static const _kCount = 'tasbeh.count';
  static const _kTarget = 'tasbeh.target';
  static const _kToday = 'tasbeh.today';
  static const _kDay = 'tasbeh.day';

  final SharedPreferences _prefs;
  int _count = 0;
  int _target = 0;
  int _today = 0;

  int get count => _count;
  int get target => _target;
  int get today => _today;
  bool get reachedTarget => _target > 0 && _count >= _target;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> increment() async {
    _count++;
    final key = _dayKey(DateTime.now());
    if (_prefs.getString(_kDay) != key) _today = 0;
    _today++;
    notifyListeners();
    await _prefs.setInt(_kCount, _count);
    await _prefs.setInt(_kToday, _today);
    await _prefs.setString(_kDay, key);
  }

  Future<void> reset() async {
    _count = 0;
    notifyListeners();
    await _prefs.setInt(_kCount, 0);
  }

  Future<void> setTarget(int value) async {
    _target = value < 0 ? 0 : value;
    notifyListeners();
    await _prefs.setInt(_kTarget, _target);
  }
}
