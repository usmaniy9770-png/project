import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Sakkiz qirrali yulduz (xatam) to'ri — Registon koshinlaridan ilhomlangan
/// geometrik naqsh. Faqat chiziqlar, juda past shaffoflikda: matn o'qilishiga
/// xalaqit bermaydi.
class StarLatticePainter extends CustomPainter {
  const StarLatticePainter({
    this.color = AppColors.primary700,
    this.opacity = 0.10,
    this.cell = 64,
    this.stroke = 1,
  });

  final Color color;
  final double opacity;
  final double cell;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: opacity)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    final r = cell / 2;

    // Sakkiz uchli yulduz: tashqi uchlar o'qlar bo'ylab, qo'shni yulduzlarga tegadi.
    Path star(Offset c, double outer, double inner, double rot) {
      final p = Path();
      for (var i = 0; i < 16; i++) {
        final rad = i.isEven ? outer : inner;
        final a = rot + i * math.pi / 8;
        final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      return p..close();
    }

    Path diamond(Offset c, double rad) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = math.pi / 4 + i * math.pi / 2;
        final pt = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
        i == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
      }
      return p..close();
    }

    final cols = (size.width / cell).ceil() + 1;
    final rows = (size.height / cell).ceil() + 1;
    for (var y = 0; y < rows; y++) {
      for (var x = 0; x < cols; x++) {
        final c = Offset(x * cell + r, y * cell + r);
        canvas.drawPath(star(c, r, r * 0.58, 0), paint);
        canvas.drawCircle(c, r * 0.16, paint);
        // Burchakdagi romb — to'rtta yulduz orasidagi bo'shliqni to'ldiradi
        canvas.drawPath(diamond(Offset(x * cell, y * cell), r * 0.34), paint);
      }
    }
  }

  @override
  bool shouldRepaint(StarLatticePainter old) =>
      old.color != color ||
      old.opacity != opacity ||
      old.cell != cell ||
      old.stroke != stroke;
}

/// Ekran foni: och zumrad-kulrang yuza + juda past kontrastli girih izi.
class PatternBackground extends StatelessWidget {
  const PatternBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: AppColors.surfaceAlt),
        const IgnorePointer(
          child: CustomPaint(
            painter: StarLatticePainter(
              color: AppColors.primary700,
              opacity: 0.05,
              cell: 72,
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// Sakkiz qirrali yulduz shaklidagi medalyon (oyat raqami, ro'yxat belgisi).
class StarMedallion extends StatelessWidget {
  const StarMedallion({
    super.key,
    required this.label,
    this.size = 40,
    this.fill = AppColors.primary50,
    this.line = AppColors.gold500,
    this.textColor = AppColors.primary800,
    this.fontSize,
  });

  final String label;
  final double size;
  final Color fill;
  final Color line;
  final Color textColor;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _StarPainter(fill: fill, line: line),
        child: Center(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontVariations: const [FontVariation('wght', 700)],
              fontSize: fontSize ?? size * 0.3,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter({required this.fill, required this.line});
  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 1;
    final path = Path();
    // 8 uchli yulduz: tashqi r, ichki r*0.78 almashadi
    for (var i = 0; i < 16; i++) {
      final rad = i.isEven ? r : r * 0.8;
      final a = -math.pi / 2 + i * math.pi / 8;
      final p = Offset(c.dx + rad * math.cos(a), c.dy + rad * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.fill != fill || old.line != line;
}

/// Bezakli ajratuvchi: oltin chiziq — o'rtada romb — oltin chiziq.
class OrnamentDivider extends StatelessWidget {
  const OrnamentDivider({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(
      child: Container(
        height: 1,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0x00C9A227), Color(0xAAC9A227)],
          ),
        ),
      ),
    );
    final lineR = Expanded(
      child: Container(
        height: 1,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xAAC9A227), Color(0x00C9A227)],
          ),
        ),
      ),
    );
    return Row(
      children: [
        line,
        const SizedBox(width: 10),
        if (label == null)
          Transform.rotate(
            angle: math.pi / 4,
            child: Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.gold500, width: 1.2),
              ),
            ),
          )
        else
          Text(
            label!,
            style: AppTypography.overline.copyWith(
              color: AppColors.primary800,
              fontSize: 13,
            ),
          ),
        const SizedBox(width: 10),
        lineR,
      ],
    );
  }
}
