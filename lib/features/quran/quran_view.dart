import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import 'quran_search.dart';
import 'quran_store.dart';
import 'quran_widgets.dart';
import 'reader_settings.dart';
import 'surah_picker_sheet.dart';
import 'surah_reader_screen.dart';
import 'verse_actions.dart';

/// 07 — Qur'on: sura / juz / xatcho'plar, oxirgi o'qilgan joy. Internetsiz.
/// To'liq ekran: o'z Scaffold va app bar'i bilan.
class QuranView extends StatefulWidget {
  const QuranView({super.key, this.loader = QuranRepository.load});

  /// Testlar yuklanish xatosini tekshirishi uchun almashtiriladi.
  final Future<QuranRepository> Function() loader;

  @override
  State<QuranView> createState() => _QuranViewState();
}

class _QuranViewState extends State<QuranView>
    with SingleTickerProviderStateMixin {
  final _store = QuranStore.instance;
  late final _tabs = TabController(length: 3, vsync: this);
  final _query = TextEditingController();
  late Future<QuranRepository> _repo = _load();
  bool _searching = false;
  bool _storeFailed = false;

  @override
  void initState() {
    super.initState();
    _loadStore();
    ReaderSettings.instance.ensureLoaded();
  }

  Future<void> _loadStore() async {
    try {
      await _store.ensureLoaded();
      if (mounted && _storeFailed) setState(() => _storeFailed = false);
    } catch (_) {
      if (mounted) setState(() => _storeFailed = true);
    }
  }

  /// To'liq bo'lmagan matn ham xato hisoblanadi: qisman matn ko'rsatilmaydi.
  Future<QuranRepository> _load() async {
    final r = await widget.loader();
    if (r.surahs.length != 114 ||
        r.totalVerses != 6236 ||
        r.juzStarts.length != 30) {
      throw const FormatException('Qur\'on matni to\'liq emas');
    }
    return r;
  }

  void _retry() => setState(() {
    _repo = _load();
  });

  @override
  void dispose() {
    _tabs.dispose();
    _query.dispose();
    super.dispose();
  }

  void _open(QuranRepository repo, VerseRef ref, {bool reading = false}) =>
      Navigator.of(context).push(
        SurahReaderScreen.route(repo: repo, start: ref, saveOnOpen: reading),
      );

  void _setSearching(bool on) => setState(() {
    _searching = on;
    _query.clear();
  });

  PreferredSizeWidget _searchBar() => HidayatAppBar(
    leading: IconButton(
      tooltip: 'Qidiruvni yopish',
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => _setSearching(false),
    ),
    titleWidget: Padding(
      padding: const EdgeInsets.only(right: AppSpacing.s4),
      child: TextField(
        controller: _query,
        autofocus: true,
        onChanged: (_) => setState(() {}),
        textInputAction: TextInputAction.search,
        style: AppTypography.body,
        decoration: InputDecoration(
          hintText: 'Sura nomi yoki raqami',
          hintStyle: AppTypography.body.copyWith(color: AppColors.ink500),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s3,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            borderSide: const BorderSide(color: AppColors.goldLight, width: 2),
          ),
          suffixIcon: _query.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Tozalash',
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.ink700,
                  ),
                  onPressed: () => setState(_query.clear),
                ),
        ),
      ),
    ),
  );

  PreferredSizeWidget _mainBar(QuranRepository? repo) {
    final scaler = MediaQuery.textScalerOf(context);
    const labels = ['Suralar', 'Juzlar', 'Xatcho\'plar'];
    // Eng uzun yozuv (tanlanganda qalinroq) ustunga sig'masa tablar suriladi.
    final longest = TextPainter(
      text: TextSpan(
        text: labels.last,
        style: semi(AppTypography.body, AppColors.primary700),
      ),
      textScaler: scaler,
      textDirection: TextDirection.ltr,
    )..layout();
    final wide =
        longest.width + 2 * AppSpacing.s1 >
        MediaQuery.sizeOf(context).width / 3;
    longest.dispose();
    Tab tab(String t) => Tab(
      height: (scaler.scale(24) + AppSpacing.s4).clamp(48, 80),
      child: Text(t, maxLines: 1, softWrap: false),
    );
    return HidayatAppBar(
      title: 'Qur\'on',
      actions: [
        IconButton(
          tooltip: 'Sura qidirish',
          icon: const Icon(Icons.search_rounded),
          onPressed: repo == null ? null : () => _setSearching(true),
        ),
        IconButton(
          tooltip: 'Xatcho\'plar',
          icon: const Icon(Icons.bookmarks_outlined),
          onPressed: () => _tabs.animateTo(2),
        ),
        const SizedBox(width: AppSpacing.s1),
      ],
      bottom: TabBar(
        controller: _tabs,
        isScrollable: wide,
        tabAlignment: wide ? TabAlignment.start : null,
        indicatorWeight: 3,
        labelPadding: EdgeInsets.symmetric(
          horizontal: wide ? AppSpacing.s4 : AppSpacing.s1,
        ),
        tabs: [for (final l in labels) tab(l)],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<QuranRepository>(
    future: _repo,
    builder: (context, snap) {
      final busy = snap.connectionState != ConnectionState.done;
      final repo = busy ? null : snap.data;
      return PopScope(
        // Yashirin tabda (IndexedStack) orqaga tugmasini ushlab qolmaydi.
        canPop: !_searching || !Visibility.of(context),
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _setSearching(false);
        },
        child: Scaffold(
          appBar: _searching ? _searchBar() : _mainBar(repo),
          body: repo != null
              ? _body(repo)
              : busy
              ? const ContentBox(child: SkeletonList(rows: 10))
              : _error(),
        ),
      );
    },
  );

  Widget _error() => StateView(
    icon: HidayatIconId.quran,
    title: 'Qur\'on matnini yuklab bo\'lmadi',
    message:
        'Matn to\'liq ochilmagani uchun hech qanday qismi '
        'ko\'rsatilmadi. Qayta urining. Yordam bermasa, ilovani yopib '
        'qayta oching.',
    primaryLabel: 'Qayta urinish',
    onPrimary: _retry,
  );

  Widget _body(QuranRepository repo) {
    // Surani ro'yxatdan ochish o'qishni boshlash hisoblanadi; xatcho'p yoki
    // juzga qarab qo'yish esa oxirgi o'qilgan joyni o'zgartirmaydi.
    void open(VerseRef r) => _open(repo, r);
    void read(VerseRef r) => _open(repo, r, reading: true);
    if (_searching) {
      final items = searchSurahs(repo.surahs, _query.text);
      return items.isEmpty
          ? StateView(
              icon: HidayatIconId.quran,
              title: 'Sura topilmadi',
              message: surahNotFoundText(_query.text),
              primaryLabel: 'Tozalash',
              onPrimary: () => setState(_query.clear),
            )
          : _SurahList(items: items, onOpen: read);
    }
    return TabBarView(
      controller: _tabs,
      children: [
        _SurahList(
          key: const PageStorageKey('suralar'),
          items: repo.surahs,
          header: ListenableBuilder(
            listenable: _store,
            builder: (_, _) {
              final last = _store.last;
              if (last == null || !_exists(repo, last)) {
                return const SizedBox(height: AppSpacing.s3);
              }
              return _ContinueCard(
                repo: repo,
                last: last,
                onTap: () => open(last),
              );
            },
          ),
          onOpen: read,
        ),
        _JuzList(key: const PageStorageKey('juzlar'), repo: repo, onOpen: open),
        _storeFailed
            ? StateView(
                icon: HidayatIconId.quran,
                title: 'Xatcho\'plarni o\'qib bo\'lmadi',
                message:
                    'Xotiradagi ro\'yxat ochilmadi. Qayta urining yoki '
                    'suralar ro\'yxatiga qayting.',
                primaryLabel: 'Qayta urinish',
                onPrimary: _loadStore,
                secondaryLabel: 'Suralarni ko\'rish',
                onSecondary: () => _tabs.animateTo(0),
              )
            : _Bookmarks(repo: repo, store: _store, onOpen: open),
      ],
    );
  }
}

bool _exists(QuranRepository repo, VerseRef r) =>
    r.verse <= repo.surah(r.surah).verseCount;

/// Keng ekranda ro'yxat markazda, sahifa foni chetlarda qoladi.
class _ListFrame extends StatelessWidget {
  const _ListFrame({required this.slivers});
  final List<Widget> slivers;

  @override
  Widget build(BuildContext context) => ContentBox(
    child: Scrollbar(
      child: CustomScrollView(
        primary: false,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          ...slivers,
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s6)),
        ],
      ),
    ),
  );
}

