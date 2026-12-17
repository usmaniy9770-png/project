import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import 'tasbeh_controller.dart';

/// 04 — Zikr tasbeh. Faqat hisoblagich: zikr matnlari manba tasdiqlangach qo'shiladi.
class TasbehView extends StatefulWidget {
  const TasbehView({super.key, this.controller});

  /// Testlar uchun tashqaridan berish mumkin.
  final TasbehController? controller;

  @override
  State<TasbehView> createState() => _TasbehViewState();
}

class _TasbehViewState extends State<TasbehView> {
  TasbehController? _c;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _c = widget.controller;
    } else {
      SharedPreferences.getInstance().then((p) {
        if (mounted) setState(() => _c = TasbehController(p));
      });
    }
  }

  Future<void> _confirmReset(TasbehController c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sanoqni nolga qaytarish'),
        content: Text('Hozirgi son (${c.count}) o\'chadi. Davom etasizmi?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Bekor qilish')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Nolga qaytarish')),
        ],
      ),
    );
    if (ok == true) await c.reset();
  }

  Future<void> _editTarget(TasbehController c) async {
    final ctl = TextEditingController(text: c.target > 0 ? '${c.target}' : '');
    final v = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Maqsad sonini kiriting'),
        content: TextField(
          controller: ctl,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofocus: true,
          decoration: const InputDecoration(
              labelText: 'Maqsad (bo\'sh = cheksiz)'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Bekor qilish')),
          FilledButton(
              onPressed: () =>
                  Navigator.pop(ctx, int.tryParse(ctl.text) ?? 0),
              child: const Text('Saqlash')),
        ],
      ),
    );
    if (v != null) await c.setTarget(v);
  }

  @override
  Widget build(BuildContext context) {
    final c = _c;
    if (c == null) return const Center(child: CircularProgressIndicator());
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final progress =
            c.target > 0 ? (c.count / c.target).clamp(0.0, 1.0) : 0.0;
        return SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    liveRegion: true,
                    label: 'Sanoq ${c.count}'
                        '${c.target > 0 ? ', maqsad ${c.target}' : ''}',
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 220,
                        height: 220,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox.expand(
                              child: CircularProgressIndicator(
                                value: c.target > 0 ? progress : 0,
                                strokeWidth: 10,
                                backgroundColor: AppColors.primary100,
                                color: AppColors.primary700,
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('${c.count}',
                                    style: AppTypography.display
                                        .copyWith(fontSize: 56)),
                                Text(
                                  c.target > 0
                                      ? 'maqsad: ${c.target}'
                                      : 'maqsadsiz',
                                  style: AppTypography.bodySm,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  Text('Bugun: ${c.today}', style: AppTypography.body),
                  if (c.reachedTarget) ...[
                    const SizedBox(height: AppSpacing.s2),
                    Text('Maqsadga erishildi',
                        style: AppTypography.body
                            .copyWith(color: AppColors.success)),
                  ],
                  const SizedBox(height: AppSpacing.s6),
                  Semantics(
                    button: true,
                    label: 'Sanash. Bir marta bosing',
                    child: ExcludeSemantics(
                      child: SizedBox(
                        width: 190,
                        height: 190,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                              shape: const CircleBorder()),
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            c.increment();
                          },
                          child: const Icon(Icons.add, size: 64),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  Wrap(
                    spacing: AppSpacing.s3,
                    runSpacing: AppSpacing.s3,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => _editTarget(c),
                        icon: const Icon(Icons.flag_outlined),
                        label: const Text('Maqsad'),
                      ),
                      OutlinedButton.icon(
                        onPressed: c.count == 0 ? null : () => _confirmReset(c),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Nolga qaytarish'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
