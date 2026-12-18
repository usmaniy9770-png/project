import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/guide_progress.dart';
import '../data/quran_repository.dart';
import '../data/surah_names.dart';
import '../platform/device.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../util/dates.dart';
import 'app_ui.dart';
import 'hidayat_icon.dart';
import 'ornaments.dart';
import 'status_banner.dart';

/// O'rganish modullari (Asmaul Husna, Duolar, Namoz va Tahorat o'rgatish)
/// uchun umumiy bo'laklar.

// ---------------------------------------------------------------------------
// Yordamchilar

/// O'zgaruvchan shriftda vaznni to'g'ri almashtiradi.
TextStyle weighted(TextStyle s, int w) => s.copyWith(
  fontWeight: FontWeight.values[w ~/ 100 - 1],
  fontVariations: [FontVariation('wght', w.toDouble())],
);

/// Ekran cheti: 16 / 20 / 24 (design/02, 5-bo'lim).
double gutterOf(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  return w < 360
      ? AppSpacing.s4
      : w < 600
      ? AppSpacing.s5
      : AppSpacing.s6;
}

/// Katta shrift: gorizontal joylashuv vertikalga o'tadigan chegara.
bool largeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 22;

/// Qidiruv uchun soddalashtirish: kichik harf, tutuq belgilari tashlanadi,
/// chiziqcha — bo'sh joy.
String foldSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp("['`\u02bb\u02bc\u2018\u2019\u00b4]"), '')
    .replaceAll(RegExp(r'[-\s]+'), ' ')
    .trim();

/// Ulashadi; tizim oynasi ochilmasa — nusxalaydi va shuni aytadi.
Future<void> shareOrCopy(BuildContext context, String text) async {
  if (await Device.share(text)) return;
  await Device.copy(text);
  if (context.mounted) {
    showToast(context, 'Ulashish oynasi ochilmadi. Matn nusxalandi.');
  }
}

Future<void> copyWithToast(BuildContext context, String text) async {
  await Device.copy(text);
  if (context.mounted) showToast(context, 'Nusxalandi');
}

// ---------------------------------------------------------------------------
// Qidiruvli yuqori panel

/// Sarlavha <-> qidiruv maydoni. Holatni chaqiruvchi ekran saqlaydi.
class SearchableAppBar extends StatelessWidget implements PreferredSizeWidget {
  const SearchableAppBar({
    super.key,
    required this.title,
    required this.searchLabel,
    required this.hint,
    required this.controller,
    required this.searching,
    required this.onSearching,
  });

  final String title;
  final String searchLabel;
  final String hint;
  final TextEditingController controller;
  final bool searching;
  final ValueChanged<bool> onSearching;

  @override
  Size get preferredSize => const Size.fromHeight(AppLayout.appBarHeight);

