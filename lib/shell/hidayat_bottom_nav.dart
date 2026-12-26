import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/app_ui.dart';
import '../core/widgets/hidayat_icon.dart';

class NavItemData {
  const NavItemData(this.label, this.icon);
  final String label;
  final HidayatIconId icon;
}

/// 5 tabli pastki navigatsiya. Faol: rangli ikonka + yuqori chiziq + qalin
/// yorliq; nofaol: rangsiz ikonka.
///
/// Yorliq hech qachon qisqartirilmaydi: avval teng ustunlar, sig'masa — yorliq
/// uzunligiga mos ustunlar, u ham sig'masa (katta shrift) yorliqlar ko'rinmaydi,
/// lekin ekran o'qigich uchun qoladi (design/08, 3-bo'lim).
class HidayatBottomNav extends StatelessWidget {
  const HidayatBottomNav({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<NavItemData> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  static final _active = AppTypography.overline.copyWith(
    letterSpacing: 0,
    color: AppColors.primary800,
  );
  static final _inactive = _active.copyWith(
    color: AppColors.ink500,
    fontWeight: FontWeight.w400,
    fontVariations: const [FontVariation('wght', 400)],
  );

  static const _gap = 6.0;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    // Past ekranda (landshaft) ikonka va yorliq yonma-yon turadi.
    final low = MediaQuery.sizeOf(context).height < 480;
    final extra = low ? 24 + AppSpacing.s2 : 0.0;
    final widths = [
      for (final i in items) _width(i.label, scaler) + extra + _gap,
    ];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: AppColors.surface,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.borderDecorative)),
          boxShadow: [
            BoxShadow(
              color: Color(0x0D0B2E22),
              blurRadius: 12,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, c) {
                final n = items.length;
                final total = widths.fold(0.0, (a, b) => a + b);
                final widest = widths.reduce((a, b) => a > b ? a : b);
                final showLabels = total <= c.maxWidth;
                final equal = !showLabels || widest <= c.maxWidth / n;
                final slack = (c.maxWidth - total) / n;
                return Row(
                  children: [
                    for (var i = 0; i < n; i++)
                      SizedBox(
                        width: equal ? c.maxWidth / n : widths[i] + slack,
                        child: _NavButton(
                          data: items[i],
                          selected: i == currentIndex,
                          showLabel: showLabels,
                          low: low,
                          onTap: () => onSelected(i),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  static double _width(String label, TextScaler scaler) {
    final p = TextPainter(
      text: TextSpan(text: label, style: _active),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout();
    final w = p.width.ceilToDouble();
    p.dispose();
    return w;
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.data,
    required this.selected,
    required this.showLabel,
    required this.low,
    required this.onTap,
  });

  final NavItemData data;
  final bool selected;
  final bool showLabel;
  final bool low;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final icon = HidayatIcon(
      data.icon,
      size: low ? 24 : 28,
      grayscale: !selected,
    );
    final label = Text(
      data.label,
      maxLines: 1,
      softWrap: false,
      style: selected ? HidayatBottomNav._active : HidayatBottomNav._inactive,
    );
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: data.label,
      onTap: onTap,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: low
                  ? AppLayout.touchTargetMin
                  : AppLayout.bottomNavHeight,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned(
                  top: 0,
                  child: AnimatedOpacity(
                    duration: motion(context, AppMotion.fast),
                    opacity: selected ? 1 : 0,
                    child: Container(
                      height: 3,
                      width: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.primary700,
                        borderRadius: BorderRadius.vertical(
                          bottom: Radius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: low ? 6 : 8),
                  child: Flex(
                    direction: low ? Axis.horizontal : Axis.vertical,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      icon,
                      if (showLabel) ...[
                        SizedBox(width: low ? AppSpacing.s2 : 0, height: 2),
                        label,
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
