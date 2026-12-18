import 'package:flutter/foundation.dart';

import '../../core/data/app_prefs.dart';
import '../../core/data/quran_repository.dart';
import '../../core/util/app_clock.dart';

/// Xatcho'p: oyat va saqlangan vaqti. Eski yozuvlarda vaqt yo'q (`null`).
@immutable
class QuranBookmark {
  const QuranBookmark(this.ref, {this.savedAt});

  final VerseRef ref;
  final DateTime? savedAt;

  /// "2:255" (eski ko'rinish) yoki "2:255@1765688640000". Buzuq yozuv — `null`:
  /// bitta xato satr qolgan xatcho'plarni yo'qotib yubormasligi kerak.
  static QuranBookmark? tryParse(String raw) {
    final parts = raw.split('@');
    final nums = parts[0].split(':').map(int.tryParse).toList();
    if (nums.length != 2) return null;
    final s = nums[0], v = nums[1];
    if (s == null || v == null || s < 1 || s > 114 || v < 1) return null;
    final ms = parts.length > 1 ? int.tryParse(parts[1]) : null;
    return QuranBookmark(
      VerseRef(s, v),
      savedAt: ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms),
    );
  }

  String encode() => savedAt == null
      ? ref.key
      : '${ref.key}@${savedAt!.millisecondsSinceEpoch}';
}

/// Oxirgi o'qilgan joy va xatcho'plar (qurilmada saqlanadi).
class QuranStore extends ChangeNotifier {
  QuranStore._();
  static final QuranStore instance = QuranStore._();

  static const _kLast = 'quran.last';
  static const _kMarks = 'quran.bookmarks';

  VerseRef? _last;
  final List<QuranBookmark> _marks = [];
  Future<void>? _loading;

  VerseRef? get last => _last;

  /// Yangisi birinchi.
  List<QuranBookmark> get marks => List.unmodifiable(_marks);
  List<VerseRef> get bookmarks => List.unmodifiable(_marks.map((m) => m.ref));

  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await (_loading ??= _load());
    _loaded = true;
  }

  Future<void> _load() async {
    try {
      final p = await AppPrefs.instance;
      final l = p.getString(_kLast);
      _last = l == null ? null : QuranBookmark.tryParse(l)?.ref;
      _marks
        ..clear()
        ..addAll(
          (p.getStringList(_kMarks) ?? const [])
              .map(QuranBookmark.tryParse)
              .nonNulls,
        );
    } catch (_) {
      _loading = null; // keyingi urinish qayta o'qiydi
      rethrow;
    }
    notifyListeners();
  }

  bool isBookmarked(VerseRef r) => _marks.any((m) => m.ref == r);

  Future<void> setLast(VerseRef r) async {
    await ensureLoaded();
    if (_last == r) return;
    _last = r;
    notifyListeners();
    await (await AppPrefs.instance).setString(_kLast, r.key);
  }

  Future<void> addBookmark(VerseRef r) =>
      restoreBookmark(QuranBookmark(r, savedAt: AppClock.now()), 0);

  /// Olib tashlangan xatcho'pni o'z joyiga (sanasi bilan) qaytaradi.
  Future<void> restoreBookmark(QuranBookmark m, int index) async {
    await ensureLoaded();
    if (isBookmarked(m.ref)) return;
    _marks.insert(index.clamp(0, _marks.length), m);
    notifyListeners();
    await _saveMarks();
  }

  /// Olib tashlaydi; qaytarish uchun kerakli ma'lumotni beradi.
  (QuranBookmark, int)? removeBookmark(VerseRef r) {
    final i = _marks.indexWhere((m) => m.ref == r);
    if (i < 0) return null;
    final m = _marks.removeAt(i);
    notifyListeners();
    _saveMarks();
    return (m, i);
  }

  Future<void> toggleBookmark(VerseRef r) async {
    await ensureLoaded();
    if (removeBookmark(r) == null) await addBookmark(r);
  }

  Future<void> _saveMarks() async => (await AppPrefs.instance).setStringList(
    _kMarks,
    _marks.map((e) => e.encode()).toList(),
  );

  /// Yagona nusxa testlar orasida holatni olib o'tmasligi uchun.
  @visibleForTesting
  void reset() {
    _loading = null;
    _loaded = false;
    _last = null;
    _marks.clear();
  }
}
