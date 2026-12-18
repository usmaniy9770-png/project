import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'reader_settings.dart';

/// O'qish ekranining panellari: yuqori panel, o'qish ko'rsatkichi, pastki panel.

/// Panel yozuvi Flutter AppBar'idagi kabi 1.34 martagacha kattalashadi.
const barMaxScale = 1.34;

/// Yashiringan panel fokus va ekran o'quvchidan ham yashirinadi.
class _Hideable extends StatelessWidget {
  const _Hideable({required this.visible, required this.child});
  final bool visible;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeFocus(
    excluding: !visible,
    child: ExcludeSemantics(
      excluding: !visible,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: barMaxScale,
        child: child,
      ),
    ),
  );
}

class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    super.key,
    required this.surface,
    required this.height,
    required this.visible,
    required this.progress,
    required this.title,
    required this.bookmark,
    required this.onSettings,
  });

  final ReadingSurface surface;
  final double height;
  final bool visible;
  final ValueListenable<double> progress;
  final Widget title;
  final Widget bookmark;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final inset = MediaQuery.viewPaddingOf(context);
    return Column(
      children: [
        _Hideable(
          visible: visible,
          child: Material(
            color: surface.bg,
            child: Container(
              height: height,
              padding: EdgeInsets.only(
                left: inset.left + AppSpacing.s1,
                right: inset.right + AppSpacing.s1,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Orqaga',
                    icon: Icon(Icons.arrow_back_rounded, color: surface.ink),
                    onPressed: () => Navigator.maybePop(context),
                  ),
                  Expanded(child: title),
                  bookmark,
                  IconButton(
                    tooltip: 'O\'qish sozlamalari',
                    icon: Text(
                      'Aa',
                      style: AppTypography.h3.copyWith(color: surface.ink),
                    ),
                    onPressed: onSettings,
                  ),
                ],
              ),
            ),
          ),
        ),
        ReaderProgressLine(progress: progress, surface: surface),
      ],
    );
  }
}

/// Sura bo'ylab o'qish ko'rsatkichi; panel yashiringanda ham ko'rinadi.
class ReaderProgressLine extends StatelessWidget {
  const ReaderProgressLine({
    super.key,
    required this.progress,
    required this.surface,
  });
  final ValueListenable<double> progress;
  final ReadingSurface surface;
  static const height = 2.0;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: progress,
    builder: (_, p, _) => Semantics(
      label: 'Sura bo\'ylab o\'qildi',
      value: '${(p * 100).round()}%',
      child: Container(
        height: height,
        color: surface.hairline,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: p.clamp(0, 1),
          heightFactor: 1,
          child: ColoredBox(color: surface.line),
        ),
      ),
    ),
  );
}

class ReaderBottomBar extends StatelessWidget {
  const ReaderBottomBar({
    super.key,
    required this.surface,
    required this.visible,
    required this.prev,
    required this.next,
    required this.onPrev,
    required this.onNext,
    required this.onPick,
  });

  final ReadingSurface surface;
  final bool visible;

  /// `null` — chegara (1 yoki 114): tugma o'chiq.
  final Surah? prev;
  final Surah? next;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onPick;

  Widget _arrow(IconData icon, Surah? s, String what, VoidCallback onTap) =>
      IconButton(
        tooltip: s == null ? '$what sura yo\'q' : '$what sura: ${s.name}',
        iconSize: 30,
        constraints: const BoxConstraints(minWidth: 64, minHeight: 56),
        color: surface.ink,
        disabledColor: surface.ink.withValues(alpha: 0.3),
        icon: Icon(icon),
        onPressed: s == null ? null : onTap,
      );

  @override
  Widget build(BuildContext context) => ClipRect(
    child: AnimatedAlign(
      duration: motion(context, AppMotion.normal),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      heightFactor: visible ? 1 : 0,
      child: _Hideable(
        visible: visible,
        child: Material(
          color: surface.bg,
          child: Container(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: surface.hairline)),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppLayout.readingMaxWidth,
                    minHeight: 60,
                  ),
                  child: Row(
                    children: [
                      _arrow(
                        Icons.chevron_left_rounded,
                        prev,
                        'Oldingi',
                        onPrev,
                      ),
                      Expanded(
                        child: TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: surface.ink,
                          ),
                          onPressed: onPick,
                          child: const Text('Sura tanlash'),
                        ),
                      ),
                      _arrow(
                        Icons.chevron_right_rounded,
                        next,
                        'Keyingi',
                        onNext,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