  @override
  Widget build(BuildContext context) {
    if (!searching) {
      return HidayatAppBar(
        title: title,
        actions: [
          IconButton(
            tooltip: searchLabel,
            icon: const Icon(Icons.search_rounded),
            onPressed: () => onSearching(true),
          ),
          const SizedBox(width: AppSpacing.s1),
        ],
      );
    }
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      borderSide: side,
    );
    return HidayatAppBar(
      leading: IconButton(
        tooltip: 'Qidiruvni yopish',
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => onSearching(false),
      ),
      titleWidget: Padding(
        padding: const EdgeInsets.only(right: AppSpacing.s4),
        child: Semantics(
          label: searchLabel,
          child: TextField(
            controller: controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            style: AppTypography.body,
            decoration: InputDecoration(
              isDense: true,
              hintText: hint,
              hintStyle: AppTypography.body.copyWith(color: AppColors.ink500),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s2 + 2,
              ),
              enabledBorder: border(BorderSide.none),
              focusedBorder: border(
                const BorderSide(color: AppColors.goldLight, width: 2),
              ),
              suffixIconConstraints: const BoxConstraints(
                minWidth: 48,
                minHeight: 44,
              ),
              suffixIcon: ValueListenableBuilder(
                valueListenable: controller,
                builder: (_, v, _) => v.text.isEmpty
                    ? const SizedBox.shrink()
                    : IconButton(
                        tooltip: 'Matnni tozalash',
                        icon: const Icon(
                          Icons.close_rounded,
                          color: AppColors.ink700,
                        ),
                        onPressed: controller.clear,
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Qidiruv ochiq bo'lsa, tizim "orqaga" amali avval uni yopadi.
class SearchBackScope extends StatelessWidget {
  const SearchBackScope({
    super.key,
    required this.searching,
    required this.onClose,
    required this.child,
  });
  final bool searching;
  final VoidCallback onClose;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    // Ko'rinmayotgan tab (IndexedStack) orqaga qaytishni to'smasin.
    canPop: !searching || !Visibility.of(context),
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onClose();
    },
    child: child,
  );
}

// ---------------------------------------------------------------------------
// Pastki navigatsiya

/// Doimiy pastki panel: ‹ Oldingi · 7 / 99 · Keyingi ›.
///
/// Katta shriftda "Oldingi" ikonkaga aylanadi (yorlig'i screen reader'da
/// qoladi) va hisob yashirinadi — u yuqori panelda ko'rsatiladi.
class StepNavBar extends StatelessWidget {
  const StepNavBar({
    super.key,
    required this.onPrevious,
    required this.onNext,
    this.nextLabel = 'Keyingi',
    this.finishing = false,
    this.counter,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final String nextLabel;
  final bool finishing;
  final String? counter;

  @override
  Widget build(BuildContext context) {
    final large = largeText(context);
    final pad = gutterOf(context);
    const tight = EdgeInsets.all(AppSpacing.s2);

    final prev = large
        ? SizedBox(
            width: 64,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: onPrevious,
              child: const Icon(
                Icons.chevron_left_rounded,
                semanticLabel: 'Oldingi',
                size: 28,
              ),
            ),
          )
        : Expanded(
            flex: 4,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(padding: tight),
              onPressed: onPrevious,
              child: const _NavLabel(
                'Oldingi',
                leading: Icons.chevron_left_rounded,
              ),
            ),
          );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Color(0x140B2E22),
            blurRadius: 16,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: pad,
                vertical: AppSpacing.s3,
              ),
              child: Row(
                children: [
                  prev,
                  if (counter != null && !large)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s3,
                      ),
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          counter!,
                          style: weighted(AppTypography.bodySm, 600).copyWith(
                            color: AppColors.ink700,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    )
                  else
                    const SizedBox(width: AppSpacing.s3),
                  Expanded(
                    flex: counter == null ? 5 : 4,
                    child: FilledButton(
                      style: FilledButton.styleFrom(padding: tight),
                      onPressed: onNext,
                      child: _NavLabel(
                        nextLabel,
                        trailing: large
                            ? null
                            : finishing
                            ? Icons.check_rounded
                            : Icons.chevron_right_rounded,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavLabel extends StatelessWidget {
  const _NavLabel(this.text, {this.leading, this.trailing});
  final String text;
  final IconData? leading;
  final IconData? trailing;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      if (leading != null) Icon(leading, size: 22),
      Flexible(child: Text(text, textAlign: TextAlign.center)),
      if (trailing != null) ...[
        const SizedBox(width: 2),
        Icon(trailing, size: 22),
      ],
    ],
  );
}

// ---------------------------------------------------------------------------
// Qo'llanma ma'lumoti

class GuideStep {
  const GuideStep(this.title, this.body, {this.fard = false});
  final String title;
  final String body;

  /// Mavjud matnda farz deb belgilangan amal.
  final bool fard;
}

/// Qo'llanmaning bitta bo'limi: yo matn, yo ro'yxat, yo jadval.
class GuideSection {
  const GuideSection(
    this.title, {
    this.body,
    this.fard = false,
    this.items = const [],
    this.itemsForbidden = false,
    this.table = const [],
    this.surahs = const [],
    this.icon,
  });

  GuideSection.step(
    GuideStep s, {
    List<int> surahs = const [],
    HidayatIconId? icon,
  }) : this(s.title, body: s.body, fard: s.fard, surahs: surahs, icon: icon);

  final String title;
  final String? body;
  final bool fard;
  final List<String> items;

  /// `true` — "bo'lmasligi kerak" ro'yxati (x belgisi).
  final bool itemsForbidden;
  final List<(String, String)> table;

  /// Qur'on ma'lumotidan to'liq keltiriladigan suralar.
  final List<int> surahs;
  final HidayatIconId? icon;
}

class Guide {
  const Guide({
    required this.id,
    required this.title,
    required this.icon,
    required this.notice,
    required this.sections,
    this.source,
  });

  /// Saqlash kaliti: "guide.ID.done". O'zgartirilsa progress yo'qoladi.
  final String id;
  final String title;
  final HidayatIconId icon;
  final String notice;
  final List<GuideSection> sections;

  /// Manba oyat (bo'lsa) — ro'yxat ostidan ochiladi.
  final VerseRef? source;
}

enum _RowState { done, current, todo }

// ---------------------------------------------------------------------------
// Bo'limlar ro'yxati

class GuideOverviewScreen extends StatefulWidget {
  const GuideOverviewScreen({super.key, required this.guide});
  final Guide guide;

  @override
  State<GuideOverviewScreen> createState() => _GuideOverviewScreenState();
}

class _GuideOverviewScreenState extends State<GuideOverviewScreen> {
  late final _progress = GuideProgress.of(
    widget.guide.id,
    widget.guide.sections.length,
  )..load();

  void _open(int i) => Navigator.of(context).push(
    appRoute<void>(
      (_) => GuideStepScreen(
        guide: widget.guide,
        progress: _progress,
        initialIndex: i,
      ),
    ),
  );

  Future<void> _reset() async {
    if (!await _confirmReset(context, _progress)) return;
    final undo = _progress.reset();
    if (mounted) showToast(context, 'Belgilar tozalandi', onUndo: undo);
  }

  void _showSource(VerseRef ref) => showAppSheet<void>(
    context,
    title: 'Manba',
    builder: (_) => _QuranBlock(
      builder: (repo) =>
          _VersePanel(label: verseLabel([ref]), text: repo.verseText(ref)),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final g = widget.guide;
    return Scaffold(
      appBar: HidayatAppBar(title: g.title),
      body: ListenableBuilder(
        listenable: _progress,
        builder: (context, _) {
          if (!_progress.loaded) return const SkeletonList();
          final current = _progress.current;
          final gutter = gutterOf(context);
          final wide = MediaQuery.sizeOf(context).width >= 700;

          final head = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ProgressCard(
                guide: g,
                progress: _progress,
                onContinue: () => _open(current ?? 0),
                onRestart: _reset,
              ),
              const SizedBox(height: AppSpacing.s4),
              StatusBanner(kind: StatusKind.warning, message: g.notice),
            ],
          );
          final list = Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(
                "Bo'limlar",
                trailing: Text(
                  '${g.sections.length} ta',
                  style: AppTypography.bodySm,
                ),
              ),
              AppCard(
                padding: const EdgeInsets.all(AppSpacing.s2),
                child: GuideSectionList(
                  guide: g,
                  progress: _progress,
                  current: current,
                  onTap: _open,
                ),
              ),
              if (g.source != null) ...[
                const SizedBox(height: AppSpacing.s4),
                LinkRow(
                  label: 'Manba',
                  text: verseLabel([g.source!]),
                  action: "Oyatni ko'rish",
                  onTap: () => _showSource(g.source!),
                ),
              ],
              if (_progress.started && !_progress.complete) ...[
                const SizedBox(height: AppSpacing.s3),
                Align(
                  child: TextButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.restart_alt_rounded, size: 20),
                    label: const Text('Belgilarni tozalash'),
                  ),
                ),
              ],
            ],
          );

          return ContentBox(
            maxWidth: wide ? 960 : AppLayout.readingMaxWidth,
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpacing.s5,
                gutter,
                AppSpacing.s8,
              ),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: head),
                        const SizedBox(width: AppSpacing.s6),
                        Expanded(flex: 5, child: list),
                      ],
                    )
                  : Column(
                      children: [
                        head,
                        const SizedBox(height: AppSpacing.s6),
                        list,
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

Future<bool> _confirmReset(BuildContext context, GuideProgress p) =>
    confirmDialog(
      context,
      title: 'Boshidan boshlaysizmi?',
      message: p.doneCount == 0
          ? "Qo'llanma birinchi bo'limdan boshlanadi."
          : "${p.doneCount} ta bo'limdagi \"Tugatilgan\" belgisi o'chadi. "
                "Matnlar o'zgarmaydi.",
      confirmLabel: 'Boshidan boshlash',
      destructive: true,
    );

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.guide,
    required this.progress,
    required this.onContinue,
    required this.onRestart,
  });
  final Guide guide;
  final GuideProgress progress;
  final VoidCallback onContinue;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final current = progress.current;
    final total = progress.total;
    final large = largeText(context);
    final status = current == null
        ? "Hamma bo'limlar tugatildi"
        : '${progress.started ? 'Navbatdagi' : 'Birinchi'}: '
              '${guide.sections[current].title}';

    final text = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            label: "$total bo'limdan ${progress.doneCount} tasi o'rganildi",
            child: ExcludeSemantics(
              child: Wrap(
                spacing: AppSpacing.s2,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  Text(
                    '${progress.doneCount} / $total',
                    style: AppTypography.h1.copyWith(
                      color: AppColors.primary800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text("o'rganildi", style: AppTypography.bodySm),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            status,
            style: AppTypography.bodySm.copyWith(color: AppColors.ink700),
          ),
        ],
      ),
    );

    return AppCard(
      shadow: AppShadows.e2,
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (large) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: HidayatIcon(guide.icon, size: 56),
            ),
            const SizedBox(height: AppSpacing.s3),
            text,
          ] else
            Row(
              children: [
                HidayatIcon(guide.icon, size: 64),
                const SizedBox(width: AppSpacing.s4),
                Expanded(child: text),
              ],
            ),
          const SizedBox(height: AppSpacing.s4),
          GuideBar(value: progress.doneCount / total),
          const SizedBox(height: AppSpacing.s5),
          if (current == null)
            OutlinedButton(
              onPressed: onRestart,
              child: const Text('Boshidan boshlash'),
            )
          else
            FilledButton(
              onPressed: onContinue,
              child: Text(progress.started ? 'Davom ettirish' : 'Boshlash'),
            ),
        ],
      ),
    );
  }
}

