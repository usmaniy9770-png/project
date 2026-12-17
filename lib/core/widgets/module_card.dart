import 'package:material_ui/material_ui.dart';

import '../modules/app_module.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'hidayat_icon.dart';

/// Bosh sahifadagi modul kartasi. Teginish maydoni butun karta (>= 48px).
class ModuleCard extends StatelessWidget {
  const ModuleCard({super.key, required this.module});

  final AppModule module;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${module.title}. ${module.subtitle}',
      child: ExcludeSemantics(
        child: Material(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          elevation: 1,
          shadowColor: const Color(0x330B2E22),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => module.open(context),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HidayatIcon(module.icon, size: 56),
                  const SizedBox(height: AppSpacing.s3),
                  Text(module.title,
                      style: AppTypography.h3.copyWith(fontSize: 15)),
                  const SizedBox(height: AppSpacing.s1),
                  Text(module.subtitle, style: AppTypography.bodySm),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
