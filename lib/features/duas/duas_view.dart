import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/data/surah_names.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/guide_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/status_banner.dart';
import 'dua_reading_screen.dart';
import 'duas_data.dart';

export 'duas_data.dart';

/// Qidiruvga mos duolarning o'rni: nomi, tavsifi, sura nomi yoki "2:201".
List<int> searchDuas(String query) {
  final q = foldSearch(query);
  return [
    for (var i = 0; i < quranicDuas.length; i++)
      if (q.isEmpty ||
          foldSearch(quranicDuas[i].title).contains(q) ||
          foldSearch(quranicDuas[i].situation).contains(q) ||
          foldSearch(verseLabel(quranicDuas[i].refs)).contains(q) ||
          quranicDuas[i].refs.any((r) => r.key == q))
        i,
  ];
}

/// 08 — Duolar: Qur'ondagi duolar, sura bo'yicha guruhlangan.
class DuasView extends StatefulWidget {
  const DuasView({super.key, this.load = QuranRepository.load});

  /// Matn manbasi (testda xato holatini tekshirish uchun almashtiriladi).
  final Future<QuranRepository> Function() load;

  @override
  State<DuasView> createState() => _DuasViewState();
}

class _DuasViewState extends State<DuasView> {
  late Future<QuranRepository> _repo = widget.load();
  final _query = TextEditingController();
  bool _searching = false;

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _setSearching(bool on) {
    if (!on) _query.clear();
    setState(() => _searching = on);
  }

  void _open(QuranRepository repo, int i) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      appRoute<void>((_) => DuaReadingScreen(repo: repo, initialIndex: i)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SearchBackScope(
      searching: _searching,
      onClose: () => _setSearching(false),
      child: Scaffold(
        appBar: SearchableAppBar(
          title: 'Duolar',
          searchLabel: 'Duo qidirish',
          hint: 'Duo yoki sura nomi',
          controller: _query,
          searching: _searching,
          onSearching: _setSearching,
        ),
        body: FutureBuilder<QuranRepository>(
          future: _repo,
          builder: (context, snap) {
            if (snap.hasError) {
              return StateView(
                icon: HidayatIconId.dua,
                title: 'Duolar matni ochilmadi',
                message:
                    "Qayta urinib ko'ring. Yordam bermasa, ilovani yopib, "
                    'yangidan oching.',
                primaryLabel: 'Qayta urinish',
                onPrimary: () => setState(() => _repo = widget.load()),
              );
            }
            if (!snap.hasData) return const SkeletonList();
            return ValueListenableBuilder(
              valueListenable: _query,
              builder: (context, value, _) {
                final q = value.text.trim();
                final found = searchDuas(q);
                if (found.isEmpty) {
                  return StateView(
                    icon: HidayatIconId.dua,
                    title: 'Duo topilmadi',
                    message:
                        "«$q» bo'yicha hech narsa yo'q. Boshqa so'z yoki "
                        "sura nomini yozib ko'ring.",
                    primaryLabel: 'Tozalash',
                    onPrimary: _query.clear,
                  );
                }
                return _DuaList(
                  repo: snap.data!,
                  indexes: found,
                  filtered: q.isNotEmpty,
                  onTap: (i) => _open(snap.data!, i),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _DuaList extends StatelessWidget {
  const _DuaList({
    required this.repo,
    required this.indexes,
    required this.filtered,
    required this.onTap,
  });
  final QuranRepository repo;
  final List<int> indexes;
  final bool filtered;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final gutter = gutterOf(context);
    final groups = <int, List<int>>{};
    for (final i in indexes) {
      (groups[quranicDuas[i].refs.first.surah] ??= []).add(i);
    }
    final cards = [
      for (final g in groups.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.s4),
          child: _SurahGroup(
            surah: repo.surah(g.key),
            indexes: g.value,
            onTap: onTap,
          ),
        ),
    ];
    final wide = MediaQuery.sizeOf(context).width >= 600 && cards.length > 1;
    final half = (cards.length / 2).ceil();

    return ContentBox(
      maxWidth: wide ? 960 : AppLayout.readingMaxWidth,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          gutter,
          AppSpacing.s5,
          gutter,
          AppSpacing.s4,
        ),
        children: [
          if (filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.s4),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  '${indexes.length} ta duo topildi',
                  style: AppTypography.bodySm,
                ),
              ),
            )
          else ...[
            _Intro(duas: indexes.length, surahs: groups.length),
            const SizedBox(height: AppSpacing.s4),
            const StatusBanner(
              kind: StatusKind.warning,
              message:
                  "Bu bo'limda faqat Qur'ondagi duolar. Hadisdagi duolar "
                  "manba tasdiqlangach qo'shiladi.",
            ),
            const SizedBox(height: AppSpacing.s5),
          ],
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Column(children: cards.sublist(0, half))),
                const SizedBox(width: AppSpacing.s4),
                Expanded(child: Column(children: cards.sublist(half))),
              ],
            )
          else
            ...cards,
        ],
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.duas, required this.surahs});
  final int duas;
  final int surahs;