/// Progress chizig'i (qiymati yonidagi matnda o'qiladi).
class GuideBar extends StatelessWidget {
  const GuideBar({super.key, required this.value, this.height = 8});
  final double value;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: SizedBox(
        height: height,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: AppColors.surfaceSunken),
            AnimatedFractionallySizedBox(
              duration: motion(context, AppMotion.slow),
              curve: Curves.easeOutCubic,
              alignment: Alignment.centerLeft,
              widthFactor: value.clamp(0, 1),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary700,
                  borderRadius: BorderRadius.circular(height / 2),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Raqamlangan bo'limlar: ✓ / ● / ○ belgilar vertikal chiziq bilan ulanadi.
class GuideSectionList extends StatelessWidget {
  const GuideSectionList({
    super.key,
    required this.guide,
    required this.progress,
    required this.current,
    required this.onTap,
  });
  final Guide guide;
  final GuideProgress progress;

  /// Ajratib ko'rsatiladigan bo'lim.
  final int? current;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final n = guide.sections.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < n; i++)
          _SectionRow(
            index: i,
            section: guide.sections[i],
            state: progress.isDone(i)
                ? _RowState.done
                : i == current
                ? _RowState.current
                : _RowState.todo,
            highlighted: i == current,
            last: i == n - 1,
            onTap: () => onTap(i),
          ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({
    required this.index,
    required this.section,
    required this.state,
    required this.highlighted,
    required this.last,
    required this.onTap,
  });
  final int index;
  final GuideSection section;
  final _RowState state;
  final bool highlighted;
  final bool last;
  final VoidCallback onTap;

  static const _mark = 28.0;

  @override
  Widget build(BuildContext context) {
    final label = switch (state) {
      _RowState.done => 'Tugatilgan',
      _RowState.current => 'Joriy',
      _RowState.todo => 'Boshlanmagan',
    };
    return Semantics(
      button: true,
      selected: highlighted,
      label:
          "${index + 1}-bo'lim. ${section.title}. $label"
          "${section.fard ? '. Farz' : ''}",
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: highlighted ? AppColors.primary50 : const Color(0x00FFFFFF),
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: CustomPaint(
            painter: _RailPainter(
              x: AppSpacing.s3 + _mark / 2,
              gap: _mark / 2 + 4,
              first: index == 0,
              last: last,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 64),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.s3,
                  vertical: AppSpacing.s2 + 2,
                ),
                child: Row(
                  children: [
                    _StateMark(state, size: _mark),
                    const SizedBox(width: AppSpacing.s4),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.title,
                            style: weighted(AppTypography.body, 600),
                          ),
                          const SizedBox(height: 2),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                "${index + 1}-bo'lim · $label",
                                style: AppTypography.bodySm.copyWith(
                                  color: state == _RowState.todo
                                      ? AppColors.ink500
                                      : AppColors.primary800,
                                ),
                              ),
                              if (section.fard) const FardBadge(),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 22,
                      color: AppColors.ink400,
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

class _StateMark extends StatelessWidget {
  const _StateMark(this.state, {required this.size});
  final _RowState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final todo = state == _RowState.todo;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: todo ? AppColors.surface : AppColors.primary700,
        border: todo
            ? Border.all(color: AppColors.borderFunctional, width: 1.5)
            : null,
      ),
      child: switch (state) {
        _RowState.done => const Icon(
          Icons.check_rounded,
          size: 18,
          color: Colors.white,
        ),
        _RowState.current => Center(
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
          ),
        ),
        _RowState.todo => null,
      },
    );
  }
}

class _RailPainter extends CustomPainter {
  const _RailPainter({
    required this.x,
    required this.gap,
    required this.first,
    required this.last,
  });
  final double x;
  final double gap;
  final bool first;
  final bool last;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = AppColors.borderDecorative
      ..strokeWidth = 2;
    final y = size.height / 2;
    if (!first) canvas.drawLine(Offset(x, 0), Offset(x, y - gap), p);
    if (!last) canvas.drawLine(Offset(x, y + gap), Offset(x, size.height), p);
  }

