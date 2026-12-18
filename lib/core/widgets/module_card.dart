import 'package:material_ui/material_ui.dart';

import '../modules/app_module.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_ui.dart';
import 'hidayat_icon.dart';

/// Bosh sahifadagi modul kartasi. Bosiladigan maydon — butun karta.
/// [horizontal]: ikonka chapda (tezkor kartalar va katta shrift uchun).
class ModuleCard extends StatelessWidget {
  const ModuleCard({
    super.key,
    required this.module,
    this.horizontal = false,
    this.iconSize = 56,
    this.showSubtitle = true,
  });

  final AppModule module;
  final bool horizontal;
  final double iconSize;
  final bool showSubtitle;

  @override
  Widget build(BuildContext context) {
    final icon = HidayatIcon(module.icon, size: iconSize);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(module.title, style: AppTypography.h3.copyWith(fontSize: 16)),
        if (showSubtitle) Text(module.subtitle, style: AppTypography.bodySm),
      ],
    );
    return AppCard(
      semanticLabel: showSubtitle
          ? '${module.title}. ${module.subtitle}'
          : module.title,
      onTap: () => module.open(context),
      child: horizontal
          ? Row(
              children: [
                icon,
                const SizedBox(width: AppSpacing.s3),
                Expanded(child: text),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                icon,
                const SizedBox(height: AppSpacing.s3),
                text,
              ],
            ),
    );
  }
}
