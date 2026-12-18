import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/place.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/status_banner.dart';
import 'qibla_dial.dart';
import 'qibla_help.dart';
import 'qibla_math.dart';

enum CompassPhase { starting, live, noSensor }

/// Kompasning bir lahzalik o'lchovi.
class QiblaReading {
  const QiblaReading.starting()
    : phase = CompassPhase.starting,
      heading = null,
      accuracy = null,
      trueNorth = false;
  const QiblaReading.noSensor()
    : phase = CompassPhase.noSensor,
      heading = null,
      accuracy = null,
      trueNorth = false;
  const QiblaReading.live(
    double this.heading,
    this.accuracy, {
    this.trueNorth = false,
  }) : phase = CompassPhase.live;

  final CompassPhase phase;

  /// `true` — magnit og'ishi tuzatilgan: [heading] haqiqiy shimoldan.
  final bool trueNorth;

  /// Shimoldan gradus. Android'da -180..180 keladi.
  final double? heading;
  final double? accuracy;
}

/// Qibla ekranining sof ko'rinishi: sensorga bog'liq emas, testda har qanday
/// holatni ko'rsatish mumkin.
class QiblaPanel extends StatefulWidget {
  const QiblaPanel({
    super.key,
    required this.place,
    required this.reading,
    this.onChangePlace,
    this.onHelp,
    this.onRetry,
  });

  final Place place;
  final QiblaReading reading;
  final VoidCallback? onChangePlace;
  final VoidCallback? onHelp;
  final VoidCallback? onRetry;

  @override
  State<QiblaPanel> createState() => _QiblaPanelState();
}

class _QiblaPanelState extends State<QiblaPanel> {
  final _alignment = AlignmentTracker();

  CompassPhase get _phase => widget.reading.phase;
  double get _qibla => qiblaBearing(widget.place.lat, widget.place.lon);
  double get _distance =>
      distanceToMakkahKm(widget.place.lat, widget.place.lon);
  bool get _near => _distance < nearMakkahKm;
  CompassAccuracy get _accuracy => accuracyLevel(widget.reading.accuracy);
  bool get _reliable => _accuracy != CompassAccuracy.low && !_near;
  double? get _turn => widget.reading.heading == null
      ? null
      : shortestTurn(widget.reading.heading!, _qibla);

  @override
  void initState() {
    super.initState();
    _alignment.update(_turn, reliable: _reliable);
  }

