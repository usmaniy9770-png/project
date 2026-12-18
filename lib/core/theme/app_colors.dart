import 'package:material_ui/material_ui.dart';

/// HIDAYAT ranglari. Manba: design/tokens/design-tokens.json (Variant A).
///
/// Kontrast nisbatlari (oq fonda) hisoblab tekshirilgan. Izohlardagi
/// ogohlantirishlarga amal qiling: ba'zi ranglar faqat katta matn uchun.
abstract final class AppColors {
  // Primary — Islamic Green
  static const primary50 = Color(0xFFE8F5EF);
  static const primary100 = Color(0xFFC7E8D9);
  static const primary200 = Color(0xFF9BD6BE);
  static const primary400 = Color(0xFF3FB88B);

  /// 4.32:1 — FAQAT katta matn (18pt+) yoki UI elementi uchun.
  static const primary500 = Color(0xFF148A66);
  static const primary600 = Color(0xFF12765A);

  /// Asosiy rang. Oq matn bilan 6.49:1 (AA).
  static const primary700 = Color(0xFF0F6B4F);

  /// Oq fonda 8.80:1 (AAA).
  static const primary800 = Color(0xFF0B5540);
  static const primary900 = Color(0xFF073B2D);

  // Gold — urg'u, maydonning ~10% idan oshmasin
  static const gold500 = Color(0xFFC9A227);

  /// 3.58:1 — faqat katta matn.
  static const gold600 = Color(0xFFA8820F);

  /// 5.06:1 (AA).
  static const gold700 = Color(0xFF8A6A12);
  static const goldLight = Color(0xFFE3B94A);

  /// Oltin ingichka chiziq (ramka, ajratuvchi) — dekorativ.
  static const goldHairline = Color(0x59C9A227);
  static const goldDeep = Color(0xFF8A6A12);

  /// Oltin/yashil ustidagi matn.
  static const onGold = Color(0xFF1B1405);

  // Ink
  /// 17.85:1 (AAA).
  static const ink900 = Color(0xFF0E1A14);
  static const ink700 = Color(0xFF2C3B33);

  /// 5.64:1 (AA).
  static const ink500 = Color(0xFF5B6B62);

  /// 3.58:1 — faqat katta matn.
  static const ink400 = Color(0xFF7C8B82);

  // Chegaralar
  /// Funksional chegara (input). 4.23:1 — WCAG SC 1.4.11.
  static const borderFunctional = Color(0xFF6E7F76);

  /// Dekorativ ajratuvchi. Ma'lumot tashimaydi.
  static const borderDecorative = Color(0xFFD8E6DD);

  // Yuzalar
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFEFF6F1);
  static const surfaceSunken = Color(0xFFE3EDE7);

  // Semantik
  static const success = Color(0xFF0F7A4F);
  static const warning = Color(0xFF8A5A00);
  static const error = Color(0xFFA01B14);

  // Qur'on o'qish yuzalari
  static const readingSepiaBg = Color(0xFFF6F1E4);
  static const readingSepiaInk = Color(0xFF10211A);
  static const readingSepiaGold = Color(0xFF7A5E10);

  /// Yashil gradient (app bar, hero karta).
  /// Hero karta: 140° zumrad gradient (design prototype `.hero`).
  static const heroGradient = LinearGradient(
    begin: Alignment(-0.6, -1),
    end: Alignment(0.6, 1),
    colors: [primary700, primary800, primary900],
    stops: [0, 0.6, 1],
  );

  static const primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary700, primary800],
  );

  /// Qur'on "tungi" o'qish rejimi.
  static const readingNightBg = Color(0xFF0B1511);
  static const readingNightInk = Color(0xFFE9E2CF);
}