  @override
  bool shouldRepaint(_RailPainter old) =>
      old.first != first || old.last != last;
}

class FardBadge extends StatelessWidget {
  const FardBadge({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.readingSepiaBg,
      borderRadius: BorderRadius.circular(AppRadius.xs),
      border: Border.all(color: AppColors.goldHairline),
    ),
    child: Text(
      'FARZ',
      semanticsLabel: 'Farz',
      style: AppTypography.overline.copyWith(color: AppColors.readingSepiaGold),
    ),
  );
}

/// Yorliq + matn + chevron: boshqa joyga olib boradigan qator.
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.label,
    required this.text,
    required this.action,
    required this.onTap,
  });
  final String label;
  final String text;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    semanticLabel: '$label: $text. $action',
    padding: const EdgeInsets.all(AppSpacing.s4),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FieldLabel(label),
              const SizedBox(height: AppSpacing.s1),
              Text(text, style: weighted(AppTypography.body, 600)),
              const SizedBox(height: 2),
              Text(
                action,
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.primary800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        const Icon(Icons.chevron_right_rounded, color: AppColors.primary700),
      ],
    ),
  );
}

// ---------------------------------------------------------------------------
// Qadam ekrani

class GuideStepScreen extends StatefulWidget {
  const GuideStepScreen({
    super.key,
    required this.guide,
    required this.progress,
    required this.initialIndex,
  });
  final Guide guide;
  final GuideProgress progress;
  final int initialIndex;

