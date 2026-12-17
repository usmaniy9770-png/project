import 'package:material_ui/material_ui.dart';

import '../../core/modules/app_module.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/module_card.dart';
import '../../core/widgets/status_banner.dart';

/// 01 — Bosh sahifa. Barcha modullarga bitta teginish bilan kirish.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const _gridModules = [
    AppModule.quran,
    AppModule.duas,
    AppModule.asmaulHusna,
    AppModule.calendar,
    AppModule.salahGuide,
    AppModule.wuduGuide,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('HIDAYAT')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints:
                const BoxConstraints(maxWidth: AppLayout.contentMaxWidth),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.s5),
              children: [
                _NextPrayerHero(
                    onTap: () => AppModule.prayerTimes.open(context)),
                const SizedBox(height: AppSpacing.s4),
                Row(
                  children: [
                    Expanded(child: ModuleCard(module: AppModule.qibla)),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(child: ModuleCard(module: AppModule.tasbeh)),
                  ],
                ),
                const SizedBox(height: AppSpacing.s6),
                Text('MODULLAR', style: AppTypography.overline),
                const SizedBox(height: AppSpacing.s3),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.s3,
                  crossAxisSpacing: AppSpacing.s3,
                  childAspectRatio: 1.05,
                  children: [
                    for (final m in _gridModules) ModuleCard(module: m),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "Keyingi namoz" kartasi. Namoz vaqtlari hisoblash usuli tasdiqlanmaguncha
/// haqiqiy vaqt ko'rsatilmaydi (taxminiy vaqt ko'rsatish noto'g'ri bo'lardi).
class _NextPrayerHero extends StatelessWidget {
  const _NextPrayerHero({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Keyingi namoz. Namoz vaqtlari hali sozlanmagan.',
      child: ExcludeSemantics(
        child: Material(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          clipBehavior: Clip.antiAlias,
          elevation: 2,
          shadowColor: const Color(0x330B2E22),
          child: Ink(
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.s5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KEYINGI NAMOZ',
                        style: AppTypography.overline
                            .copyWith(color: Colors.white70)),
                    const SizedBox(height: AppSpacing.s2),
                    Text('Namoz vaqtlari',
                        style:
                            AppTypography.h1.copyWith(color: Colors.white)),
                    const SizedBox(height: AppSpacing.s3),
                    Text(
                      'Joylashuv va hisoblash usuli tasdiqlangandan keyin shu yerda ko\'rinadi.',
                      style: AppTypography.body
                          .copyWith(color: Colors.white.withValues(alpha: .9)),
                    ),
                    const SizedBox(height: AppSpacing.s4),
                    const StatusBanner(
                      kind: StatusKind.warning,
                      message: 'Hisoblash usuli tasdiqlanmagan.',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
