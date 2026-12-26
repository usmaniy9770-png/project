import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'tasbeh_controller.dart';

/// Sanoq halqasi: ichida son, atrofida progress va tasbeh donalari.
class CountRing extends StatelessWidget {
  const CountRing({super.key, required this.count, required this.target});

  final int count;

  /// 0 = cheksiz.
  final int target;

  bool get _reached => target > 0 && count >= target;

  /// Donalar soni: kichik maqsadda har dona bitta sanoq, kattasida ulush.
  static const _beads = 33;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    // 64px raqam o'zi juda katta: yana 30% dan ortiq kattalashsa halqaga
    // sig'maydi. Izoh esa to'liq kattalashadi — katta shriftda halqa ostida.
    final numberScaler = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: 1.3);
    final captionInside = scale <= 1.3;
    final size = 208.0 * scale.clamp(1.0, 1.2);
    final beads = target > 0 && target <= 40 ? target : _beads;
    final lit = target > 0
        ? (math.min(count, target) * beads / target).floor()
        : (count == 0 ? 0 : (count - 1) % beads + 1);

    final caption = _reached
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                size: 18,
                color: AppColors.success,
              ),
              Text(
                'Yetildi',
                textAlign: TextAlign.center,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.success,
                  fontWeight: FontWeight.w600,
                  fontVariations: const [FontVariation('wght', 600)],
                ),
              ),
            ],
          )
        : Text(
            count == 0
                ? 'Boshlash uchun bosing'
                : target > 0
                ? '$target dan'
                : 'Cheksiz sanoq',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          );

    final number = Text(
      '$count',
      textScaler: numberScaler,
      style: AppTypography.display.copyWith(
        fontSize: 64,
        height: 1.1,
        letterSpacing: -1.5,
        color: AppColors.primary800,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );

    return Semantics(
      container: true,
      liveRegion: true,
      label: [
        'Sanoq $count',
        if (target > 0) 'maqsad $target',
        if (_reached) 'maqsadga yetildi',
      ].join(', '),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: target > 0 ? math.min(1, count / target) : 0),
              duration: motion(context, AppMotion.fast),
              curve: Curves.easeOut,
              builder: (_, progress, child) => CustomPaint(
                painter: _RingPainter(
                  progress: progress,
                  beads: beads,
                  lit: lit,
                ),
                child: child,
              ),
              child: SizedBox.square(
                dimension: size,
                child: Padding(
                  padding: EdgeInsets.all(size * 0.17),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Faqat 4 va undan ortiq xonali sonda ishga tushadi.
                      Flexible(
                        child: FittedBox(fit: BoxFit.scaleDown, child: number),
                      ),
                      if (captionInside) caption,
                    ],
                  ),
                ),
              ),
            ),
            if (!captionInside) ...[
              const SizedBox(height: AppSpacing.s2),
              caption,
            ],
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.beads,
    required this.lit,
  });
  final double progress;
  final int beads;
  final int lit;

  static const _stroke = 10.0;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = size.width / 2;
    final beadR = beads > 24 ? 3.5 : 4.5;
    final ring = outer - 24;

    canvas.drawCircle(c, ring, Paint()..color = AppColors.surface);

    Paint arc(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = _stroke;
    canvas.drawCircle(c, ring, arc(AppColors.primary100));
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: ring),
        -math.pi / 2,
        math.pi * 2 * progress,
        false,
        arc(AppColors.primary700),
      );
    }

    for (var i = 0; i < beads; i++) {
      final a = -math.pi / 2 + math.pi * 2 * i / beads;
      final p = c + Offset(math.cos(a), math.sin(a)) * (outer - 6);
      if (i < lit) {
        canvas.drawCircle(p, beadR, Paint()..color = AppColors.gold500);
      } else {
        canvas.drawCircle(p, beadR, Paint()..color = AppColors.surface);
        canvas.drawCircle(
          p,
          beadR - 0.5,
          Paint()
            ..color = AppColors.primary200
            ..style = PaintingStyle.stroke,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.beads != beads || old.lit != lit;
}

/// Asosiy sanash tugmasi. Barmoq TEKKAN zahoti sanaydi (qo'yib yuborishni
/// kutmaydi) va har barmoqni alohida hisoblaydi — juda tez yoki ikki qo'llab
/// bosilganda ham birorta sanoq yo'qolmaydi.
class TasbehButton extends StatefulWidget {
  const TasbehButton({super.key, required this.onCount, this.size = 196});

  final VoidCallback onCount;
  final double size;

  @override
  State<TasbehButton> createState() => _TasbehButtonState();
}

class _TasbehButtonState extends State<TasbehButton> {
  final _pointers = <int>{};
  bool _focused = false;

  void _release(PointerEvent e) => setState(() => _pointers.remove(e.pointer));

  @override
  Widget build(BuildContext context) {
    final pressed = _pointers.isNotEmpty;
    return Semantics(
      container: true,
      button: true,
      label: 'Sanash',
      onTapHint: 'sanoqqa bitta qo\'shish',
      onTap: widget.onCount,
      child: ExcludeSemantics(
        child: FocusableActionDetector(
          onShowFocusHighlight: (v) => setState(() => _focused = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                widget.onCount();
                return null;
              },
            ),
          },
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                width: 3,
                color: _focused
                    ? AppColors.primary800
                    : const Color(0x00FFFFFF),
              ),
            ),
            child: AnimatedScale(
              scale: pressed ? 0.97 : 1,
              duration: motion(context, AppMotion.instant),
              curve: Curves.easeOut,
              child: AnimatedContainer(
                duration: motion(context, AppMotion.instant),
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0x520B2E22),
                      blurRadius: pressed ? 10 : 24,
                      offset: Offset(0, pressed ? 3 : 10),
                    ),
                  ],
                ),
                // Doira tashqarisidagi burchaklar bosilmasligi uchun.
                child: ClipOval(
                  // Tugma ustidan boshlangan surish sahifani siljitmaydi:
                  // aks holda tez bosishda ro'yxat qimirlab ketadi.
                  child: RawGestureDetector(
                    gestures: {
                      EagerGestureRecognizer:
                          GestureRecognizerFactoryWithHandlers<
                            EagerGestureRecognizer
                          >(EagerGestureRecognizer.new, (_) {}),
                    },
                    child: Listener(
                      behavior: HitTestBehavior.opaque,
                      onPointerDown: (e) {
                        if (e.buttons != kPrimaryButton) return;
                        setState(() => _pointers.add(e.pointer));
                        widget.onCount();
                      },
                      onPointerUp: _release,
                      onPointerCancel: _release,
                      child: CustomPaint(
                        painter: const _ButtonPainter(),
                        child: Center(
                          child: Text(
                            'Bosing',
                            style: AppTypography.h2.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Zumrad tosh: tashqi gardish, ichki qavariq yuz va yuqori chapdan yorug'lik.
class _ButtonPainter extends CustomPainter {
  const _ButtonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final outer = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary500, AppColors.primary900],
        ).createShader(outer),
    );
    final face = r * 0.91;
    final inner = Rect.fromCircle(center: c, radius: face);
    canvas.drawCircle(
      c,
      face,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.36, -0.48),
          radius: 1.05,
          colors: [
            Color(0xFF1F9A74),
            AppColors.primary700,
            AppColors.primary800,
          ],
          stops: [0, 0.55, 1],
        ).createShader(inner),
    );
    // Yuz chetidagi ingichka yorug' chiziq (yuqorida) va soya (pastda).
    canvas.drawCircle(
      c,
      face,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x8CFFFFFF), Color(0x00FFFFFF), Color(0x59052A20)],
        ).createShader(inner),
    );
    canvas.drawCircle(
      c,
      face * 0.86,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = const Color(0x80E3B94A),
    );
  }

  @override
  bool shouldRepaint(_ButtonPainter old) => false;
}

