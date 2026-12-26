import 'package:material_ui/material_ui.dart';

import '../core/modules/app_module.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/app_ui.dart';
import '../core/widgets/hidayat_icon.dart';
import '../core/widgets/ornaments.dart';

/// "Ko'proq" tabi: o'z tabiga ega bo'lmagan modullar va ilova haqida.
/// (Tab taqsimoti — ochiq savol C1, tasdiqlanishi kerak.)
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  static const _daily = [
    AppModule.tasbeh,
    AppModule.calendar,
    AppModule.asmaulHusna,
  ];
  static const _learn = [AppModule.salahGuide, AppModule.wuduGuide];

  @override
  Widget build(BuildContext context) {
    _MoreRow row(AppModule m) => _MoreRow(
      icon: HidayatIcon(m.icon, size: 44),
      title: m.title,
      subtitle: m.subtitle,
      onTap: () => m.open(context),
    );
    return Scaffold(
      appBar: HidayatAppBar(title: 'Ko\'proq'),
      body: ContentBox(
        maxWidth: AppLayout.readingMaxWidth,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s5,
            AppSpacing.s4,
            AppSpacing.s6,
          ),
          children: [
            _Group(title: 'Har kuni', rows: [for (final m in _daily) row(m)]),
            const SizedBox(height: AppSpacing.s6),
            _Group(title: 'O\'rganish', rows: [for (final m in _learn) row(m)]),
            const SizedBox(height: AppSpacing.s6),
            _Group(
              title: 'Ilova',
              rows: [
                _MoreRow(
                  icon: const _InfoTile(),
                  title: 'Ilova haqida',
                  subtitle: 'Versiya va manbalar',
                  onTap: () => showAboutSheet(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(
          left: AppSpacing.s4,
          bottom: AppSpacing.s2,
        ),
        child: Semantics(header: true, child: FieldLabel(title)),
      ),
      AppCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0)
                const Divider(indent: AppSpacing.s4 + 44 + AppSpacing.s4),
              rows[i],
            ],
          ],
        ),
      ),
    ],
  );
}

class _MoreRow extends StatelessWidget {
  const _MoreRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  final Widget icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    button: true,
    label: '$title. $subtitle',
    onTap: onTap,
    child: ExcludeSemantics(
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 72),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          child: Row(
            children: [
              icon,
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.h3.copyWith(fontSize: 16)),
                    Text(subtitle, style: AppTypography.bodySm),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.s2),
              const Icon(Icons.chevron_right, color: AppColors.ink400),
            ],
          ),
        ),
      ),
    ),
  );
}

class _InfoTile extends StatelessWidget {
  const _InfoTile();

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: AppColors.primary50,
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Icon(Icons.info_outline, color: AppColors.primary700),
  );
}

/// Ilova haqida: versiya, matn manbasi, shriftlar, hisob va ma'lumotlar.
Future<void> showAboutSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Ilova haqida',
  builder: (_) => const _About(),
);

class _About extends StatelessWidget {
  const _About();

  static const _facts = [
    ('Qur\'on matni', 'Açık Kuran (acikkuran.com)'),
    ('Shriftlar', 'Inter va Amiri, SIL Open Font License (OFL)'),
    (
      'Namoz vaqtlari',
      'Joylashuv bo\'yicha astronomik hisoblanadi. Mahalliy masjid jadvali '
          'bilan solishtiring.',
    ),
    (
      'Ma\'lumotlaringiz',
      'Sozlamalar, zikr hisobi va xatcho\'plar faqat shu qurilmada saqlanadi.',
    ),
  ];

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      MergeSemantics(
        child: Row(
          children: [
            const HidayatIcon(HidayatIconId.home, size: 56),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('HIDAYAT', style: AppTypography.h3),
                  Text('Versiya 0.1.0', style: AppTypography.bodySm),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.s5),
      const ExcludeSemantics(child: OrnamentDivider()),
      const SizedBox(height: AppSpacing.s5),
      for (final (i, f) in _facts.indexed) ...[
        if (i > 0) const SizedBox(height: AppSpacing.s4),
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(f.$1),
              const SizedBox(height: AppSpacing.s1),
              Text(f.$2, style: AppTypography.body),
            ],
          ),
        ),
      ],
    ],
  );
}
