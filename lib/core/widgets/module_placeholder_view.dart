import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'hidayat_icon.dart';
import 'status_banner.dart';

/// Hali qurilmagan modul uchun bo'sh holat (empty state).
///
/// Modul ekranlari bosqichma-bosqich quriladi. Diniy mazmun tasdiqlangan
/// manbalarsiz kiritilmaydi, shuning uchun u kutayotgan joyda [awaiting]
/// matni ko'rsatiladi (design/10-MANBALAR-TASDIQ-UCHUN.md).
class ModulePlaceholderView extends StatelessWidget {
  const ModulePlaceholderView({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.awaiting,
  });

  final HidayatIconId icon;
  final String title;
  final String description;

  /// Masalan: "Qur'on matni manbasi tasdiqlanishi kerak."
  final String? awaiting;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HidayatIcon(icon, size: 96),
                const SizedBox(height: AppSpacing.s5),
                Text(
                  title,
                  style: AppTypography.h2,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s3),
                Text(
                  description,
                  style: AppTypography.body.copyWith(color: AppColors.ink500),
                  textAlign: TextAlign.center,
                ),
                if (awaiting != null) ...[
                  const SizedBox(height: AppSpacing.s6),
                  StatusBanner(kind: StatusKind.warning, message: awaiting!),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