/// Maqsad tanlash oynasi.
Future<void> showTargetSheet(BuildContext context, TasbehController c) =>
    showAppSheet<void>(
      context,
      title: 'Maqsadni tanlang',
      builder: (_) => _TargetPicker(c),
    );

class _TargetPicker extends StatefulWidget {
  const _TargetPicker(this.c);
  final TasbehController c;

  @override
  State<_TargetPicker> createState() => _TargetPickerState();
}

class _TargetPickerState extends State<_TargetPicker> {
  static const _presets = [33, 99, 0];

  late final bool _custom = !_presets.contains(widget.c.target);
  late final _text = TextEditingController(
    text: _custom ? '${widget.c.target}' : '',
  );
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _pick(int v) {
    widget.c.setTarget(v);
    Navigator.pop(context);
  }

  void _save() {
    final v = int.tryParse(_text.text);
    if (v == null || v < 1 || v > TasbehController.maxTarget) {
      setState(() => _error = '1 dan 100000 gacha son kiriting');
      return;
    }
    _pick(v);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final v in _presets)
        _OptionRow(
          label: v == 0 ? 'Cheksiz' : '$v marta',
          selected: widget.c.target == v,
          onTap: () => _pick(v),
        ),
      const SizedBox(height: AppSpacing.s4),
      TextField(
        controller: _text,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: 'Boshqa son',
          floatingLabelBehavior: FloatingLabelBehavior.always,
          error: _error == null
              ? null
              : Semantics(
                  liveRegion: true,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: AppColors.error,
                      ),
                      const SizedBox(width: AppSpacing.s1),
                      Expanded(
                        child: Text(
                          _error!,
                          style: AppTypography.bodySm.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
          suffixIcon: _custom && _error == null
              ? const Icon(Icons.check, color: AppColors.primary700)
              : null,
        ),
      ),
      const SizedBox(height: AppSpacing.s4),
      FilledButton(onPressed: _save, child: const Text('Shu sonni saqlash')),
    ],
  );
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: selected,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary50 : null,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.body.copyWith(
                  color: selected ? AppColors.primary800 : AppColors.ink900,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  fontVariations: [FontVariation('wght', selected ? 600 : 400)],
                ),
              ),
            ),
            if (selected) const Icon(Icons.check, color: AppColors.primary700),
          ],
        ),
      ),
    ),
  );
}
