import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/guide_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/status_banner.dart';
import 'asmaul_husna_data.dart';
import 'asmaul_husna_detail_screen.dart';

/// Qidiruvga mos ismlarning ro'yxatdagi o'rni (0 dan). Yozilishi, ma'nosi yoki
/// raqami bo'yicha; tutuq belgisi va chiziqcha farq qilmaydi.
List<int> searchNames(String query) {
  final q = foldSearch(query);
  final joined = q.replaceAll(' ', '');
  return [
    for (var i = 0; i < asmaulHusna.length; i++)
      if (q.isEmpty ||
          '${i + 1}' == q ||
          foldSearch(asmaulHusna[i].translit)
              .replaceAll(' ', '')
              .contains(joined) ||
          foldSearch(asmaulHusna[i].meaning).contains(q) ||
          asmaulHusna[i].arabic.contains(q))
        i,
  ];
}

/// 06 — Asmaul Husna: 99 ism ro'yxati, qidiruv bilan.
class AsmaulHusnaView extends StatefulWidget {
  const AsmaulHusnaView({super.key});

  @override
  State<AsmaulHusnaView> createState() => _AsmaulHusnaViewState();
}

class _AsmaulHusnaViewState extends State<AsmaulHusnaView> {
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

  void _open(int i) {
    FocusScope.of(context).unfocus();
    Navigator.of(context)
        .push(appRoute<void>((_) => AsmaulHusnaDetailScreen(initialIndex: i)));
  }

  @override
  Widget build(BuildContext context) {
    return SearchBackScope(
      searching: _searching,
      onClose: () => _setSearching(false),
      child: Scaffold(
        appBar: SearchableAppBar(
          title: 'Asmaul Husna',
          searchLabel: 'Ism qidirish',
          hint: "Ism, ma'no yoki raqam",
          controller: _query,
          searching: _searching,
          onSearching: _setSearching,
        ),
        body: ValueListenableBuilder(
          valueListenable: _query,
          builder: (context, value, _) {
            final q = value.text.trim();
            final found = searchNames(q);
            if (found.isEmpty) {
              return StateView(
                icon: HidayatIconId.asmaHusna,
                title: 'Ism topilmadi',
                message:
                    "«$q» bo'yicha hech narsa yo'q. Yozilishini "
                    "tekshiring yoki 1 dan 99 gacha raqam kiriting.",
                primaryLabel: 'Tozalash',
                onPrimary: _query.clear,
              );
            }
            return _NameList(
              indexes: found,
              filtered: q.isNotEmpty,
              onTap: _open,
            );
          },
        ),
      ),
    );
  }
}

class _NameList extends StatelessWidget {
  const _NameList({
    required this.indexes,
    required this.filtered,
    required this.onTap,
  });
  final List<int> indexes;
  final bool filtered;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = gutterOf(context);
    // Keng ekranda ikki ustun (design/08, 06-modul).
    final columns = width >= 600 && !largeText(context) ? 2 : 1;
    final rows = (indexes.length / columns).ceil();

    Widget cell(int k) => k < indexes.length
        ? _NameRow(index: indexes[k], onTap: () => onTap(indexes[k]))
        : const SizedBox();

    return ContentBox(
      maxWidth: columns == 2 ? 960 : AppLayout.contentMaxWidth,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AppSpacing.s4,
              gutter,
              AppSpacing.s4,
            ),
            sliver: SliverList.list(
              children: [
                if (!filtered)
                  const StatusBanner(
                    kind: StatusKind.warning,
                    message:
                        "Ro'yxat va ma'nolar hali tasdiqlanmagan. "
                        "Ulamo ko'rigi kutilmoqda.",
                  )
                else
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '${indexes.length} ta ism topildi',
                      style: AppTypography.bodySm,
                    ),
                  ),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AppSpacing.s8),
            sliver: DecoratedSliver(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                boxShadow: AppShadows.e1,
              ),
              sliver: SliverList.separated(
                itemCount: rows,
                separatorBuilder: (_, _) => const Divider(
                  indent: AppSpacing.s4,
                  endIndent: AppSpacing.s4,
                ),
                itemBuilder: (_, r) => columns == 1
                    ? cell(r)
                    : IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: cell(r * 2)),
                            const VerticalDivider(width: 1),
                            Expanded(child: cell(r * 2 + 1)),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NameRow extends StatelessWidget {
  const _NameRow({required this.index, required this.onTap});
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = asmaulHusna[index];
    final large = largeText(context);

    final latin = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(name.translit, style: weighted(AppTypography.body, 600)),
        const SizedBox(height: 2),
        Text(name.meaning, style: AppTypography.bodySm),
      ],
    );
    final arabic = Text(
      name.arabic,
      locale: const Locale('ar'),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
      style: AppTypography.kufi(28, color: AppColors.primary800),
    );

    return Semantics(
      button: true,
      label: '${index + 1}. ${name.translit}. ${name.meaning}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 80),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.s4,
                AppSpacing.s2,
                AppSpacing.s2,
                AppSpacing.s2,
              ),
              child: Row(
                children: [
                  NumberBadge(index + 1),
                  const SizedBox(width: AppSpacing.s3),
                  if (large)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [arabic, latin],
                      ),
                    )
                  else ...[
                    Expanded(flex: 5, child: latin),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(flex: 4, child: arabic),
                  ],
                  const SizedBox(width: AppSpacing.s1),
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
    );
  }
}

/// Oltin hoshiyali dumaloq raqam.
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.number, {super.key});
  final int number;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.readingSepiaBg,
      border: Border.all(color: AppColors.gold500, width: 1.2),
    ),
    child: Text(
      '$number',
      style: weighted(AppTypography.bodySm, 600).copyWith(
        height: 1,
        color: AppColors.readingSepiaGold,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}
