import 'package:material_ui/material_ui.dart';

import '../core/modules/app_module.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/hidayat_icon.dart';

/// "Ko'proq" tabi: Zikr, Kalendar, Asmaul Husna, Namoz va Tahorat o'rgatish.
/// (Tab taqsimoti — ochiq savol C1, tasdiqlanishi kerak.)
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const modules = [
    AppModule.tasbeh,
    AppModule.calendar,
    AppModule.asmaulHusna,
    AppModule.salahGuide,
    AppModule.wuduGuide,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ko\'proq')),
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.s4),
        itemCount: modules.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.s2),
        itemBuilder: (context, i) {
          final m = modules[i];
          return Material(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: ListTile(
              minTileHeight: AppLayout.touchTargetMin + 16,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
                side: const BorderSide(color: AppColors.borderDecorative),
              ),
              leading: HidayatIcon(m.icon, size: 44),
              title: Text(m.title, style: AppTypography.h3.copyWith(fontSize: 16)),
              subtitle: Text(m.subtitle, style: AppTypography.bodySm),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => m.open(context),
            ),
          );
        },
      ),
    );
  }
}
