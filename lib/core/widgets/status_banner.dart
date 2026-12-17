import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum StatusKind { success, warning, error }

/// Holat banneri. Har bir holat: rang + ikonka + matn (faqat rangga tayanmaydi,
/// WCAG SC 1.4.1).
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.kind,
    required this.message,
  });

  final StatusKind kind;
  final String message;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon, label) = switch (kind) {
      StatusKind.success => (
          const Color(0xFFE6F6EE),
          const Color(0xFF0A4A30),
          Icons.check,
          'Muvaffaqiyat',
        ),
      StatusKind.warning => (
          const Color(0xFFFFF6E0),
          const Color(0xFF6B4600),
          Icons.priority_high,
          'Ogohlantirish',
        ),
      StatusKind.error => (
          const Color(0xFFFDECEA),
          const Color(0xFF7A140F),
          Icons.close,
          'Xato',
        ),
    };
    final badge = switch (kind) {
      StatusKind.success => AppColors.success,
      StatusKind.warning => AppColors.warning,
      StatusKind.error => AppColors.error,
    };

    return Semantics(
      container: true,
      label: '$label: $message',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s4, vertical: AppSpacing.s3),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 20,
                height: 20,
                margin: const EdgeInsets.only(top: 2),
                decoration: BoxDecoration(color: badge, shape: BoxShape.circle),
                child: Icon(icon, size: 13, color: Colors.white),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  message,
                  style: AppTypography.bodySm.copyWith(color: fg, height: 1.45),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
