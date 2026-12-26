/// 8pt ritm, 4pt yarim qadam bilan. Manba: design-tokens.json.
abstract final class AppSpacing {
  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;
  static const double s10 = 40;
  static const double s12 = 48;
}

abstract final class AppRadius {
  static const double xs = 6;
  static const double sm = 10;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
}

abstract final class AppLayout {
  /// Flutter tavsiyasi: barcha bosiladigan elementlar kamida 48x48.
  static const double touchTargetMin = 48;
  static const double buttonHeight = 52;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 64;

  /// O'qish matnining maksimal kengligi (planshet/landshaftda).
  static const double readingMaxWidth = 680;
  static const double contentMaxWidth = 840;
}

/// Harakat davomiyligi va egri chizig'i (design/02, 8-bo'lim).
abstract final class AppMotion {
  static const instant = Duration(milliseconds: 100);
  static const fast = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 320);
}
