import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'qibla_math.dart';

enum DialTone { normal, aligned, muted }

/// Kompas doirasi. Yuqoridagi ko'rsatkich — telefon yo'nalishi (qo'zg'almas);
/// daraja halqasi va qibla mili [heading] bilan birga aylanadi.
class QiblaDial extends StatefulWidget {
  const QiblaDial({
    super.key,
    required this.size,
    required this.heading,
    required this.qibla,
    this.tone = DialTone.normal,
    this.showNeedle = true,
    this.showPointer = true,
    this.semanticLabel,
  });

  final double size;
  final double heading;
  final double qibla;
  final DialTone tone;
  final bool showNeedle;
  final bool showPointer;
  final String? semanticLabel;

  @override
  State<QiblaDial> createState() => QiblaDialState();
}

class QiblaDialState extends State<QiblaDial>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, value: 1);

  // Yig'ilib boruvchi burchak: 359 -> 1 da doira orqaga aylanib ketmaydi.
  late double _from = widget.heading;
  late double _to = widget.heading;

  @visibleForTesting
  double get angle =>
      _from + (_to - _from) * Curves.easeOut.transform(_c.value);

  @override
  void didUpdateWidget(QiblaDial oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.heading == widget.heading) return;
    _from = angle;
    _to += shortestTurn(_to, widget.heading);
    final d = motion(context, AppMotion.fast);
    if (d == Duration.zero) {
      _c.value = 1;
    } else {
      _c
        ..duration = d
        ..forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Doira ichidagi yozuv joyi cheklangan; burchak yonida katta matnda ham bor.
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25);
    final aligned = widget.tone == DialTone.aligned;
    return Semantics(
      image: true,
      label: widget.semanticLabel,
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: SizedBox.square(
            dimension: widget.size,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.topCenter,
              children: [
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.surface,
                      boxShadow: AppShadows.e2,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _DialPainter(
                        angle: () => angle,
                        repaint: _c,
                        qibla: widget.qibla,
                        tone: widget.tone,
                        showNeedle: widget.showNeedle,
                        showArc: widget.showPointer,
                        scaler: scaler,
                      ),
                    ),
                  ),
                ),
                if (widget.showPointer)
                  Positioned(
                    top: -14,
                    child: aligned
                        ? Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.success,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.surface,
                                width: 3,
                              ),
                              boxShadow: AppShadows.e1,
                            ),
                            child: const Icon(
                              Icons.check,
                              size: 20,
                              color: Colors.white,
                            ),
                          )
                        : CustomPaint(
                            size: const Size(26, 22),
                            painter: _PointerPainter(
                              widget.tone == DialTone.muted
                                  ? AppColors.borderFunctional
                                  : AppColors.primary800,
                            ),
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

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Path()
      ..moveTo(3, 2)
      ..lineTo(size.width - 3, 2)
      ..lineTo(size.width / 2, size.height - 2)
      ..close();
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w;
    // Oq hoshiya ko'rsatkichni halqadan ajratadi.
    canvas.drawPath(p, stroke(AppColors.surface, 7));
    canvas.drawPath(p, stroke(color, 2));
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_PointerPainter old) => old.color != color;
}

class _DialPainter extends CustomPainter {
  _DialPainter({
    required this.angle,
    required Listenable repaint,
    required this.qibla,
    required this.tone,
    required this.showNeedle,
    required this.showArc,
    required this.scaler,
  }) : super(repaint: repaint);

  final double Function() angle;
  final double qibla;
  final DialTone tone;
  final bool showNeedle;
  final bool showArc;
  final TextScaler scaler;

  bool get _muted => tone == DialTone.muted;

  // Yozuvlar har kadrda qayta o'lchanmasligi uchun.
  final _labels = <int, TextPainter>{};

