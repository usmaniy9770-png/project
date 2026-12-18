import 'package:flutter/foundation.dart';

import 'app_prefs.dart';

/// Bitta qo'llanma (namoz, tahorat) bo'yicha o'rganish holati. Har o'zgarishda
/// darhol saqlanadi (design/03: "Ta'lim progressi — qadam tugaganda").
class GuideProgress extends ChangeNotifier {
  GuideProgress._(this.guideId, this.total);

  /// Har qo'llanmaga bitta holat: ekran yopilib qayta ochilsa ham "Bekor
  /// qilish" aynan ko'rinib turgan holatni tiklaydi.
  factory GuideProgress.of(String guideId, int total) =>
      _shared[guideId] ??= GuideProgress._(guideId, total);
  static final _shared = <String, GuideProgress>{};

  final String guideId;
  final int total;

  String get _kDone => 'guide.$guideId.done';
  String get _kLast => 'guide.$guideId.last';

  final Set<int> _done = {};
  int _last = 0;
  bool _loaded = false;

  bool get loaded => _loaded;
  int get doneCount => _done.length;
  bool get complete => doneCount == total;
  bool get started => _done.isNotEmpty || _last > 0;
  bool isDone(int i) => _done.contains(i);

  /// Davom ettiriladigan bo'lim; hammasi tugagan bo'lsa — `null`.
  /// Avval oxirgi ochilgan joydan boshlab, bo'lmasa — boshidan birinchi
  /// tugallanmagani.
  int? get current {
    for (var k = 0; k < total; k++) {
      final i = (_last + k) % total;
      if (!isDone(i)) return i;
    }
    return null;
  }

  /// Saqlangan holat o'qilmasa ham qo'llanma ochilaveradi (0 dan boshlab).
  Future<void> load() async {
    try {
      final p = await AppPrefs.instance;
      _done
        ..clear()
        ..addAll(
          (p.getStringList(_kDone) ?? const [])
              .map(int.tryParse)
              .whereType<int>()
              .where((i) => i >= 0 && i < total),
        );
      _last = (p.getInt(_kLast) ?? 0).clamp(0, total - 1);
    } catch (e) {
      debugPrint('GuideProgress: $e');
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> markDone(int i) {
    _done.add(i);
    notifyListeners();
    return _save();
  }

  Future<void> visit(int i) {
    _last = i;
    notifyListeners();
    return _save();
  }

  /// Tozalaydi va avvalgi holatni qaytaruvchi amalni beradi ("Bekor qilish").
  VoidCallback reset() {
    final done = {..._done};
    final last = _last;
    void set(Set<int> d, int l) {
      _done
        ..clear()
        ..addAll(d);
      _last = l;
      notifyListeners();
      _save();
    }

    set(const {}, 0);
    return () => set(done, last);
  }

  Future<void> _save() async {
    final done = [for (final i in _done.toList()..sort()) '$i'];
    final last = _last;
    final p = await AppPrefs.instance;
    await Future.wait([p.setStringList(_kDone, done), p.setInt(_kLast, last)]);
  }
}
