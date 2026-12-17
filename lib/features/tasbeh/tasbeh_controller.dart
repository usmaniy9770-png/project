import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/util/app_clock.dart';

/// Tasbeh hisoblagich holati. Hech qanday diniy matn yo'q — faqat son.
/// Maqsad (target) foydalanuvchi tomonidan kiritiladi; 0 = cheksiz.
class TasbehController extends ChangeNotifier {
  TasbehController(this._prefs) {
    _count = _prefs.getInt(_kCount) ?? 0;
    _target = _prefs.getInt(_kTarget) ?? 0;
    _day = _prefs.getString(_kDay) ?? '';
    _today = _prefs.getInt(_kToday) ?? 0;
  }

  /// Ekran yopib-ochilganda ham bitta nusxa ishlaydi: "Bekor qilish" xabari
  /// ekrandan uzoqroq yashaydi va eski nusxaga yozib qo'ymasligi kerak.
  static TasbehController shared(SharedPreferences prefs) {
    final s = _shared;
    if (s != null && identical(s._prefs, prefs)) return s;
    return _shared = TasbehController(prefs);
  }

  static TasbehController? _shared;

  static const _kCount = 'tasbeh.count';
  static const _kTarget = 'tasbeh.target';
  static const _kToday = 'tasbeh.today';
  static const _kDay = 'tasbeh.day';

  static const maxTarget = 100000;

  final SharedPreferences _prefs;
  int _count = 0;
  int _target = 0;
  int _today = 0;
  String _day = '';

  int get count => _count;
  int get target => _target;

  /// Kun almashgan bo'lsa — 0.
  int get today => _day == _dayKey(AppClock.now()) ? _today : 0;
  bool get reachedTarget => _target > 0 && _count >= _target;

  static String _dayKey(DateTime d) => '${d.year}-${d.month}-${d.day}';

  Future<void> increment() async {
    // Hammasi await'dan OLDIN hisoblanadi: ketma-ket tez bosishlarda
    // kun kaliti yozilishini kutib, bugungi son nolga tushib qolmasin.
    _count++;
    _today = today + 1;
    _day = _dayKey(AppClock.now());
    notifyListeners();
    await Future.wait([
      _prefs.setInt(_kCount, _count),
      _prefs.setInt(_kToday, _today),
      _prefs.setString(_kDay, _day),
    ]);
  }

  Future<void> reset() async {
    _count = 0;
    notifyListeners();
    await _prefs.setInt(_kCount, 0);
  }

  /// [reset] ni bekor qiladi. Orada sanalganlar ham saqlanib qoladi.
  Future<void> restore(int previous) async {
    _count += previous;
    notifyListeners();
    await _prefs.setInt(_kCount, _count);
  }

  Future<void> setTarget(int value) async {
    _target = value.clamp(0, maxTarget);
    notifyListeners();
    await _prefs.setInt(_kTarget, _target);
  }
}
