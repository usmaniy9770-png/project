import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/ornaments.dart';
import 'reader_settings.dart';

/// "Baqara, 255-oyat"
String verseTitle(QuranRepository repo, VerseRef r) =>
    '${repo.surah(r.surah).name}, ${r.verse}-oyat';

TextStyle semi(TextStyle s, [Color? color]) => s.copyWith(
  color: color,
  fontWeight: FontWeight.w600,
  fontVariations: const [FontVariation('wght', 600)],
);

/// Xatam: ikki kvadratdan hosil bo'lgan 8 uchli yulduz.
Path khatamPath(Offset c, double r) {
  final inner = r * 0.7654; // {8/2} yulduzning aniq ichki radiusi
  final p = Path();
  for (var i = 0; i < 16; i++) {
    final rad = i.isEven ? r : inner;
    final a = -math.pi / 2 + i * math.pi / 8;
    final o = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
    i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
  }
  return p..close();
}

/// Sura, juz yoki oyat raqami. Yozuv kattalashganda yulduz ham kattalashadi.
class NumberMedallion extends StatelessWidget {
  const NumberMedallion(
    this.number, {
    super.key,
    this.size = 44,
    this.fill = AppColors.primary700,
    this.line = AppColors.goldLight,
    this.ink = Colors.white,
    this.semanticLabel,
  });

