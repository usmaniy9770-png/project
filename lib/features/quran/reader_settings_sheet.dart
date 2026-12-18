import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/data/quran_text.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'mushaf_text.dart';
import 'quran_widgets.dart';
import 'reader_settings.dart';

Future<void> showReaderSettings(BuildContext context, QuranRepository repo) =>
    showAppSheet<void>(
      context,
      title: 'O\'qish sozlamalari',
      builder: (_) => _Settings(repo: repo),
    );

class _Settings extends StatelessWidget {
  const _Settings({required this.repo});
  final QuranRepository repo;

  @override
  Widget build(BuildContext context) {
    final s = ReaderSettings.instance;
    const gap = SizedBox(height: AppSpacing.s5);
    const labelGap = SizedBox(height: AppSpacing.s2);
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) {
        final size = s.fontSizeFor(MediaQuery.sizeOf(context).width);
        final sample = repo.verseText(const VerseRef(1, 1));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FieldLabel('Shrift o\'lchami'),
            labelGap,
            SegmentedChoice<double>(
              options: {
                for (final v in ReaderSettings.sizes) v: '${v.round()}',
              },
              value: size,
              onChanged: s.setFontSize,
            ),
            const SizedBox(height: AppSpacing.s3),
            // Namuna haqiqiy yuzada, haqiqiy o'lchamda.
            Semantics(
              label: 'Namuna',
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s4,
                  vertical: AppSpacing.s2,
                ),
                decoration: BoxDecoration(
                  color: s.surface.bg,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.borderDecorative),
                ),
                child: LayoutBuilder(
                  builder: (context, c) => Text(
                    s.harakat ? sample : withoutHarakat(sample),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    textScaler: TextScaler.noScaling,
                    style: ayahStyle(
                      ayahPx(context, size, c.maxWidth),
                      s.surface.ink,
                    ),
                  ),
                ),
              ),
            ),
            gap,
            const FieldLabel('Ko\'rinish'),
            labelGap,
            SegmentedChoice<bool>(
              options: const {true: 'Mushaf', false: 'Oyat'},
              value: s.mushaf,
              onChanged: s.setMushaf,
            ),
            gap,
            const FieldLabel('Fon'),
            labelGap,
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final v in ReadingSurface.values) ...[
                    if (v.index > 0) const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: _SurfaceChoice(
                        surface: v,
                        selected: v == s.surface,
                        onTap: () => s.setSurface(v),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            const Divider(),
            _SwitchRow(
              title: 'Harakat (tashkil)',
              note: 'Faqat ko\'rinish o\'zgaradi, matn o\'zgarmaydi',
              value: s.harakat,
              onChanged: s.setHarakat,
            ),
            const Divider(),
            _SwitchRow(
              title: 'Lotincha o\'qilishi',
              note: 'Har bir oyat ostida (oyat rejimida)',
              value: s.translit,
              onChanged: s.setTranslit,
            ),
            const Divider(),
            _SwitchRow(
              title: 'Ekranni o\'chirmaslik',
              note: 'Faqat o\'qish ekrani ochiq turganda',
              value: s.keepAwake,
              onChanged: s.setKeepAwake,
            ),
          ],
        );
      },
    );
  }
}

class _SurfaceChoice extends StatelessWidget {
  const _SurfaceChoice({
    required this.surface,
    required this.selected,
    required this.onTap,
  });
  final ReadingSurface surface;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    selected: selected,
    label: '${surface.label} fon',
    child: ExcludeSemantics(
      child: Material(
        color: surface.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: selected
              ? const BorderSide(color: AppColors.primary700, width: 2.5)
              : const BorderSide(color: AppColors.borderFunctional),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.s1),
              child: Center(
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.s1,
                  children: [
                    Text(
                      surface.label,
                      style: semi(AppTypography.bodySm, surface.ink),
                    ),
                    if (selected)
                      Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: surface.accent,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.note,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: semi(AppTypography.body)),
                  Text(note, style: AppTypography.bodySm),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}