  @override
  State<GuideStepScreen> createState() => _GuideStepScreenState();
}

class _GuideStepScreenState extends State<GuideStepScreen> {
  late int _index = widget.initialIndex;
  late PageController _pages = PageController(initialPage: _index);
  bool _finished = false;

  int get _total => widget.guide.sections.length;

  @override
  void initState() {
    super.initState();
    // Ro'yxat ekrani hozir chizilayotgan bo'lishi mumkin — kadrdan keyin.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.progress.visit(_index);
    });
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(i);
    } else {
      _pages.animateToPage(
        i,
        duration: AppMotion.normal,
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onPage(int i) {
    // Faqat ketma-ket oldinga o'tish "tugatildi" hisoblanadi; ro'yxatdan
    // sakrash hisoblanmaydi.
    if (i == _index + 1) widget.progress.markDone(_index);
    setState(() => _index = i);
    widget.progress.visit(i);
  }

  void _finish() {
    widget.progress.markDone(_index);
    setState(() => _finished = true);
  }

  /// [i]-bo'limni ochadi (yakun ekranidan yoki ro'yxatdan).
  void _openAt(int i) {
    final old = _pages;
    setState(() {
      _finished = false;
      _index = i;
      _pages = PageController(initialPage: i);
    });
    widget.progress.visit(i);
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  Future<void> _startOver() async {
    if (!await _confirmReset(context, widget.progress) || !mounted) return;
    widget.progress.reset();
    _openAt(0);
  }

  Future<void> _showList() async {
    final i = await showAppSheet<int>(
      context,
      title: "Bo'limlar ro'yxati",
      builder: (ctx) => GuideSectionList(
        guide: widget.guide,
        progress: widget.progress,
        current: _index,
        onTap: (i) => Navigator.pop(ctx, i),
      ),
    );
    if (i != null && i != _index && mounted) _openAt(i);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return Scaffold(
        appBar: HidayatAppBar(title: widget.guide.title),
        body: _FinishedView(
          guide: widget.guide,
          progress: widget.progress,
          onRestart: _startOver,
          onContinue: () => _openAt(widget.progress.current ?? 0),
          onList: () => Navigator.pop(context),
        ),
      );
    }
    final gutter = gutterOf(context);
    final last = _index == _total - 1;
    return Scaffold(
      appBar: HidayatAppBar(
        centerTitle: true,
        titleWidget: Semantics(
          liveRegion: true,
          label: "$_total bo'limdan ${_index + 1}-bo'lim",
          excludeSemantics: true,
          child: Text(
            '${_index + 1} / $_total',
            style: const TextStyle(
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
        actions: [
          IconButton(
            tooltip: "Bo'limlar ro'yxati",
            icon: const Icon(Icons.format_list_bulleted_rounded),
            onPressed: _showList,
          ),
          const SizedBox(width: AppSpacing.s1),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(gutter, AppSpacing.s3, gutter, 0),
            child: Align(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppLayout.contentMaxWidth,
                ),
                child: GuideBar(value: (_index + 1) / _total, height: 6),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              key: ObjectKey(_pages),
              controller: _pages,
              itemCount: _total,
              onPageChanged: _onPage,
              itemBuilder: (_, i) => _StepPage(guide: widget.guide, index: i),
            ),
          ),
        ],
      ),
      bottomNavigationBar: StepNavBar(
        onPrevious: _index == 0 ? null : () => _go(_index - 1),
        onNext: last ? _finish : () => _go(_index + 1),
        nextLabel: last ? 'Tugatish' : 'Keyingi',
        finishing: last,
      ),
    );
  }
}

class _StepPage extends StatelessWidget {
  const _StepPage({required this.guide, required this.index});
  final Guide guide;
  final int index;

  @override
  Widget build(BuildContext context) {
    final s = guide.sections[index];
    final size = MediaQuery.sizeOf(context);
    final gutter = gutterOf(context);
    final sideBySide = size.width >= 600 && size.width > size.height;

    final heading = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (s.fard) ...[
          const FardBadge(),
          const SizedBox(height: AppSpacing.s2),
        ],
        Semantics(
          header: true,
          child: Text(
            s.title,
            style: largeText(context)
                ? weighted(AppTypography.h2, 700)
                : AppTypography.h1,
          ),
        ),
      ],
    );
    final scheme = GuideScheme(
      icon: s.icon ?? guide.icon,
      index: index,
      total: guide.sections.length,
      height: size.width < 360 || sideBySide ? 164 : 208,
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.body != null) _BodyText(s.body!),
        if (s.items.isNotEmpty)
          _ItemsCard(items: s.items, forbidden: s.itemsForbidden),
        if (s.table.isNotEmpty) _TableCard(rows: s.table),
        for (final n in s.surahs)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.s5),
            child: _QuranBlock(
              builder: (repo) {
                final surah = repo.surah(n);
                return _VersePanel(
                  label: '${surah.name} surasi',
                  text: [
                    for (final (i, v) in surah.verses.indexed)
                      '$v \uFD3F${arabicDigits(i + 1)}\uFD3E',
                  ].join(' '),
                );
              },
            ),
          ),
      ],
    );

    return ContentBox(
      maxWidth: sideBySide
          ? AppLayout.contentMaxWidth
          : AppLayout.readingMaxWidth,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.s5,
          gutter,
          AppSpacing.s8,
        ),
        child: sideBySide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 2, child: scheme),
                  const SizedBox(width: AppSpacing.s6),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        heading,
                        const SizedBox(height: AppSpacing.s4),
                        content,
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  heading,
                  const SizedBox(height: AppSpacing.s4),
                  scheme,
                  const SizedBox(height: AppSpacing.s5),
                  content,
                ],
              ),
      ),
    );
  }
}

