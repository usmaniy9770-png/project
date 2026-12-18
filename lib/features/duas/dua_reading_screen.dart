import 'package:material_ui/material_ui.dart';

import '../../core/data/app_prefs.dart';
import '../../core/data/quran_repository.dart';
import '../../core/data/quran_text.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/guide_ui.dart';
import '../quran/surah_reader_screen.dart';
import 'duas_data.dart';

/// Bitta duoni o'qish. Chap/o'ngga surib yoki pastki tugmalar bilan almashadi.
class DuaReadingScreen extends StatefulWidget {
  const DuaReadingScreen({
    super.key,
    required this.repo,
    required this.initialIndex,
  });
  final QuranRepository repo;
  final int initialIndex;

  static const fontSizes = <double>[26, 30, 34, 40];
  static const fontKey = 'dua.fontSize';

  @override
  State<DuaReadingScreen> createState() => _DuaReadingScreenState();
}

class _DuaReadingScreenState extends State<DuaReadingScreen> {
  late int _index = widget.initialIndex;
  late final _pages = PageController(initialPage: _index);
  double _font = DuaReadingScreen.fontSizes.first;

  @override
  void initState() {
    super.initState();
    AppPrefs.instance.then((p) {
      final f = p.getDouble(DuaReadingScreen.fontKey);
      if (mounted && DuaReadingScreen.fontSizes.contains(f)) {
        setState(() => _font = f!);
      }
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

  Future<void> _setFont(double v) async {
    setState(() => _font = v);
    (await AppPrefs.instance).setDouble(DuaReadingScreen.fontKey, v);
  }

  void _showFontSheet() => showAppSheet<void>(
    context,
    title: "Arabcha matn o'lchami",
    builder: (_) => StatefulBuilder(
      builder: (context, setSheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedChoice<double>(
            options: {
              for (final s in DuaReadingScreen.fontSizes)
                s: s.toStringAsFixed(0),
            },
            value: _font,
            onChanged: (v) {
              _setFont(v);
              setSheet(() {});
            },
          ),
          const SizedBox(height: AppSpacing.s5),
          const FieldLabel('Namuna'),
          const SizedBox(height: AppSpacing.s2),
          ArabicPanel(
            widget.repo.verseText(const VerseRef(1, 1)),
            fontSize: _font,
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final counter = '${_index + 1} / ${quranicDuas.length}';
    return Scaffold(
      appBar: HidayatAppBar(
        title: largeText(context) ? counter : 'Duo',
        actions: [
          IconButton(
            tooltip: "Arabcha matn o'lchami",
            icon: const Icon(Icons.format_size_rounded),
            onPressed: _showFontSheet,
          ),
          const SizedBox(width: AppSpacing.s1),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: quranicDuas.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) =>
            _DuaPage(repo: widget.repo, dua: quranicDuas[i], fontSize: _font),
      ),
      bottomNavigationBar: StepNavBar(
        counter: counter,
        onPrevious: _index == 0 ? null : () => _go(_index - 1),
        onNext: _index == quranicDuas.length - 1 ? null : () => _go(_index + 1),
      ),
    );
  }
}

class _DuaPage extends StatelessWidget {
  const _DuaPage({
    required this.repo,
    required this.dua,
    required this.fontSize,
  });
  final QuranRepository repo;
  final QuranicDua dua;
  final double fontSize;

  /// Oyat "Rabbana"/"Robbi" bilan boshlanmasa, unda duodan boshqa so'zlar ham
  /// bor. Qur'on matni qirqilmaydi, shuning uchun bu ochiq aytiladi.
  bool get _hasContext =>
      !withoutHarakat(repo.verseText(dua.refs.first))
          .startsWith('\u0631\u0628');

  /// Nusxalash uchun: matn va manbasi.
  String get _shareText =>
      '${dua.refs.map(repo.verseText).join(' ')}\n'
      "${verseLabel(dua.refs)}${_hasContext ? " (oyat to'liq)" : ''}";

  /// Bir nechta oyat bo'lsa, oralarida oyat raqami ko'rinadi.
  String get _displayText => dua.refs.length == 1
      ? repo.verseText(dua.refs.first)
      : [
          for (final r in dua.refs)
            '${repo.verseText(r)} \uFD3F${arabicDigits(r.verse)}\uFD3E',
        ].join(' ');

  @override
  Widget build(BuildContext context) {
    final gutter = gutterOf(context);
    final large = largeText(context);
    final copy = OutlinedButton.icon(
      onPressed: () => copyWithToast(context, _shareText),
      icon: const Icon(Icons.content_copy_rounded, size: 20),
      label: const Text('Nusxalash'),
    );
    final share = OutlinedButton.icon(
      onPressed: () => shareOrCopy(context, _shareText),
      icon: const Icon(Icons.share_rounded, size: 20),
      label: const Text('Ulashish'),
    );

    return ContentBox(
      maxWidth: AppLayout.readingMaxWidth,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.s6,
          gutter,
          AppSpacing.s8,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(
                dua.title,
                style: large
                    ? weighted(AppTypography.h2, 700)
                    : AppTypography.h1,
              ),
            ),
            const SizedBox(height: AppSpacing.s1),
            Text(dua.situation, style: AppTypography.bodySm),
            const SizedBox(height: AppSpacing.s5),
            ArabicPanel(_displayText, fontSize: fontSize),
            if (_hasContext) ...[
              const SizedBox(height: AppSpacing.s3),
              Text(
                "Oyat to'liq keltirilgan: matnda duodan tashqari so'zlar ham "
                'bor.',
                style: AppTypography.bodySm,
              ),
            ],
            const SizedBox(height: AppSpacing.s4),
            LinkRow(
              label: 'Manba',
              text: verseLabel(dua.refs),
              action: "Qur'onda ochish",
              onTap: () => Navigator.of(context).push(
                appRoute<void>(
                  (_) => SurahReaderScreen(repo: repo, start: dua.refs.first),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.s4),
            if (large) ...[
              copy,
              const SizedBox(height: AppSpacing.s3),
              share,
            ] else
              Row(
                children: [
                  Expanded(child: copy),
                  const SizedBox(width: AppSpacing.s3),
                  Expanded(child: share),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