  @override
  void didUpdateWidget(QiblaPanel old) {
    super.didUpdateWidget(old);
    final justAligned = _alignment.update(_turn, reliable: _reliable);
    // Ustida oyna ochiq bo'lsa titramaydi.
    if (justAligned && (ModalRoute.of(context)?.isCurrent ?? true)) {
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 560 && box.maxWidth > box.maxHeight;
      final margin = box.maxWidth < 360 ? AppSpacing.s4 : AppSpacing.s5;
      final dial = wide
          ? math.min(320.0, math.max(200.0, box.maxHeight - 88))
          : math.min(320.0, box.maxWidth * 0.76);

      final compass = [
        _dial(dial),
        const SizedBox(height: AppSpacing.s5),
        _headline(),
      ];
      final info = [
        _info(),
        const SizedBox(height: AppSpacing.s2),
        TextButton.icon(
          onPressed: widget.onHelp,
          icon: const Icon(Icons.help_outline, size: 20),
          label: const Text('Kompas qanday ishlaydi?'),
        ),
      ];

      return SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: margin,
          vertical: AppSpacing.s4,
        ),
        child: ContentBox(
          maxWidth: wide ? AppLayout.contentMaxWidth : 560,
          child: wide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Column(children: compass)),
                    const SizedBox(width: AppSpacing.s6),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _status(),
                          const SizedBox(height: AppSpacing.s4),
                          ...info,
                        ],
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _status(),
                    const SizedBox(height: AppSpacing.s5),
                    ...compass,
                    const SizedBox(height: AppSpacing.s6),
                    ...info,
                  ],
                ),
        ),
      );
    },
  );

  String get _side => _turn! >= 0 ? 'o\'ng' : 'chap';

  Widget _dial(double size) {
    final tone =
        _phase == CompassPhase.starting ||
            _near ||
            (_phase == CompassPhase.live && !_reliable)
        ? DialTone.muted
        : _alignment.aligned
        ? DialTone.aligned
        : DialTone.normal;
    final label = _near
        ? 'Kompas. Bu joyda qibla burchagi ko\'rsatilmaydi'
        : switch (_phase) {
            CompassPhase.starting => 'Kompas tayyorlanmoqda',
            CompassPhase.noSensor =>
              'Qibla shimoldan ${wholeDegrees(_qibla)} daraja, '
                  '${directionName(_qibla)} tomonda',
            CompassPhase.live =>
              _alignment.aligned
                  ? 'Telefon qiblaga qaradi'
                  : 'Qibla ${_turn!.abs().round()} daraja ${_side}da',
          };
    return Center(
      child: QiblaDial(
        size: size,
        heading: widget.reading.heading ?? 0,
        qibla: _qibla,
        tone: tone,
        showNeedle: _phase != CompassPhase.starting && !_near,
        showPointer: _phase == CompassPhase.live,
        semanticLabel: label,
      ),
    );
  }

  /// Kompas ostidagi asosiy ko'rsatma.
  Widget _headline() {
    if (_near) return const SizedBox.shrink();
    if (_phase == CompassPhase.starting) {
      return Text(
        'Kompas tayyorlanmoqda\u2026',
        textAlign: TextAlign.center,
        style: AppTypography.body.copyWith(color: AppColors.ink500),
      );
    }
    if (_phase == CompassPhase.noSensor) {
      return Column(
        children: [
          Text(
            '${wholeDegrees(_qibla)}\u00b0',
            style: AppTypography.display.copyWith(color: AppColors.primary800),
          ),
          Text(
            'shimoldan soat mili bo\'ylab, ${directionName(_qibla)} tomonda',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          ),
        ],
      );
    }

    final aligned = _alignment.aligned;
    final low = _accuracy == CompassAccuracy.low;
    final deg = _turn!.abs().round();
    final side = low
        ? 'Taxminan ${_side}ga'
        : '${_side[0].toUpperCase()}${_side.substring(1)}ga';
    // Ekran o'quvchi har gradusda emas, 15 gradusli pog'onada xabar beradi.
    final step = (deg / 15).round() * 15;
    const done = 'Telefon qiblaga qaradi';
    return Semantics(
      container: true,
      liveRegion: true,
      label: aligned
          ? done
          : 'Qibla ${step == 0 ? 'ozgina' : 'taxminan $step daraja'} ${_side}da',
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              aligned
                  ? Icons.check_circle
                  : _turn! >= 0
                  ? Icons.turn_right
                  : Icons.turn_left,
              size: 28,
              color: aligned
                  ? AppColors.success
                  : low
                  ? AppColors.ink500
                  : AppColors.gold700,
            ),
            const SizedBox(width: AppSpacing.s2),
            Flexible(
              child: Text(
                aligned ? done : '$side $deg\u00b0 buriling',
                textAlign: TextAlign.center,
                style: AppTypography.h2.copyWith(
                  color: aligned
                      ? AppColors.success
                      : low
                      ? AppColors.ink500
                      : AppColors.primary800,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Yuqoridagi holat banneri: aniqlik har doim ochiq ko'rsatiladi.
  Widget _status() {
    if (_near) {
      return const StatusBanner(
        kind: StatusKind.warning,
        message:
            'Tanlangan joy Makkaning o\'zida. Bu yerda kompas yo\'nalishni '
            'aniq ko\'rsata olmaydi. Boshqa shaharda bo\'lsangiz, joylashuvni '
            'o\'zgartiring.',
      );
    }
    return switch (_phase) {
      CompassPhase.starting => const _NeutralBanner(
        'Telefonni yerga parallel, tekis ushlab turing.',
      ),
      CompassPhase.noSensor => const StatusBanner(
        kind: StatusKind.error,
        message:
            'Telefonda kompas sensori topilmadi. Qiblani burchak '
            'bo\'yicha aniqlang.',
      ),
      CompassPhase.live => switch (_accuracy) {
        CompassAccuracy.good => const StatusBanner(
          kind: StatusKind.success,
          message: 'Kompas aniqligi yaxshi',
        ),
        CompassAccuracy.medium => const _CalibrationBanner(
          kind: StatusKind.warning,
          message:
              'Aniqlik o\'rtacha. Telefonni havoda 8 shaklida '
              'aylantiring.',
        ),
        CompassAccuracy.low => const _CalibrationBanner(
          kind: StatusKind.error,
          message:
              'Aniqlik past, yo\'nalishga tayanmang. Metall va '
              'magnitdan uzoqlashing, telefonni 8 shaklida aylantiring.',
        ),
      },
    };
  }

  Widget _info() {
    final heading = widget.reading.heading;
    final q = wholeDegrees(_qibla);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_phase == CompassPhase.noSensor && !_near) ...[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Burchak bo\'yicha aniqlash',
                    style: AppTypography.h3,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                const NumberedStep(
                  1,
                  'Oddiy kompas yoki xarita yordamida shimolni toping va '
                  'unga qarab turing.',
                ),
                NumberedStep(
                  2,
                  q <= 180
                      ? 'O\'ng tomonga $q\u00b0 buriling.'
                      : 'Chap tomonga ${360 - q}\u00b0 buriling. Bu o\'ng '
                            'tomondan $q\u00b0 bilan bir xil.',
                ),
                Text(
                  '90\u00b0 chorak, 180\u00b0 yarim aylanaga teng.',
                  style: AppTypography.bodySm,
                ),
                const SizedBox(height: AppSpacing.s4),
                OutlinedButton.icon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh, size: 20),
                  label: const Text('Kompasni qayta tekshirish'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
        AppCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s1,
          ),
          child: Column(
            children: [
              if (!_near) ...[
                _InfoRow('Qibla burchagi', '$q\u00b0'),
                const Divider(),
              ],
              if (heading != null) ...[
                _InfoRow('Joriy yo\'nalish', '${wholeDegrees(heading)}\u00b0'),
                const Divider(),
              ],
              _InfoRow('Makkagacha masofa', formatKm(_distance)),
              const Divider(),
              _PlaceRow(widget.place.name, onChange: widget.onChangePlace),
            ],
          ),
        ),
        if (heading != null && !_near)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s3,
              AppSpacing.s4,
              0,
            ),
            child: Text(
              widget.reading.trueNorth
                  ? 'Yo\'nalish haqiqiy shimolga moslab tuzatilgan. Yaqindagi '
                        'metall yoki magnit uni baribir bir necha darajaga '
                        'og\'dirishi mumkin.'
                  : 'Telefon magnit shimolni o\'lchaydi, shuning uchun '
                        'yo\'nalish bir necha darajaga farq qilishi mumkin.',
              style: AppTypography.bodySm,
            ),
          ),
      ],
    );
  }
}