/// Matnni faqat mavjud gap chegarasida bo'ladi; so'zlar o'zgarmaydi.
List<String> splitSentences(String body) =>
    body.split(RegExp(r'(?<=\.) (?=\S)'));

class _BodyText extends StatelessWidget {
  const _BodyText(this.body);
  final String body;

  @override
  Widget build(BuildContext context) {
    final parts = splitSentences(body);
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < parts.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 ? 0 : AppSpacing.s4),
              child: parts.length == 1
                  ? Text(parts[i], style: AppTypography.bodyLg)
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _Bullet(child: _Diamond()),
                        Expanded(
                          child: Text(parts[i], style: AppTypography.bodyLg),
                        ),
                      ],
                    ),
            ),
        ],
      ),
    );
  }
}

/// Belgini birinchi qator o'rtasiga tushiradi (shrift kattalashsa ham).
class _Bullet extends StatelessWidget {
  const _Bullet({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 28,
    height: MediaQuery.textScalerOf(context).scale(27),
    child: Align(alignment: Alignment.centerLeft, child: child),
  );
}

class _Diamond extends StatelessWidget {
  const _Diamond();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 3),
    child: Transform.rotate(
      angle: math.pi / 4,
      child: Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.gold500, width: 1.6),
        ),
      ),
    ),
  );
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({required this.items, required this.forbidden});
  final List<String> items;
  final bool forbidden;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s5,
      vertical: AppSpacing.s2,
    ),
    child: Column(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Bullet(
                  child: Icon(
                    forbidden ? Icons.close_rounded : Icons.check_rounded,
                    size: 20,
                    color: forbidden ? AppColors.error : AppColors.success,
                  ),
                ),
                Expanded(child: Text(items[i], style: AppTypography.bodyLg)),
              ],
            ),
          ),
        ],
      ],
    ),
  );
}