  TextPainter _label(int deg) => _labels.putIfAbsent(deg, () {
    final cardinal = deg % 90 == 0;
    final text = switch (deg) {
      0 => 'Sh',
      90 => 'Sq',
      180 => 'J',
      270 => 'G\'',
      _ => '$deg',
    };
    return TextPainter(
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      text: TextSpan(
        text: text,
        style: AppTypography.overline.copyWith(
          fontSize: cardinal ? 18 : 12,
          height: 1,
          letterSpacing: 0,
          fontWeight: cardinal ? FontWeight.w600 : FontWeight.w400,
          fontVariations: [FontVariation('wght', cardinal ? 600 : 400)],
          color: _muted || !cardinal
              ? AppColors.ink500
              : deg == 0
              ? AppColors.primary700
              : AppColors.ink700,
        ),
      ),
    )..layout();
  });

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final rot = angle();

    Offset at(double deg, double radius) {
      final a = (deg - rot - 90) * math.pi / 180;
      return c + Offset(math.cos(a), math.sin(a)) * radius;
    }

    Paint line(Color color, double w) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w;

    // Gardish va halqa.
    canvas.drawCircle(c, r - 0.5, line(AppColors.borderDecorative, 1));
    final ring = r * 0.93;
    canvas.drawCircle(
      c,
      ring,
      line(switch (tone) {
        DialTone.aligned => AppColors.success,
        DialTone.muted => AppColors.ink400,
        DialTone.normal => AppColors.primary700,
      }, tone == DialTone.aligned ? 6 : 2),
    );

