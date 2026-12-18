import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tipografik shkala. Manba: design/02-design-system.md, 2-bo'lim.
///
/// Inter — o'zgaruvchan (variable) shrift, vazn `fontVariations` orqali beriladi.
/// Arabcha matnda `letterSpacing` HAR DOIM 0 (harflar bog'lanishi buzilmasligi uchun).
abstract final class AppTypography {
  static const _latin = 'Inter';
  static const _arabic = 'Amiri';

  static TextStyle _latinStyle({
    required double size,
    required double height,
    required double weight,
    double letterSpacingEm = 0,
    Color color = AppColors.ink900,
  }) {
    return TextStyle(
      fontFamily: _latin,
      fontSize: size,
      height: height / size,
      fontWeight: FontWeight.values[(weight ~/ 100) - 1],
      fontVariations: [FontVariation('wght', weight)],
      letterSpacing: size * letterSpacingEm,
      color: color,
    );
  }

  static final display = _latinStyle(
    size: 40,
    height: 46,
    weight: 700,
    letterSpacingEm: -0.02,
  );
  static final h1 = _latinStyle(
    size: 28,
    height: 35,
    weight: 700,
    letterSpacingEm: -0.01,
  );
  static final h2 = _latinStyle(
    size: 22,
    height: 29,
    weight: 600,
    letterSpacingEm: -0.01,
  );
  static final h3 = _latinStyle(size: 18, height: 24, weight: 600);

  /// Karta/ro'yxat sarlavhasi (h3 bilan bir xil, nomi ekranlar uchun).
  static final title = _latinStyle(size: 18, height: 24, weight: 600);

  /// Arabcha sarlavha (sura nomi va h.k.) — Amiri.
  static TextStyle kufi(double size, {Color color = AppColors.ink900}) =>
      TextStyle(
        fontFamily: _arabic,
        fontSize: size,
        height: 1.8,
        letterSpacing: 0,
        color: color,
      );

  /// Uzun o'qish matni (duolar, ta'lim modullari).
  static final bodyLg = _latinStyle(size: 17, height: 27, weight: 400);
  static final body = _latinStyle(size: 16, height: 24, weight: 400);
  static final bodySm = _latinStyle(
    size: 14,
    height: 21,
    weight: 400,
    color: AppColors.ink500,
  );
  static final caption = _latinStyle(
    size: 13,
    height: 18,
    weight: 500,
    letterSpacingEm: 0.01,
    color: AppColors.ink500,
  );
  static final overline = _latinStyle(
    size: 12,
    height: 16,
    weight: 600,
    letterSpacingEm: 0.08,
    color: AppColors.ink500,
  );

  // --- Arabcha ---------------------------------------------------------
  // Qoida: line-height hech qachon 1.8 dan past emas (harakat belgilari
  // kesilmasligi uchun). letterSpacing doim 0.

  static TextStyle _arabicStyle(double size, double lineHeightRatio) =>
      TextStyle(
        fontFamily: _arabic,
        fontSize: size,
        height: lineHeightRatio,
        letterSpacing: 0,
        wordSpacing: 0,
        color: AppColors.ink900,
      );

  static final arName = _arabicStyle(38, 1.8);
  static final arDua = _arabicStyle(26, 2.0);
  static final arInline = _arabicStyle(22, 1.9);
  static final arLabel = _arabicStyle(18, 1.8);
}