final _value = AppTypography.body.copyWith(
  fontWeight: FontWeight.w600,
  fontVariations: const [FontVariation('wght', 600)],
  fontFeatures: const [FontFeature.tabularFigures()],
);

/// Yorliq + qiymat. Sig'masa qiymat pastki qatorga tushadi.
class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      alignment: Alignment.center,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s4,
          children: [
            Text(label, style: AppTypography.bodySm),
            Text(value, style: _value),
          ],
        ),
      ),
    ),
  );
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow(this.name, {this.onChange});
  final String name;
  final VoidCallback? onChange;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: 'Joylashuv: $name. O\'zgartirish',
    onTap: onChange,
    child: ExcludeSemantics(
      child: InkWell(
        onTap: onChange,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
          alignment: Alignment.center,
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.s4,
              children: [
                Text(name, style: _value),
                Text(
                  'O\'zgartirish',
                  style: _value.copyWith(color: AppColors.primary700),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _CalibrationBanner extends StatelessWidget {
  const _CalibrationBanner({required this.kind, required this.message});
  final StatusKind kind;
  final String message;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      StatusBanner(kind: kind, message: message),
      const SizedBox(height: AppSpacing.s4),
      const Center(child: FigureEight()),
    ],
  );
}

class _NeutralBanner extends StatelessWidget {
  const _NeutralBanner(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s4,
      vertical: AppSpacing.s3,
    ),
    decoration: BoxDecoration(
      color: AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.explore_outlined,
          size: 22,
          color: AppColors.primary800,
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodySm.copyWith(color: AppColors.ink700),
          ),
        ),
      ],
    ),
  );
}