class _SurahList extends StatelessWidget {
  const _SurahList({
    super.key,
    required this.items,
    required this.onOpen,
    this.header,
  });
  final List<Surah> items;
  final Widget? header;
  final ValueChanged<VerseRef> onOpen;

  @override
  Widget build(BuildContext context) => _ListFrame(
    slivers: [
      if (header != null) SliverToBoxAdapter(child: header),
      SliverList.separated(
        itemCount: items.length,
        separatorBuilder: (_, _) => const RowDivider(),
        itemBuilder: (_, i) => QuranListRow.surah(
          items[i],
          onTap: () => onOpen(VerseRef(items[i].number, 1)),
        ),
      ),
    ],
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({
    required this.repo,
    required this.last,
    required this.onTap,
  });
  final QuranRepository repo;
  final VerseRef last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = repo.surah(last.surah);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: AppCard(
        onTap: onTap,
        shadow: AppShadows.e2,
        border: Border.all(color: AppColors.goldHairline),
        semanticLabel: 'Davom ettirish: ${verseTitle(repo, last)}',
        child: Row(
          children: [
            const HidayatIcon(HidayatIconId.quran, size: 52),
            const SizedBox(width: AppSpacing.s4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Davom ettirish',
                    style: semi(AppTypography.bodySm, AppColors.primary700),
                  ),
                  Text(verseTitle(repo, last), style: AppTypography.h3),
                  const SizedBox(height: AppSpacing.s2),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      value: last.verse / s.verseCount,
                      minHeight: 4,
                      backgroundColor: AppColors.surfaceSunken,
                      color: AppColors.primary700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.s3),
            const Icon(Icons.chevron_right_rounded, color: AppColors.ink500),
          ],
        ),
      ),
    );
  }
}