class _TableCard extends StatelessWidget {
  const _TableCard({required this.rows});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final large = largeText(context);
    Widget row((String, String) r) {
      final name = Text(r.$1, style: weighted(AppTypography.bodyLg, 600));
      final value = Text(r.$2, style: AppTypography.bodyLg);
      return large
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [name, value],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(width: 88, child: name),
                Expanded(child: value),
              ],
            );
    }

    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s5,
        vertical: AppSpacing.s2,
      ),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.s3),
                child: row(rows[i]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Qur'on matni bo'laklari

/// "Baqara surasi, 201-oyat" / "Toha surasi, 25–28-oyatlar".
String verseLabel(List<VerseRef> refs) =>
    '${uzbekSurahNames[refs.first.surah - 1]} surasi, ${verseRange(refs)}';

/// "201-oyat" / "25–28-oyatlar".
String verseRange(List<VerseRef> refs) => refs.length == 1
    ? '${refs.first.verse}-oyat'
    : '${refs.first.verse}\u2013${refs.last.verse}-oyatlar';

class _VersePanel extends StatelessWidget {
  const _VersePanel({required this.label, required this.text});
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.s2),
        child: Text(label, style: weighted(AppTypography.body, 600)),
      ),
      ArabicPanel(text),
    ],
  );
}

/// Qur'on ma'lumoti kerak bo'lgan bo'lak: yuklanish va xato holati bilan.
class _QuranBlock extends StatefulWidget {
  const _QuranBlock({required this.builder});
  final Widget Function(QuranRepository repo) builder;

  @override
  State<_QuranBlock> createState() => _QuranBlockState();
}

class _QuranBlockState extends State<_QuranBlock> {
  late Future<QuranRepository> _repo = QuranRepository.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<QuranRepository>(
    future: _repo,
    builder: (context, snap) {
      if (snap.hasError) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const StatusBanner(
              kind: StatusKind.error,
              message:
                  "Qur'on matni ochilmadi. Qayta urinib ko'ring yoki "
                  "ilovani yopib, yangidan oching.",
            ),
            const SizedBox(height: AppSpacing.s3),
            OutlinedButton(
              onPressed: () => setState(() => _repo = QuranRepository.load()),
              child: const Text('Qayta urinish'),
            ),
          ],
        );
      }
      if (!snap.hasData) {
        return Semantics(
          label: 'Yuklanmoqda',
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.surfaceSunken,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
          ),
        );
      }
      return widget.builder(snap.data!);
    },
  );
}

// ---------------------------------------------------------------------------
// Yakun