  final int number;
  final double size;
  final Color fill;
  final Color line;
  final Color ink;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final k = (MediaQuery.textScalerOf(context).scale(13) / 13).clamp(1.0, 1.5);
    return Semantics(
      label: semanticLabel ?? '$number',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size.square(size * k),
          painter: _MedallionPainter(fill, line),
          child: SizedBox.square(
            dimension: size * k,
            child: Center(
              child: Text(
                '$number',
                textScaler: TextScaler.linear(k),
                style: semi(AppTypography.caption, ink).copyWith(
                  height: 1,
                  letterSpacing: 0,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MedallionPainter extends CustomPainter {
  const _MedallionPainter(this.fill, this.line);
  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    canvas.drawPath(khatamPath(c, r), Paint()..color = fill);
    canvas.drawPath(
      khatamPath(c, r - 2.6),
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.miter
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_MedallionPainter old) =>
      old.fill != fill || old.line != line;
}

/// Ro'yxat qatori: medalyon, nom, izoh, o'ngda arabcha nom.
/// Sura, juz va "Sura tanlash" ro'yxatlari uchun bitta ko'rinish.
class QuranListRow extends StatelessWidget {
  const QuranListRow({
    super.key,
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.arabic,
    this.selected = false,
    this.padding = AppSpacing.s4,
  });

  QuranListRow.surah(
    Surah s, {
    Key? key,
    required VoidCallback onTap,
    bool selected = false,
    double padding = AppSpacing.s4,
  }) : this(
         key: key,
         number: s.number,
         title: s.name,
         subtitle: '${s.origin} \u00B7 ${s.verseCount} oyat',
         arabic: s.arabicName,
         onTap: onTap,
         selected: selected,
         padding: padding,
       );

  final int number;
  final String title;
  final String subtitle;
  final String? arabic;
  final bool selected;
  final double padding;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Katta yozuvda arabcha nom o'zbekcha nomni siqmasligi uchun pastga tushadi.
    final stacked = MediaQuery.textScalerOf(context).scale(16) > 22;
    final ar = arabic == null
        ? null
        : Text(
            arabic!,
            locale: const Locale('ar'),
            textDirection: TextDirection.rtl,
            style: AppTypography.arLabel.copyWith(
              fontSize: 20,
              color: selected ? AppColors.primary800 : AppColors.ink700,
            ),
          );
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary50 : AppColors.surface,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: padding,
                vertical: AppSpacing.s2,
              ),
              child: Row(
                children: [
                  NumberMedallion(number),
                  const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: semi(AppTypography.body)),
                        Text(subtitle, style: AppTypography.bodySm),
                        if (stacked) ?ar,
                      ],
                    ),
                  ),
                  if (!stacked && ar != null) ...[
                    const SizedBox(width: AppSpacing.s3),
                    ar,
                  ],
                  if (selected) ...[
                    const SizedBox(width: AppSpacing.s2),
                    const Icon(
                      Icons.check_rounded,
                      size: 20,
                      color: AppColors.primary700,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ro'yxat ajratuvchisi: matn boshlanadigan joydan.
class RowDivider extends StatelessWidget {
  const RowDivider({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(
    color: AppColors.surface,
    child: Divider(height: 1, indent: 76),
  );
}

/// Sura sarlavhasi (unvon): ikki yonida girih panelli oltin ramka. Naqsh faqat
/// yon panellarda — matn ostida hech narsa yo'q.
class SurahHeading extends StatelessWidget {
  const SurahHeading({super.key, required this.surah, required this.surface});
  final Surah surah;
  final ReadingSurface surface;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final panel = c.maxWidth < 340 ? 28.0 : 40.0;
      return CustomPaint(
        painter: _HeadingPainter(
          line: surface.line,
          bg: surface.bg,
          panel: panel,
        ),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: panel + AppSpacing.s3,
            vertical: AppSpacing.s5,
          ),
          child: MergeSemantics(
            child: Semantics(
              header: true,
              child: Column(
                children: [
                  Text(
                    '${surah.number}-sura \u00B7 ${surah.origin} \u00B7 '
                    '${surah.verseCount} oyat',
                    textAlign: TextAlign.center,
                    style: AppTypography.caption.copyWith(color: surface.gold),
                  ),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    surah.arabicName,
                    locale: const Locale('ar'),
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: AppTypography.arName.copyWith(
                      fontSize: 34,
                      color: surface.ink,
                    ),
                  ),
                  Text(
                    surah.name,
                    textAlign: TextAlign.center,
                    style: AppTypography.h3.copyWith(color: surface.ink),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _HeadingPainter extends CustomPainter {
  const _HeadingPainter({
    required this.line,
    required this.bg,
    required this.panel,
  });
  final Color line;
  final Color bg;
  final double panel;

  @override
  void paint(Canvas canvas, Size size) {
    final thick = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final thin = Paint()
      ..color = line.withValues(alpha: 0.7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final outer = (Offset.zero & size).deflate(0.75);
    final inner = outer.deflate(4);
    canvas
      ..drawRect(outer, thick)
      ..drawRect(inner, thin);

    for (final left in [true, false]) {
      final x = left ? inner.left : inner.right - panel;
      final r = Rect.fromLTWH(x, inner.top, panel, inner.height);
      canvas
        ..save()
        ..clipRect(r);
      // Yulduzlar paneldan chetga teng kesilishi uchun butun songa moslanadi.
      final rows = math.max(1, (r.height / panel).round());
      final cell = r.height / rows;
      for (var i = 0; i < rows; i++) {
        final c = Offset(r.center.dx, r.top + cell * (i + 0.5));
        final rad = math.min(cell, panel) / 2;
        canvas
          ..drawPath(khatamPath(c, rad), thin)
          ..drawPath(khatamPath(c, rad * 0.42), Paint()..color = line);
        for (final dy in [-cell / 2, cell / 2]) {
          for (final dx in [-panel / 2, panel / 2]) {
            canvas.drawPath(khatamPath(c + Offset(dx, dy), rad * 0.5), thin);
          }
        }
      }
      canvas.restore();
      final edge = left ? r.right : r.left;
      canvas.drawLine(
        Offset(edge, inner.top),
        Offset(edge, inner.bottom),
        thin,
      );
    }

    // Yuqori va pastki o'rtadagi yulduz ramka chizig'ini uzadi.
    for (final y in [outer.top + 2, outer.bottom - 2]) {
      final c = Offset(size.width / 2, y);
      canvas
        ..drawRect(
          Rect.fromCenter(center: c, width: 30, height: 12),
          Paint()..color = bg,
        )
        ..drawPath(khatamPath(c, 9), thick)
        ..drawPath(khatamPath(c, 4), Paint()..color = line);
    }
  }

  @override
  bool shouldRepaint(_HeadingPainter old) =>
      old.line != line || old.bg != bg || old.panel != panel;
}

/// Sura oxiri belgisi.
class SurahEnd extends StatelessWidget {
  const SurahEnd({
    super.key,
    required this.surface,
    required this.label,
    required this.onTap,
  });
  final ReadingSurface surface;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
    child: Column(
      children: [
        const OrnamentDivider(),
        const SizedBox(height: AppSpacing.s6),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: surface.accent,
            side: BorderSide(color: surface.muted, width: 1.5),
          ),
          onPressed: onTap,
          child: Text(label, textAlign: TextAlign.center),
        ),
      ],
    ),
  );
}
