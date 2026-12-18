import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/app_prefs.dart';
import '../../core/theme/app_colors.dart';

/// Qur'on o'qish yuzasi (design/02, 1.7). Har bir juftlik AAA kontrastda.
enum ReadingSurface {
  white(
    label: 'Oq',
    bg: AppColors.surface,
    ink: AppColors.ink900,
    muted: AppColors.ink500,
    gold: AppColors.gold700,
    line: AppColors.gold500,
    hairline: AppColors.borderDecorative,
    tint: AppColors.primary50,
    accent: AppColors.primary700,
  ),
  sepia(
    label: 'Sepia',
    bg: AppColors.readingSepiaBg,
    ink: AppColors.readingSepiaInk,
    muted: Color(0xFF5F573F),
    gold: AppColors.readingSepiaGold,
    line: Color(0xFFB08A2E),
    hairline: Color(0x40B08A2E),
    tint: Color(0xFFEFE6CB),
    accent: AppColors.primary800,
  ),
  night(
    label: 'Tungi',
    bg: AppColors.readingNightBg,
    ink: AppColors.readingNightInk,
    muted: Color(0xFFA3AD9F),
    gold: AppColors.goldLight,
    line: Color(0xFFB8933A),
    hairline: Color(0xFF243830),
    tint: Color(0xFF18271F),
    accent: AppColors.primary200,
  );

  const ReadingSurface({
    required this.label,
    required this.bg,
    required this.ink,
    required this.muted,
    required this.gold,
    required this.line,
    required this.hairline,
    required this.tint,
    required this.accent,
  });

  final String label;
  final Color bg;
  final Color ink;

  /// Ikkilamchi matn va ikonkalar (>= 4.5:1).
  final Color muted;

  /// Matn uchun oltin (>= 4.5:1).
  final Color gold;

  /// Faqat bezak chiziqlari uchun.
  final Color line;
  final Color hairline;

  /// Belgilangan oyat foni.
  final Color tint;
  final Color accent;

  /// Holat paneli belgilari fonga mos: ochiq fonda qora, tungida oq.
  SystemUiOverlayStyle get overlay =>
      (this == night ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(
            statusBarColor: const Color(0x00000000),
            systemNavigationBarColor: bg,
            systemNavigationBarIconBrightness: this == night
                ? Brightness.light
                : Brightness.dark,
          );
}

/// O'qish sozlamalari (design/06, 6-bo'lim). Qurilmada saqlanadi.
class ReaderSettings extends ChangeNotifier {
  ReaderSettings._();
  static final ReaderSettings instance = ReaderSettings._();

  static const sizes = [26.0, 30.0, 34.0, 40.0];

  static const _kFont = 'quran.fontSize';
  static const _kSurface = 'quran.surface';
  static const _kMushaf = 'quran.mushaf';
  static const _kHarakat = 'quran.harakat';
  static const _kAwake = 'quran.keepAwake';
  static const _kTranslit = 'quran.translit';

  double? _fontSize;
  ReadingSurface _surface = ReadingSurface.sepia;
  bool _mushaf = false;
  bool _harakat = true;
  bool _keepAwake = false;
  bool _translit = true;
  bool _loaded = false;
  Future<void>? _loading;

  bool get loaded => _loaded;
  ReadingSurface get surface => _surface;
  bool get mushaf => _mushaf;
  bool get harakat => _harakat;
  bool get keepAwake => _keepAwake;
  bool get translit => _translit;

  /// Tanlanmagan bo'lsa: kichik ekranda 26, qolganida 30 (design/08).
  double fontSizeFor(double screenWidth) =>
      _fontSize ?? (screenWidth < 360 ? 26 : 30);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    await (_loading ??= _load());
    _loaded = true;
  }

  Future<void> _load() async {
    try {
      final p = await AppPrefs.instance;
      final f = p.getDouble(_kFont);
      // Eski versiya 20..44 oralig'ida saqlagan: eng yaqin o'lchamga.
      _fontSize = f == null
          ? null
          : sizes.reduce((a, b) => (a - f).abs() <= (b - f).abs() ? a : b);
      _surface =
          ReadingSurface.values.asNameMap()[p.getString(_kSurface)] ??
          ReadingSurface.sepia;
      _mushaf = p.getBool(_kMushaf) ?? false;
      _harakat = p.getBool(_kHarakat) ?? true;
      _keepAwake = p.getBool(_kAwake) ?? false;
      _translit = p.getBool(_kTranslit) ?? true;
    } catch (_) {
      // Sozlama o'qilmasa ham Qur'on o'qilishi kerak: standart qiymatlar.
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setFontSize(double v) async {
    _fontSize = v;
    notifyListeners();
    await (await AppPrefs.instance).setDouble(_kFont, v);
  }

  Future<void> setSurface(ReadingSurface v) async {
    _surface = v;
    notifyListeners();
    await (await AppPrefs.instance).setString(_kSurface, v.name);
  }

  Future<void> setMushaf(bool v) async {
    _mushaf = v;
    notifyListeners();
    await (await AppPrefs.instance).setBool(_kMushaf, v);
  }

  Future<void> setHarakat(bool v) async {
    _harakat = v;
    notifyListeners();
    await (await AppPrefs.instance).setBool(_kHarakat, v);
  }

  Future<void> setTranslit(bool v) async {
    _translit = v;
    notifyListeners();
    await (await AppPrefs.instance).setBool(_kTranslit, v);
  }

  Future<void> setKeepAwake(bool v) async {
    _keepAwake = v;
    notifyListeners();
    await (await AppPrefs.instance).setBool(_kAwake, v);
  }

  @visibleForTesting
  void reset() {
    _loading = null;
    _loaded = false;
    _fontSize = null;
    _mushaf = false;
    _harakat = true;
    _keepAwake = false;
  }
}
