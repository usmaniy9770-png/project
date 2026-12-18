import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'quran_search.dart';
import 'quran_widgets.dart';

/// Sura tanlash oynasi. Tanlangan joyni qaytaradi (1-oyat — sura boshi).
Future<VerseRef?> showSurahPicker(
  BuildContext context,
  QuranRepository repo,
  VerseRef current,
) => showAppSheet<VerseRef>(
  context,
  title: 'Sura tanlash',
  scrollable: false,
  builder: (_) => _Picker(repo: repo, current: current),
);

class _Picker extends StatefulWidget {
  const _Picker({required this.repo, required this.current});
  final QuranRepository repo;
  final VerseRef current;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  final _query = TextEditingController();
  final _verse = TextEditingController();
  String? _verseError;

  Surah get _surah => widget.repo.surah(widget.current.surah);

  @override
  void dispose() {
    _query.dispose();
    _verse.dispose();
    super.dispose();
  }

  void _goToVerse() {
    final v = int.tryParse(_verse.text);
    if (v == null || v < 1 || v > _surah.verseCount) {
      setState(
        () => _verseError = '1 dan ${_surah.verseCount} gacha raqam kiriting',
      );
      return;
    }
    Navigator.pop(context, VerseRef(_surah.number, v));
  }

  @override
  Widget build(BuildContext context) {
    final items = searchSurahs(widget.repo.surahs, _query.text);
    final searching = _query.text.trim().isNotEmpty;
    return Material(
      color: AppColors.surface,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          PinnedHeaderSliver(
            child: ColoredBox(
              color: AppColors.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s5,
                  AppSpacing.s1,
                  AppSpacing.s5,
                  AppSpacing.s3,
                ),
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  style: AppTypography.body,
                  decoration: InputDecoration(
                    labelText: 'Sura nomi yoki raqami',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: !searching
                        ? null
                        : IconButton(
                            tooltip: 'Tozalash',
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(_query.clear),
                          ),
                  ),
                ),
              ),
            ),
          ),
          if (!searching) SliverToBoxAdapter(child: _verseJump()),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: SurahNotFound(
                query: _query.text,
                onClear: () => setState(_query.clear),
              ),
            )
          else
            SliverList.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const RowDivider(),
              itemBuilder: (_, i) => QuranListRow.surah(
                items[i],
                padding: AppSpacing.s5,
                selected: items[i].number == _surah.number,
                onTap: () =>
                    Navigator.pop(context, VerseRef(items[i].number, 1)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _verseJump() => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.s5,
      AppSpacing.s1,
      AppSpacing.s5,
      AppSpacing.s4,
    ),
    child: Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_surah.name} \u00B7 oyatga o\'tish',
            style: semi(AppTypography.body),
          ),
          const SizedBox(height: AppSpacing.s3),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _verse,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(3),
                  ],
                  onChanged: (_) {
                    if (_verseError != null) {
                      setState(() => _verseError = null);
                    }
                  },
                  onSubmitted: (_) => _goToVerse(),
                  decoration: InputDecoration(
                    labelText: 'Oyat (1\u2013${_surah.verseCount})',
                    errorText: _verseError,
                    errorMaxLines: 3,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s4,
                      vertical: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s3),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, AppLayout.buttonHeight),
                ),
                onPressed: _goToVerse,
                child: const Text('O\'tish'),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

String surahNotFoundText(String query) =>
    '«${query.trim()}» bo\'yicha sura yo\'q. Nomini boshqacha yozing '
    'yoki 1\u2013114 orasidagi raqamni kiriting.';

/// Qidiruv natijasiz (oyna ichida, ixcham): nima bo'lgani va ikkita yo'l.
class SurahNotFound extends StatelessWidget {
  const SurahNotFound({super.key, required this.query, required this.onClear});
  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpacing.s8,
      vertical: AppSpacing.s10,
    ),
    child: Column(
      children: [
        const Icon(Icons.search_off_rounded, size: 40, color: AppColors.ink500),
        const SizedBox(height: AppSpacing.s3),
        Text(
          'Sura topilmadi',
          textAlign: TextAlign.center,
          style: AppTypography.h3,
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(
          surahNotFoundText(query),
          textAlign: TextAlign.center,
          style: AppTypography.bodySm,
        ),
        const SizedBox(height: AppSpacing.s4),
        TextButton(onPressed: onClear, child: const Text('Tozalash')),
      ],
    ),
  );
}
