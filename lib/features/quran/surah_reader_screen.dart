import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../../core/data/quran_repository.dart';
import '../../core/data/quran_text.dart';
import '../../core/platform/device.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'mushaf_text.dart';
import 'quran_store.dart';
import 'quran_widgets.dart';
import 'reader_chrome.dart';
import 'reader_settings.dart';
import 'reader_settings_sheet.dart';
import 'surah_picker_sheet.dart';
import 'verse_actions.dart';

/// Sura o'qish ekrani. Berilgan oyatda ochiladi, o'qilgan joyni saqlaydi.
/// Panellar pastga aylantirganda yashirinadi, yuqoriga aylantirganda yoki
/// bosilganda qaytadi.
class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({
    super.key,
    required this.repo,
    required this.start,
    this.saveOnOpen = false,
  });

  final QuranRepository repo;
  final VerseRef start;

  /// `true` — ochilishning o'zi "oxirgi o'qilgan joy" bo'lib saqlanadi.
  /// Aks holda joy faqat aylantirilganda yoki boshqa suraga o'tilganda
  /// saqlanadi: duo manbasi yoki xatcho'pni ko'rish haqiqiy joyni o'chirmaydi.
  final bool saveOnOpen;

  /// O'qishga kirish: sokin paydo bo'lish va nozik kattalashish
  /// (design/04, 4-bo'lim).
  static Route<void> route({
    required QuranRepository repo,
    required VerseRef start,
    bool saveOnOpen = false,
  }) => PageRouteBuilder<void>(
    transitionDuration: AppMotion.slow,
    reverseTransitionDuration: AppMotion.fast,
    pageBuilder: (_, _, _) =>
        SurahReaderScreen(repo: repo, start: start, saveOnOpen: saveOnOpen),
    transitionsBuilder: (context, animation, _, child) {
      if (MediaQuery.disableAnimationsOf(context)) return child;
      final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.98, end: 1.0).animate(a),
          child: child,
        ),
      );
    },
  );

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final _store = QuranStore.instance;
  final _settings = ReaderSettings.instance;
  final _positions = ItemPositionsListener.create();
  final _controller = ItemScrollController();

  late int _surahNo = widget.start.surah;

  /// Joriy oyat. Ro'yxat qayta qurilganda (sozlama, burilish) shu yerdan davom.
  late final _verse = ValueNotifier<int>(_clampVerse(widget.start.verse));
  final _progress = ValueNotifier<double>(0);

  /// Sura sarlavhasi ko'rinib turibdimi (qayta qurilganda ham ko'rinsin).
  late bool _atTop = _verse.value == 1;

  /// Foydalanuvchi hali aylantirmagan bo'lsa, joriy oyat — aynan so'ralgani.
  bool _userScrolled = false;
  bool _chrome = true;
  late bool _awake;

  /// Qisqa vaqt ajratib ko'rsatiladigan oyat (o'tilgan yoki tanlangan).
  int? _highlight;
  Timer? _highlightTimer;
  Timer? _saveTimer;

  int _jump = 0;
  Object? _layoutKey;
  (int, double) _initial = (0, 0);
  bool _needsEndFix = false;
  List<({int first, int last})> _chunks = const [];
  final _chunkKeys = <int, GlobalKey<MushafChunkState>>{};
  double _height = 0;
  double _topInset = 0;

  Surah get _surah => widget.repo.surah(_surahNo);
  VerseRef get _ref => VerseRef(_surahNo, _verse.value);
  int _clampVerse(int v) => v.clamp(1, _surah.verseCount);

  @override
  void initState() {
    super.initState();
    _store.ensureLoaded().catchError((_) {});
    _positions.itemPositions.addListener(_onPositions);
    _settings
      ..addListener(_onSettings)
      ..ensureLoaded();
    _awake = _settings.keepAwake;
    if (_awake) Device.keepAwake(true);
    if (widget.saveOnOpen) _scheduleSave();
    if (!_atTop) _flash(_verse.value);
  }

  void _onSettings() {
    if (_awake != _settings.keepAwake) {
      _awake = _settings.keepAwake;
      Device.keepAwake(_awake);
    }
    setState(() {});
  }

  @override
  void dispose() {
    if (_saveTimer?.isActive ?? false) {
      // Daraxt qulflangan paytda tinglovchilarni uyg'otmaslik uchun keyinroq.
      final ref = _ref;
      scheduleMicrotask(() => _save(ref));
    }
    _saveTimer?.cancel();
    _highlightTimer?.cancel();
    _settings.removeListener(_onSettings);
    _positions.itemPositions.removeListener(_onPositions);
    if (_awake) Device.keepAwake(false);
    _verse.dispose();
    _progress.dispose();
    super.dispose();
  }

  // --- O'qilayotgan joy -------------------------------------------------

  Future<void> _save(VerseRef r) => _store.setLast(r).catchError((_) {});

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 600), () => _save(_ref));
  }

  void _flash(int verse) {
    _highlightTimer?.cancel();
    _highlight = verse;
    _highlightTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _highlight = null);
    });
  }

  int get _itemCount =>
      (_settings.mushaf ? _chunks.length : _surah.verseCount) + 2;

  /// Ro'yxat elementi va undagi [y] balandlikka mos oyat.
  int _verseOf(ItemPosition p, double y) {
    if (p.index == 0) return 1;
    if (p.index >= _itemCount - 1) return _surah.verseCount;
    if (!_settings.mushaf) return p.index;
    return _chunkKeys[p.index]?.currentState?.verseAtY(
          y - p.itemLeadingEdge * _height,
          current: _verse.value,
        ) ??
        _chunks[p.index - 1].first;
  }

  void _onPositions() {
    if (!mounted || _height == 0) return;
    final all = _positions.itemPositions.value.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    if (all.isEmpty) return;
    final end = _itemCount - 1;

    if (_needsEndFix) {
      _needsEndFix = false;
      if (_fixEnd(all, end)) return;
    }

    // Panel yashirilsa ham o'qish chizig'i joyida qoladi: aks holda birinchi
    // aylantirishdayoq joriy oyat bittaga orqaga siljib ketadi.
    final line = _topInset + AppSpacing.s5;
    final visible = all
        .where((p) => p.itemLeadingEdge < 1 && p.itemTrailingEdge > 0)
        .toList();
    if (visible.isEmpty) return;

    _progress.value = visible.last.index == end
        ? 1
        : _verseOf(visible.last, _height - 1) / _surah.verseCount;

    if (!_userScrolled) return;
    final top = visible.firstWhere(
      (p) => p.itemTrailingEdge * _height > line,
      orElse: () => visible.last,
    );
    _atTop = top.index == 0;
    final v = _verseOf(top, line);
    if (v != _verse.value) {
      _verse.value = v;
      _scheduleSave();
    }
  }

  /// Oxirgi oyatlar ochilganda pastda bo'sh joy qolsa, ro'yxat oxirigacha
  /// tortiladi; butun sura ekranga sig'sa — boshidan ko'rsatiladi.
  bool _fixEnd(List<ItemPosition> all, int end) {
    final last = all.last;
    if (last.index != end || last.itemTrailingEdge >= 0.999) return false;
    final shift = 1 - last.itemTrailingEdge;
    final first = all.first;
    if (first.index == 0 && first.itemLeadingEdge + shift >= 0) {
      if (first.itemLeadingEdge != 0) _controller.jumpTo(index: 0);
      return false;
    }
    _controller.jumpTo(index: end, alignment: last.itemLeadingEdge + shift);
    return true;
  }

  bool _onScroll(UserScrollNotification n) {
    if (n.direction == ScrollDirection.idle) return false;
    if (!_userScrolled) {
      _userScrolled = true;
      _scheduleSave();
    }
    _setChrome(
      n.direction == ScrollDirection.forward ||
          MediaQuery.accessibleNavigationOf(context),
    );
    return false;
  }

  void _setChrome(bool on) {
    if (on != _chrome) setState(() => _chrome = on);
  }

  // --- O'tishlar --------------------------------------------------------

  void _goTo(VerseRef r) {
    setState(() {
      _surahNo = r.surah;
      _verse.value = _clampVerse(r.verse);
      _atTop = r.verse == 1;
      _userScrolled = false;
      _chrome = true;
      _jump++;
      _highlight = null;
      if (!_atTop) _flash(_verse.value);
    });
    _scheduleSave();
  }

  void _goToSurah(int n) {
    if (n >= 1 && n <= 114) _goTo(VerseRef(n, 1));
  }

  Future<void> _pickSurah() async {
    final r = await showSurahPicker(context, widget.repo, _ref);
    if (r != null && mounted) _goTo(r);
  }

  Future<void> _openVerse(int verse) async {
    Feedback.forLongPress(context);
    _highlightTimer?.cancel();
    setState(() => _highlight = verse);
    await showVerseSheet(context, widget.repo, VerseRef(_surahNo, verse));
    if (mounted) setState(() => _highlight = null);
  }

  // --- Chizish ----------------------------------------------------------

  /// Ro'yxatni qayta boshlash kerak bo'lgan har bir narsa kalitda.
  Object _prepare(double width, double px) {
    final key = (
      _surahNo,
      _settings.mushaf,
      _settings.harakat,
      _settings.translit,
      px,
      width,
      _jump,
    );
    if (key == _layoutKey) return key;
    _layoutKey = key;
    _chunkKeys.clear();
    _chunks = _settings.mushaf ? mushafChunks(_surah.verses) : const [];
    _needsEndFix = true;
    final top = _topInset / _height;
    if (_atTop) {
      _initial = (0, 0);
    } else if (!_settings.mushaf) {
      _initial = (_verse.value, top);
    } else {
      final i = _chunks.indexWhere((c) => _verse.value <= c.last);
      final c = _chunks[i];
      final dy = MushafLayout(
        first: c.first,
        texts: _texts(c.first, c.last),
        style: ayahStyle(px, _settings.surface.ink),
        markerColor: _settings.surface.gold,
      ).topOf(_verse.value, width);
      _initial = (i + 1, top - dy / _height);
    }
    return key;
  }

  List<String> _texts(int first, int last) => [
    for (var v = first; v <= last; v++) _display(_surah.verses[v - 1]),
  ];

  String _display(String verse) =>
      _settings.harakat ? verse : withoutHarakat(verse);

  Color? _background(int verse) =>
      verse == _highlight || _store.isBookmarked(VerseRef(_surahNo, verse))
      ? _settings.surface.tint
      : null;

  @override
  Widget build(BuildContext context) {
    final surface = _settings.surface;
    // Scaffold tanasi ichida bu qiymat panel bilan birga o'zgaradi: shu yerda
    // olinadi.
    final inset = MediaQuery.viewPaddingOf(context);
    final screen = MediaQuery.sizeOf(context);
    final barHeight = math.max<double>(
      AppLayout.appBarHeight,
      MediaQuery.textScalerOf(context)
              .clamp(maxScaleFactor: barMaxScale)
              .scale(42) +
          AppSpacing.s2,
    );
    _topInset = inset.top + barHeight + ReaderProgressLine.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: surface.overlay,
      child: Scaffold(
        backgroundColor: surface.bg,
        extendBody: true,
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: ReaderBottomBar(
          surface: surface,
          visible: _chrome,
          prev: _surahNo > 1 ? widget.repo.surah(_surahNo - 1) : null,
          next: _surahNo < 114 ? widget.repo.surah(_surahNo + 1) : null,
          onPrev: () => _goToSurah(_surahNo - 1),
          onNext: () => _goToSurah(_surahNo + 1),
          onPick: _pickSurah,
        ),
        body: Stack(
          children: [
            Positioned.fill(
              child: !_settings.loaded
                  ? const SizedBox()
                  : LayoutBuilder(
                      builder: (context, c) {
                        _height = c.maxHeight;
                        final pad = screen.width < 360
                            ? AppSpacing.s4
                            : AppSpacing.s5;
                        final width =
                            math.min(
                              c.maxWidth - inset.left - inset.right,
                              AppLayout.readingMaxWidth,
                            ) -
                            pad * 2;
                        return _list(width, pad, screen.width, inset.bottom);
                      },
                    ),
            ),
            AnimatedPositioned(
              duration: motion(context, AppMotion.normal),
              curve: Curves.easeOutCubic,
              left: 0,
              right: 0,
              top: _chrome ? inset.top : inset.top - barHeight,
              child: ReaderTopBar(
                surface: surface,
                height: barHeight,
                visible: _chrome,
                progress: _progress,
                title: _titleArea(surface),
                bookmark: _bookmarkButton(surface),
                onSettings: () => showReaderSettings(context, widget.repo),
              ),
            ),
            // Holat paneli ostidan matn ko'rinmasin.
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: inset.top,
              child: ColoredBox(color: surface.bg),
            ),
          ],
        ),
      ),
    );
  }

  Widget _titleArea(ReadingSurface surface) => ValueListenableBuilder<int>(
    valueListenable: _verse,
    builder: (_, v, _) {
      final juz = widget.repo.juzOf(VerseRef(_surahNo, v));
      return Semantics(
        button: true,
        label: '${_surah.name}, $v-oyat, $juz-juz. Sura tanlash',
        onTap: _pickSurah,
        child: ExcludeSemantics(
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            onTap: _pickSurah,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s2,
                vertical: AppSpacing.s1,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _surah.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.h3.copyWith(color: surface.ink),
                  ),
                  Text(
                    '$v-oyat \u00B7 $juz-juz',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: surface.muted,
                      letterSpacing: 0,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _bookmarkButton(ReadingSurface surface) => ListenableBuilder(
    listenable: Listenable.merge([_verse, _store]),
    builder: (context, _) {
      final on = _store.isBookmarked(_ref);
      return IconButton(
        tooltip: on
            ? '${_verse.value}-oyatdan xatcho\'pni olib tashlash'
            : '${_verse.value}-oyatga xatcho\'p qo\'shish',
        icon: Icon(
          on ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: on ? surface.gold : surface.ink,
        ),
        onPressed: () => toggleBookmarkWithUndo(context, widget.repo, _ref),
      );
    },
  );

  Widget _list(
    double width,
    double pad,
    double screenWidth,
    double bottomInset,
  ) {
    final px = ayahPx(context, _settings.fontSizeFor(screenWidth), width);
    final key = _prepare(width, px);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      excludeFromSemantics: true,
      onTap: () => _setChrome(!_chrome),
      child: NotificationListener<UserScrollNotification>(
        onNotification: _onScroll,
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) => ScrollablePositionedList.builder(
            key: ValueKey(key),
            itemScrollController: _controller,
            itemPositionsListener: _positions,
            initialScrollIndex: _initial.$1,
            initialAlignment: _initial.$2,
            itemCount: _itemCount,
            itemBuilder: (context, i) => Align(
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: width + pad * 2,
                child: _item(i, px, pad, bottomInset),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i, double px, double pad, double bottomInset) {
    final surface = _settings.surface;
    final sides = EdgeInsets.symmetric(horizontal: pad);
    if (i == 0) {
      return Padding(
        padding: sides.copyWith(
          top: _topInset + AppSpacing.s5,
          bottom: AppSpacing.s2,
        ),
        child: Column(
          children: [
            SurahHeading(surah: _surah, surface: surface),
            // Fotihada basmala — 1-oyatning o'zi; Tavbada basmala yo'q.
            if (_surahNo != 1 && _surahNo != 9)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.s4),
                child: Text(
                  _display(widget.repo.verseText(const VerseRef(1, 1))),
                  key: const ValueKey('basmala'),
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.rtl,
                  textScaler: TextScaler.noScaling,
                  style: ayahStyle(px, surface.ink),
                ),
              ),
          ],
        ),
      );
    }
    if (i == _itemCount - 1) {
      final next = _surahNo < 114 ? widget.repo.surah(_surahNo + 1) : null;
      return Padding(
        padding: sides.copyWith(
          bottom: bottomInset + AppLayout.bottomNavHeight + AppSpacing.s4,
        ),
        child: SurahEnd(
          surface: surface,
          label: next == null ? 'Sura tanlash' : 'Keyingi sura: ${next.name}',
          onTap: next == null ? _pickSurah : () => _goToSurah(next.number),
        ),
      );
    }
    if (_settings.mushaf) {
      final c = _chunks[i - 1];
      return Padding(
        padding: sides,
        child: MushafChunk(
          key: _chunkKeys.putIfAbsent(i, GlobalKey.new),
          first: c.first,
          texts: _texts(c.first, c.last),
          style: ayahStyle(px, surface.ink),
          markerColor: surface.gold,
          background: _background,
          onVerse: _openVerse,
        ),
      );
    }
    return _AyahRow(
      verse: i,
      text: _display(_surah.verses[i - 1]),
      translit: _settings.translit
          ? widget.repo.verseTranslit(VerseRef(_surahNo, i))
          : null,
      px: px,
      pad: pad,
      surface: surface,
      marked: _store.isBookmarked(VerseRef(_surahNo, i)),
      highlighted: i == _highlight,
      last: i == _surah.verseCount,
      onMore: () => _openVerse(i),
    );
  }
}

/// Oyat rejimi: raqam, matn, nozik chiziq. Xatcho'p — fon + ikonka + yozuv.
class _AyahRow extends StatelessWidget {
  const _AyahRow({
    required this.verse,
    required this.text,
    required this.translit,
    required this.px,
    required this.pad,
    required this.surface,
    required this.marked,
    required this.highlighted,
    required this.last,
    required this.onMore,
  });

  final int verse;
  final String text;
  final String? translit;
  final double px;
  final double pad;
  final ReadingSurface surface;
  final bool marked;
  final bool highlighted;
  final bool last;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onLongPress: onMore,
    child: AnimatedContainer(
      duration: motion(context, AppMotion.normal),
      color: marked || highlighted
          ? surface.tint
          : surface.tint.withValues(alpha: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              pad,
              AppSpacing.s3,
              pad - AppSpacing.s3,
              0,
            ),
            child: Row(
              children: [
                NumberMedallion(
                  verse,
                  size: 40,
                  fill: surface.bg,
                  line: surface.line,
                  ink: surface.gold,
                  semanticLabel: '$verse-oyat',
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: !marked
                      ? const SizedBox()
                      : Row(
                          children: [
                            Icon(
                              Icons.bookmark_rounded,
                              size: 18,
                              color: surface.gold,
                            ),
                            const SizedBox(width: AppSpacing.s1),
                            Flexible(
                              child: Text(
                                'Xatcho\'p qo\'yilgan',
                                style: AppTypography.caption.copyWith(
                                  color: surface.gold,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
                IconButton(
                  tooltip: '$verse-oyat amallari',
                  icon: Icon(Icons.more_horiz_rounded, color: surface.muted),
                  onPressed: onMore,
                ),
              ],
            ),
          ),
          Padding(
            // Vaqf belgilari yozuv bilan birga ko'tariladi: bo'shliq ham o'sadi.
            padding: EdgeInsets.fromLTRB(
              pad,
              math.max(AppSpacing.s1, px * 0.35),
              pad,
              AppSpacing.s5,
            ),
            child: Text(
              text,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              textScaler: TextScaler.noScaling,
              style: ayahStyle(px, surface.ink),
            ),
          ),
          if (translit != null)
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 0, pad, AppSpacing.s5),
              child: Text(
                translit!,
                textAlign: TextAlign.left,
                style: AppTypography.body.copyWith(color: surface.ink),
              ),
            ),
          if (!last)
            Divider(
              height: 1,
              indent: pad,
              endIndent: pad,
              color: surface.hairline,
            ),
        ],
      ),
    ),
  );
}