    // Burilish yoyi: tepadagi ko'rsatkichdan qiblagacha, qisqa tomondan.
    if (showNeedle && showArc && tone == DialTone.normal) {
      final turn = shortestTurn(rot, qibla);
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ring),
        -math.pi / 2,
        turn * math.pi / 180,
        false,
        line(AppColors.gold500, 4),
      );
    }

    // Daraja chiziqlari.
    final tickOuter = r * 0.875;
    for (var d = 0; d < 360; d += 5) {
      final major = d % 30 == 0;
      canvas.drawLine(
        at(d.toDouble(), tickOuter),
        at(d.toDouble(), tickOuter - r * (major ? 0.085 : 0.045)),
        line(
          major && !_muted ? AppColors.ink700 : AppColors.ink400,
          major ? 2 : 1,
        ),
      );
    }

    // Harflar doim tik turadi — telefon burilganda ham o'qiladi.
    for (var d = 0; d < 360; d += 30) {
      final tp = _label(d);
      // Kichik kompasda yozuv daraja chizig'iga tegmasligi uchun ichkariroq.
      final a = (d - rot) * math.pi / 180;
      final half =
          (math.sin(a).abs() * tp.width + math.cos(a).abs() * tp.height) / 2;
      final p = at(
        d.toDouble(),
        math.min(r * (d % 90 == 0 ? 0.67 : 0.685), r * 0.79 - 4 - half),
      );
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }

    if (showNeedle) {
      final a = (qibla - rot) * math.pi / 180;
      _needle(canvas, c, r, a);
      _marker(canvas, at(qibla, ring), a);
    }
    _hub(canvas, c, r);
  }

  void _needle(Canvas canvas, Offset c, double r, double a) {
    final tip = r * 0.55;
    final tail = r * 0.24;
    final half = r * 0.062;
    // Oltin uch tanasi bilan bir xil qiyalikda boshlanadi.
    final goldAt = tip * 0.66;
    final goldHalf = half * (tip - goldAt) / tip;

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(a);

    if (!_muted) {
      canvas.drawShadow(
        Path()
          ..moveTo(0, -tip)
          ..lineTo(half, 0)
          ..lineTo(0, tail)
          ..lineTo(-half, 0)
          ..close(),
        const Color(0x660B2E22),
        3,
        false,
      );
    }

    void fill(Color color, List<Offset> points) => canvas.drawPath(
      Path()..addPolygon(points, true),
      Paint()..color = color,
    );

    // Ikki yoqli mil: chap yuz yorug', o'ng yuz soyada.
    void facet(double side, Color body, Color gold, Color back) {
      fill(body, [Offset(0, -tip), Offset(side * half, 0), Offset.zero]);
      fill(gold, [
        Offset(0, -tip),
        Offset(side * goldHalf, -goldAt),
        Offset(0, -goldAt),
      ]);
      fill(back, [Offset(0, tail), Offset(side * half, 0), Offset.zero]);
    }

    if (_muted) {
      facet(-1, AppColors.ink400, AppColors.ink400, AppColors.surfaceSunken);
      facet(
        1,
        AppColors.borderFunctional,
        AppColors.borderFunctional,
        AppColors.borderDecorative,
      );
    } else {
      facet(
        -1,
        AppColors.primary600,
        AppColors.goldLight,
        AppColors.primary100,
      );
      facet(1, AppColors.primary800, AppColors.gold600, AppColors.primary200);
    }
    canvas.restore();
  }

  /// Halqadagi qibla belgisi (romb) — tepadagi ko'rsatkichga to'g'rilanadi.
  void _marker(Canvas canvas, Offset p, double a) {
    if (tone == DialTone.aligned) return; // o'rnida tasdiq belgisi turadi
    canvas.save();
    canvas.translate(p.dx, p.dy);
    canvas.rotate(a + math.pi / 4);
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: 13, height: 13),
      const Radius.circular(3),
    );
    canvas.drawRRect(rect.inflate(2.5), Paint()..color = AppColors.surface);
    canvas.drawRRect(
      rect,
      Paint()..color = _muted ? AppColors.ink400 : AppColors.gold600,
    );
    canvas.restore();
  }

  void _hub(Canvas canvas, Offset c, double r) {
    final h = r * 0.135;
    canvas.drawShadow(
      Path()..addOval(Rect.fromCircle(center: c, radius: h)),
      const Color(0x660B2E22),
      2,
      false,
    );
    canvas.drawCircle(c, h, Paint()..color = AppColors.surface);
    canvas.drawCircle(
      c,
      h,
      Paint()
        ..color = _muted ? AppColors.ink400 : AppColors.primary700
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    final s = h * 0.86;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: c, width: s, height: s),
        const Radius.circular(2),
      ),
      Paint()..color = _muted ? AppColors.ink400 : AppColors.ink900,
    );
  }

  @override
  bool shouldRepaint(_DialPainter old) =>
      old.qibla != qibla ||
      old.tone != tone ||
      old.showNeedle != showNeedle ||
      old.showArc != showArc ||
      old.scaler != scaler;
}

/// Kalibrovka harakati: "8" shakli bo'ylab telefon belgisi ikki marta o'tadi.
class FigureEight extends StatelessWidget {
  const FigureEight({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 2),
      duration: motion(context, const Duration(seconds: 5)),
      curve: Curves.easeInOut,
      builder: (_, v, _) =>
          CustomPaint(size: const Size(84, 44), painter: _EightPainter(v)),
    ),
  );
}

class _EightPainter extends CustomPainter {
  const _EightPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(double t) {
      final a = t * 2 * math.pi + math.pi / 4;
      return Offset(
        size.width / 2 + math.sin(a) * (size.width / 2 - 10),
        size.height / 2 + math.sin(2 * a) * (size.height / 2 - 8),
      );
    }

    canvas.drawPath(
      Path()..addPolygon([for (var i = 0; i < 80; i++) at(i / 80)], true),
      Paint()
        ..color = AppColors.primary400
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    final phone = RRect.fromRectAndRadius(
      Rect.fromCenter(center: at(t % 1), width: 12, height: 20),
      const Radius.circular(3),
    );
    canvas.drawRRect(phone.inflate(2), Paint()..color = AppColors.surface);
    canvas.drawRRect(phone, Paint()..color = AppColors.primary800);
  }

  @override
  bool shouldRepaint(_EightPainter old) => old.t != t;
}
