import 'package:flutter/widgets.dart';

enum ShellTab { home, prayer, quran, duas, more }

/// Pastki navigatsiya tablarini ichki ekranlardan almashtirish:
/// `ShellScope.maybeOf(context)?.select(ShellTab.prayer)`.
/// Qobiqdan tashqarida ochilgan (push qilingan) ekranlarda `null`.
class ShellScope extends InheritedWidget {
  const ShellScope({super.key, required this.select, required super.child});

  /// [qibla] — "Namoz" tabidagi Vaqtlar (false) yoki Qibla (true) sahifasi.
  /// Berilmasa, oxirgi ochiq sahifa qoladi.
  final void Function(ShellTab tab, {bool? qibla}) select;

  static ShellScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ShellScope>();

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}