class _FinishedView extends StatelessWidget {
  const _FinishedView({
    required this.guide,
    required this.progress,
    required this.onRestart,
    required this.onContinue,
    required this.onList,
  });
  final Guide guide;
  final GuideProgress progress;
  final VoidCallback onRestart;
  final VoidCallback onContinue;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context) {
    final done = progress.doneCount;
    final total = progress.total;
    final all = progress.complete;
    return Center(
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  child: SizedBox.square(
                    dimension: 176,
                    child: CustomPaint(
                      painter: _RosettePainter(
                        total: total,
                        filled: {
                          for (var i = 0; i < total; i++)
                            if (progress.isDone(i)) i,
                        },
                      ),
                      child: Center(
                        child: Container(
                          width: 72,
                          height: 72,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppColors.primaryGradient,
                            boxShadow: AppShadows.e2,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s5),
                Semantics(
                  header: true,
                  liveRegion: true,
                  child: Text(
                    all ? "Qo'llanma tugatildi" : "Oxirgi bo'lim tugatildi",
                    textAlign: TextAlign.center,
                    style: AppTypography.h2,
                  ),
                ),
                const SizedBox(height: AppSpacing.s2),
                Text(
                  all
                      ? "$total ta bo'limning hammasini ko'rib chiqdingiz. "
                            "Istalgan bo'limga ro'yxatdan qaytishingiz mumkin."
                      : "$total ta bo'limdan $done tasi tugatilgan, "
                            '${total - done} tasi qoldi.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(color: AppColors.ink500),
                ),
                const SizedBox(height: AppSpacing.s6),
                if (all) ...[
                  FilledButton(
                    onPressed: onList,
                    child: const Text(
                      "Ro'yxatga qaytish",
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  OutlinedButton(
                    onPressed: onRestart,
                    child: const Text(
                      'Boshidan boshlash',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ] else ...[
                  FilledButton(
                    onPressed: onContinue,
                    child: const Text(
                      'Davom ettirish',
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s3),
                  OutlinedButton(
                    onPressed: onList,
                    child: const Text(
                      "Ro'yxatga qaytish",
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sxema

/// Geometrik sxema: modul ikonkasi yulduz ichida, atrofida — har bir bo'lim
/// uchun bitta romb. Namoz holatini TASVIRLAMAYDI, faqat tartibni ko'rsatadi.
class GuideScheme extends StatelessWidget {
  const GuideScheme({
    super.key,
    required this.icon,
    required this.index,
    required this.total,
    required this.height,
  });
  final HidayatIconId icon;
  final int index;
  final int total;
  final double height;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(
            painter: StarLatticePainter(opacity: 0.07, cell: 52),
          ),
          // Markazda naqsh so'nadi — yulduz toza yuzada turadi.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                radius: 0.9,
                colors: [AppColors.surfaceSunken, Color(0x00E3EDE7)],
                stops: [0.55, 1],
              ),
            ),
          ),
          Center(
            child: SizedBox.square(
              dimension: height - AppSpacing.s5,
              child: CustomPaint(
                painter: _RosettePainter(
                  total: total,
                  filled: {for (var i = 0; i < index; i++) i},
                  current: index,
                ),
                child: Center(child: HidayatIcon(icon, size: height * 0.36)),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _RosettePainter extends CustomPainter {
  const _RosettePainter({
    required this.total,
    required this.filled,
    this.current,
  });
  final int total;
  final Set<int> filled;
  final int? current;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final ring = size.shortestSide / 2 - 9;
    final star = ring - 13;

    Path square(Offset at, double r, double rot) {
      final p = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final o = at + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? p.moveTo(o.dx, o.dy) : p.lineTo(o.dx, o.dy);
      }
      return p..close();
    }

    Paint line(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w
      ..color = color;

    // Ikki kvadrat -> sakkiz qirrali yulduz (xatam).
    final outer = Path.combine(
      PathOperation.union,
      square(c, star, 0),
      square(c, star, math.pi / 4),
    );
    canvas
      ..drawPath(outer, Paint()..color = AppColors.surface)
      ..drawPath(square(c, star - 8, 0), line(AppColors.goldHairline, 1))
      ..drawPath(
        square(c, star - 8, math.pi / 4),
        line(AppColors.goldHairline, 1),
      )
      ..drawPath(outer, line(AppColors.gold500, 1.3));

    for (var i = 0; i < total; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / total;
      final o = c + Offset(math.cos(a), math.sin(a)) * ring;
      final isCurrent = i == current;
      final d = square(o, isCurrent ? 8 : 4.5, 0);
      if (isCurrent) {
        canvas.drawPath(d, Paint()..color = AppColors.primary700);
      } else if (filled.contains(i)) {
        canvas.drawPath(d, Paint()..color = AppColors.gold500);
      } else {
        canvas
          ..drawPath(d, Paint()..color = AppColors.surface)
          ..drawPath(d, line(AppColors.ink400, 1.2));
      }
    }
  }

  @override
  bool shouldRepaint(_RosettePainter old) =>
      old.total != total ||
      old.current != current ||
      old.filled.length != filled.length;
}
