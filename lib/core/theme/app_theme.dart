import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Yorug' (light) mavzu.
///
/// Dark mavzu hali qurilmadi: uning kerak-kerakmasligi tasdiqlanmagan
/// (design/11-ochiq-savollar.md, D4). Tokenlar design-tokens.json da tayyor.
abstract final class AppTheme {
  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.primary700,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary700,
      onPrimary: Colors.white,
      secondary: AppColors.gold700,
      surface: AppColors.surface,
      onSurface: AppColors.ink900,
      error: AppColors.error,
      outline: AppColors.borderFunctional,
      outlineVariant: AppColors.borderDecorative,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: AppColors.surfaceAlt,
      textTheme: TextTheme(
        displayLarge: AppTypography.display,
        headlineMedium: AppTypography.h1,
        titleLarge: AppTypography.h2,
        titleMedium: AppTypography.h3,
        bodyLarge: AppTypography.bodyLg,
        bodyMedium: AppTypography.body,
        bodySmall: AppTypography.bodySm,
        labelMedium: AppTypography.caption,
        labelSmall: AppTypography.overline,
      ),
      appBarTheme: AppBarTheme(
        toolbarHeight: AppLayout.appBarHeight,
        backgroundColor: AppColors.primary700,
        foregroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: AppTypography.h2.copyWith(color: Colors.white),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppLayout.buttonHeight),
          backgroundColor: AppColors.primary700,
          foregroundColor: Colors.white,
          textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(AppLayout.buttonHeight),
          foregroundColor: AppColors.primary800,
          side: const BorderSide(
              color: AppColors.borderFunctional, width: 1.5),
          textStyle: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderDecorative,
        thickness: 1,
        space: 1,
      ),
      focusColor: AppColors.primary800,
    );
  }
}
