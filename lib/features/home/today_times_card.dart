import 'package:material_ui/material_ui.dart';

import '../../core/services/prayer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../prayer_times/prayer_snapshot.dart';

/// Bugungi 6 vaqt. Ustunlar soni (6, 3, 2 yoki 1) yozuv haqiqatda sig'ishiga
/// qarab tanlanadi: matn kichraytirilmaydi va kesilmaydi.
class TodayTimesCard extends StatelessWidget {
  const TodayTimesCard({
    super.key,
    required this.snapshot,
    required this.width,
    this.titled = false,
    this.onTap,
  });

  /// `null` — yuklanmoqda.
  final PrayerSnapshot? snapshot;

  /// Kartaning kengligi. LayoutBuilder o'rniga beriladi: karta IntrinsicHeight
  /// ichida ham turadi, u esa LayoutBuilder bilan ishlamaydi.
  final double width;
  final bool titled;
  final VoidCallback? onTap;

  static const _pad = AppSpacing.s1;

  static final _label = AppTypography.overline.copyWith(
    letterSpacing: 0,
    height: 1.4,
    color: AppColors.ink500,
  );
  static final _time = AppTypography.body.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation('wght', 600)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  int _columns(TextScaler scaler) {
    var widest = 0.0;
    void measure(String text, TextStyle style) {
      final p = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: TextDirection.ltr,
        textScaler: scaler,
      )..layout();
      if (p.width > widest) widest = p.width;
      p.dispose();
    }

    for (final k in PrayerKind.values) {
      measure(k.shortLabel, _label);
    }
    measure('00:00', _time);
    final avail = width - _pad * 2;
    for (final n in titled ? const [3, 2] : const [6, 3, 2]) {
      if (widest + 2 <= avail / n) return n;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final s = snapshot;
    final columns = _columns(MediaQuery.textScalerOf(context));
    final cells = [
      for (var i = 0; i < PrayerKind.values.length; i++)
        _Cell(
          kind: PrayerKind.values[i],
          clock: s?.entries[i].clock ?? '\u2013',
          next: s != null && s.isNext(s.entries[i]),
          past: s != null && s.isPast(s.entries[i]),
        ),
    ];
    return AppCard(
      padding: const EdgeInsets.all(_pad),
      onTap: onTap,
      semanticLabel: s == null
          ? 'Yuklanmoqda'
          : 'Bugungi vaqtlar: ${[for (final e in s.entries) '${e.kind.label} ${e.clock}${s.isNext(e) ? ', keyingisi' : ''}'].join('; ')}',
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (titled)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.s2,
              ),
              child: Text(
                'Bugungi vaqtlar',
                style: AppTypography.h3.copyWith(fontSize: 16),
              ),
            ),
          for (var r = 0; r < cells.length; r += columns)
            Row(
              children: [
                for (var i = r; i < r + columns; i++) Expanded(child: cells[i]),
              ],
            ),
        ],
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.kind,
    required this.clock,
    required this.next,
    required this.past,
  });
  final PrayerKind kind;
  final String clock;
  final bool next;
  final bool past;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.topCenter,
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        decoration: BoxDecoration(
          color: next ? AppColors.primary50 : null,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          children: [
            Text(
              kind.shortLabel,
              textAlign: TextAlign.center,
              style: next
                  ? TodayTimesCard._label.copyWith(color: AppColors.primary800)
                  : TodayTimesCard._label,
            ),
            const SizedBox(height: 2),
            Text(
              clock,
              textAlign: TextAlign.center,
              style: next
                  ? TodayTimesCard._time.copyWith(
                      color: AppColors.primary800,
                      fontWeight: FontWeight.w700,
                      fontVariations: const [FontVariation('wght', 700)],
                    )
                  : past
                  ? TodayTimesCard._time.copyWith(color: AppColors.ink500)
                  : TodayTimesCard._time,
            ),
          ],
        ),
      ),
      if (next)
        Container(
          width: 20,
          height: 3,
          decoration: const BoxDecoration(
            color: AppColors.primary700,
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(3)),
          ),
        ),
    ],
  );
}