class _JuzList extends StatelessWidget {
  const _JuzList({super.key, required this.repo, required this.onOpen});
  final QuranRepository repo;
  final ValueChanged<VerseRef> onOpen;

  @override
  Widget build(BuildContext context) => _ListFrame(
    slivers: [
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s3)),
      SliverList.separated(
        itemCount: repo.juzStarts.length,
        separatorBuilder: (_, _) => const RowDivider(),
        itemBuilder: (_, i) {
          final start = repo.juzStart(i + 1);
          return QuranListRow(
            number: i + 1,
            title: '${i + 1}-juz',
            subtitle: '${verseTitle(repo, start)}dan',
            arabic: repo.surah(start.surah).arabicName,
            onTap: () => onOpen(start),
          );
        },
      ),
    ],
  );
}

class _Bookmarks extends StatelessWidget {
  const _Bookmarks({
    required this.repo,
    required this.store,
    required this.onOpen,
  });
  final QuranRepository repo;
  final QuranStore store;
  final ValueChanged<VerseRef> onOpen;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final marks = store.marks.where((m) => _exists(repo, m.ref)).toList();
      if (marks.isEmpty) {
        return StateView(
          icon: HidayatIconId.quran,
          title: 'Xatcho\'plar yo\'q',
          message:
              'Oyatni uzoq bosib, "Xatcho\'p qo\'shish" ni tanlang. '
              'Xatcho\'plar shu yerda saqlanadi.',
          primaryLabel: 'Qur\'onni ochish',
          onPrimary: () => onOpen(store.last ?? const VerseRef(1, 1)),
        );
      }
      return _ListFrame(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.s3)),
          SliverList.separated(
            itemCount: marks.length,
            separatorBuilder: (_, _) => const ColoredBox(
              color: AppColors.surface,
              child: Divider(indent: AppSpacing.s4),
            ),
            itemBuilder: (_, i) => _BookmarkRow(
              key: ValueKey(marks[i].ref.key),
              repo: repo,
              mark: marks[i],
              onOpen: () => onOpen(marks[i].ref),
            ),
          ),
        ],
      );
    },
  );
}

class _BookmarkRow extends StatelessWidget {
  const _BookmarkRow({
    super.key,
    required this.repo,
    required this.mark,
    required this.onOpen,
  });
  final QuranRepository repo;
  final QuranBookmark mark;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final at = mark.savedAt;
    return Dismissible(
      key: ValueKey('d${mark.ref.key}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: AppColors.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.delete_outline_rounded, color: Colors.white),
            Text('O\'chirish', style: semi(AppTypography.bodySm, Colors.white)),
          ],
        ),
      ),
      onDismissed: (_) => removeBookmarkWithUndo(context, repo, mark.ref),
      child: Material(
        color: AppColors.surface,
        child: InkWell(
          onTap: onOpen,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.s4,
              AppSpacing.s2,
              AppSpacing.s1,
              AppSpacing.s3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.bookmark_rounded,
                      size: 24,
                      color: AppColors.gold700,
                    ),
                    const SizedBox(width: AppSpacing.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            verseTitle(repo, mark.ref),
                            style: semi(AppTypography.body),
                          ),
                          if (at != null)
                            Text(
                              '${gregorianLong(at)} da saqlangan',
                              style: AppTypography.bodySm,
                            ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Xatcho\'pni o\'chirish',
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.ink500,
                      ),
                      onPressed: () =>
                          removeBookmarkWithUndo(context, repo, mark.ref),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s3),
                  child: Text(
                    repo.verseText(mark.ref),
                    locale: const Locale('ar'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textDirection: TextDirection.rtl,
                    style: AppTypography.arInline.copyWith(
                      color: AppColors.ink700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
