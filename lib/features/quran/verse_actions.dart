import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/platform/device.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'quran_store.dart';
import 'quran_widgets.dart';

/// Nusxa va ulashish matni: oyat (har doim to'liq harakatli) va uning o'rni.
String verseShareText(QuranRepository repo, VerseRef r) {
  final t = repo.verseTranslit(r);
  return '${repo.verseText(r)}\n${t == null ? '' : '$t\n'}${verseTitle(repo, r)}';
}

/// Xatcho'pni olib tashlaydi, xabarda "Bekor qilish" bilan.
void removeBookmarkWithUndo(
  BuildContext context,
  QuranRepository repo,
  VerseRef ref,
) {
  final store = QuranStore.instance;
  final removed = store.removeBookmark(ref);
  if (removed == null) return;
  showToast(
    context,
    'Xatcho\'p olib tashlandi \u00B7 ${verseTitle(repo, ref)}',
    onUndo: () => store.restoreBookmark(removed.$1, removed.$2),
  );
}

void toggleBookmarkWithUndo(
  BuildContext context,
  QuranRepository repo,
  VerseRef ref,
) {
  final store = QuranStore.instance;
  if (store.isBookmarked(ref)) {
    removeBookmarkWithUndo(context, repo, ref);
    return;
  }
  store.addBookmark(ref);
  showToast(
    context,
    'Xatcho\'p qo\'shildi \u00B7 ${verseTitle(repo, ref)}',
    onUndo: () => store.removeBookmark(ref),
  );
}

enum _VerseAction { bookmark, copy, share }

/// Oyat amallari: xatcho'p, nusxalash, ulashish.
Future<void> showVerseSheet(
  BuildContext context,
  QuranRepository repo,
  VerseRef ref,
) async {
  final marked = QuranStore.instance.isBookmarked(ref);
  final action = await showAppSheet<_VerseAction>(
    context,
    title: verseTitle(repo, ref),
    builder: (ctx) => Column(
      children: [
        _ActionRow(
          icon: marked
              ? Icons.bookmark_remove_outlined
              : Icons.bookmark_add_outlined,
          label: marked ? 'Xatcho\'pni olib tashlash' : 'Xatcho\'p qo\'shish',
          onTap: () => Navigator.pop(ctx, _VerseAction.bookmark),
        ),
        const Divider(indent: 56),
        _ActionRow(
          icon: Icons.copy_rounded,
          label: 'Nusxalash',
          onTap: () => Navigator.pop(ctx, _VerseAction.copy),
        ),
        const Divider(indent: 56),
        _ActionRow(
          icon: Icons.share_outlined,
          label: 'Ulashish',
          onTap: () => Navigator.pop(ctx, _VerseAction.share),
        ),
      ],
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case _VerseAction.bookmark:
      toggleBookmarkWithUndo(context, repo, ref);
    case _VerseAction.copy:
      try {
        await Device.copy(verseShareText(repo, ref));
        if (context.mounted) {
          showToast(context, 'Nusxalandi \u00B7 ${verseTitle(repo, ref)}');
        }
      } catch (_) {
        if (context.mounted) {
          showToast(
            context,
            'Nusxalab bo\'lmadi. Qayta urining yoki "Ulashish" ni tanlang.',
          );
        }
      }
    case _VerseAction.share:
      if (!await Device.share(verseShareText(repo, ref)) && context.mounted) {
        showToast(
          context,
          'Ulashish oynasi ochilmadi. Qayta urining yoki oyatni nusxalang.',
        );
      }
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 60),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary50,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Icon(icon, size: 22, color: AppColors.primary700),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(child: Text(label, style: AppTypography.body)),
            ],
          ),
        ),
      ),
    ),
  );
}
