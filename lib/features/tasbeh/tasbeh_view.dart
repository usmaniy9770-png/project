import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import 'tasbeh_controller.dart';
import 'tasbeh_parts.dart';

/// 04 — Zikr tasbeh. Faqat hisoblagich: zikr matnlari manba tasdiqlangach
/// qo'shiladi.
class TasbehView extends StatefulWidget {
  const TasbehView({super.key, this.controller});

  /// Testlar uchun tashqaridan berish mumkin.
  final TasbehController? controller;

  @override
  State<TasbehView> createState() => _TasbehViewState();
}

class _TasbehViewState extends State<TasbehView> {
  late TasbehController? _c = widget.controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    if (_c == null) _load();
  }

  Future<void> _load() async {
    try {
      final p = await SharedPreferences.getInstance();
      if (mounted) setState(() => _c = TasbehController.shared(p));
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _count(TasbehController c) {
    c.increment();
    if (c.target > 0 && c.count == c.target) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.lightImpact();
    }
  }

  Future<void> _reset(TasbehController c) async {
    final ok = await confirmDialog(
      context,
      title: 'Hisobni qayta boshlash?',
      message: 'Joriy hisob: ${c.count}. Bugungi jami son o\'zgarmaydi.',
      confirmLabel: 'Qayta boshlash',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final before = c.count;
    c.reset();
    showToast(
      context,
      'Hisob qayta boshlandi',
      onUndo: () => c.restore(before),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) {
      if (!_failed) return const SizedBox.shrink(); // <100ms: indikatorsiz
      return StateView(
        icon: HidayatIconId.zikr,
        title: 'Hisob ochilmadi',
        message:
            'Saqlangan sonni telefondan o\'qib bo\'lmadi. Qayta urinib '
            'ko\'ring yoki keyinroq oching.',
        primaryLabel: 'Qayta urinish',
        onPrimary: () {
          setState(() => _failed = false);
          _load();
        },
        secondaryLabel: 'Orqaga qaytish',
        onSecondary: () => Navigator.maybePop(context),
      );
    }
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 560 && box.maxWidth > box.maxHeight;
          final margin = box.maxWidth < 360 ? AppSpacing.s4 : AppSpacing.s5;
          final target = _TargetCard(
            c,
            onTap: () => showTargetSheet(context, c),
          );
          final ring = CountRing(count: c.count, target: c.target);
          final button = TasbehButton(
            size: box.maxWidth >= 600 && !wide ? 240 : 196,
            onCount: () => _count(c),
          );
          final reset = OutlinedButton.icon(
            onPressed: c.count == 0 ? null : () => _reset(c),
            icon: const Icon(Icons.refresh, size: 20),
            label: const Text('Qayta boshlash'),
          );
          final stats = _Stats(c);

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: margin,
              vertical: AppSpacing.s3,
            ),
            child: ContentBox(
              maxWidth: wide ? AppLayout.contentMaxWidth : 480,
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              ring,
                              const SizedBox(height: AppSpacing.s3),
                              target,
                              const SizedBox(height: AppSpacing.s3),
                              stats,
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.s6),
                        Expanded(
                          child: Column(
                            children: [
                              button,
                              const SizedBox(height: AppSpacing.s3),
                              reset,
                            ],
                          ),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        target,
                        const SizedBox(height: AppSpacing.s5),
                        ring,
                        const SizedBox(height: AppSpacing.s4),
                        button,
                        const SizedBox(height: AppSpacing.s5),
                        reset,
                        const SizedBox(height: AppSpacing.s3),
                        stats,
                        const SizedBox(height: AppSpacing.s3),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

final _strong = AppTypography.body.copyWith(
  fontWeight: FontWeight.w600,
  fontVariations: const [FontVariation('wght', 600)],
  fontFeatures: const [FontFeature.tabularFigures()],
);

class _TargetCard extends StatelessWidget {
  const _TargetCard(this.c, {required this.onTap});
  final TasbehController c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final value = c.target > 0 ? '${c.target} marta' : 'Cheksiz';
    return AppCard(
      onTap: onTap,
      semanticLabel: 'Maqsad: $value. O\'zgartirish',
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const FieldLabel('Maqsad'),
                const SizedBox(height: 2),
                Text(value, style: _strong),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.ink500),
        ],
      ),
    );
  }
}

/// Bugungi statistika.
class _Stats extends StatelessWidget {
  const _Stats(this.c);
  final TasbehController c;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s4,
      vertical: AppSpacing.s3,
    ),
    child: MergeSemantics(
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s4,
          children: [
            Text('Bugun jami', style: AppTypography.bodySm),
            Text(
              '${c.today}',
              style: AppTypography.h2.copyWith(
                color: AppColors.primary800,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