  @override
  Widget build(BuildContext context) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text("Qur'ondagi duolar", style: AppTypography.h2),
        ),
        const SizedBox(height: AppSpacing.s1),
        Text('$duas ta duo · $surahs ta suradan', style: AppTypography.bodySm),
      ],
    );
    return largeText(context)
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const HidayatIcon(HidayatIconId.dua, size: 56),
              const SizedBox(height: AppSpacing.s3),
              text,
            ],
          )
        : Row(
            children: [
              const HidayatIcon(HidayatIconId.dua, size: 64),
              const SizedBox(width: AppSpacing.s4),
              Expanded(child: text),
            ],
          );
  }
}

/// Bitta sura: sarlavha (nomi, arabcha nomi) va undagi duolar.
class _SurahGroup extends StatelessWidget {
  const _SurahGroup({
    required this.surah,
    required this.indexes,
    required this.onTap,
  });
  final Surah surah;
  final List<int> indexes;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: AppColors.primary50,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s4,
            vertical: AppSpacing.s1,
          ),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.s3,
            children: [
              Semantics(
                header: true,
                child: Text(
                  '${uzbekSurahNames[surah.number - 1]} surasi',
                  style: weighted(
                    AppTypography.bodySm,
                    600,
                  ).copyWith(color: AppColors.primary800),
                ),
              ),
              ExcludeSemantics(
                child: Text(
                  surah.arabicName,
                  locale: const Locale('ar'),
                  textDirection: TextDirection.rtl,
                  style: AppTypography.arLabel.copyWith(
                    color: AppColors.primary800,
                  ),
                ),
              ),
            ],
          ),
        ),
        for (final (k, i) in indexes.indexed) ...[
          if (k > 0)
            const Divider(indent: AppSpacing.s4, endIndent: AppSpacing.s4),
          _DuaRow(dua: quranicDuas[i], onTap: () => onTap(i)),
        ],
      ],
    ),
  );
}

class _DuaRow extends StatelessWidget {
  const _DuaRow({required this.dua, required this.onTap});
  final QuranicDua dua;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${dua.title}. ${dua.situation}. ${verseLabel(dua.refs)}',
    onTap: onTap,
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.s4,
            AppSpacing.s3,
            AppSpacing.s3,
            AppSpacing.s3,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dua.title, style: weighted(AppTypography.body, 600)),
                    const SizedBox(height: 2),
                    Text(dua.situation, style: AppTypography.bodySm),
                    const SizedBox(height: AppSpacing.s1),
                    Text(
                      verseRange(dua.refs),
                      style: weighted(
                        AppTypography.bodySm,
                        600,
                      ).copyWith(color: AppColors.gold700),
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
  );
}
