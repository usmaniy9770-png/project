import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'hidayat_icon.dart';

/// Umumiy UI bo'laklari. Har bir ekran shulardan quriladi — o'lcham, soya va
/// ranglar ekrandan ekranga farq qilmasligi uchun (design/02-design-system.md).

/// Ikki qatlamli, yashil tusli soyalar (design-tokens.json: e1..e3).
abstract final class AppShadows {
  static const e1 = [
    BoxShadow(color: Color(0x0F0B2E22), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0A0B2E22), blurRadius: 8, offset: Offset(0, 2)),
  ];
  static const e2 = [
    BoxShadow(color: Color(0x120B2E22), blurRadius: 4, offset: Offset(0, 2)),
    BoxShadow(color: Color(0x0F0B2E22), blurRadius: 20, offset: Offset(0, 8)),
  ];
  static const e3 = [
    BoxShadow(color: Color(0x1A0B2E22), blurRadius: 8, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x1F0B2E22), blurRadius: 32, offset: Offset(0, 16)),
  ];
}

/// Harakatni kamaytirish yoqilgan bo'lsa — nol davomiylik.
Duration motion(BuildContext context, Duration d) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : d;

/// Yashil gradientli yuqori panel.
class HidayatAppBar extends AppBar {
  HidayatAppBar({
    super.key,
    String? title,
    Widget? titleWidget,
    super.actions,
    super.bottom,
    super.leading,
    super.centerTitle,
  }) : super(
         title:
             titleWidget ??
             (title == null
                 ? null
                 : Semantics(header: true, child: Text(title))),
         flexibleSpace: const DecoratedBox(
           decoration: BoxDecoration(gradient: AppColors.primaryGradient),
           child: SizedBox.expand(),
         ),
       );
}

/// Ekran tanasi: kontent kengligi cheklangan (planshet/landshaft), chetlari
/// tizim paneli bilan to'qnashmaydi.
class ContentBox extends StatelessWidget {
  const ContentBox({
    super.key,
    required this.child,
    this.maxWidth = AppLayout.contentMaxWidth,
  });
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    ),
  );
}

/// Asosiy karta: oq yuza, radius 20, yumshoq soya. [onTap] berilsa bosiladi.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.s4),
    this.color = AppColors.surface,
    this.radius = AppRadius.lg,
    this.border,
    this.shadow = AppShadows.e1,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final BoxBorder? border;
  final List<BoxShadow> shadow;
  final VoidCallback? onTap;

  /// Berilsa — karta bitta element sifatida o'qiladi.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    Widget card = DecoratedBox(
      decoration: BoxDecoration(borderRadius: r, boxShadow: shadow),
      child: Material(
        color: color,
        borderRadius: r,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            foregroundDecoration: border == null
                ? null
                : BoxDecoration(borderRadius: r, border: border),
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
    if (semanticLabel != null) {
      card = Semantics(
        container: true,
        button: onTap != null,
        label: semanticLabel,
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    return card;
  }
}

/// Bo'lim sarlavhasi.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
    child: Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(text, style: AppTypography.h3),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

/// Kichik yorliq (KO'RINISH, MA'NOSI, MANBA ...).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
    label: text,
    child: ExcludeSemantics(
      child: Text(
        text.toUpperCase(),
        style: AppTypography.overline.copyWith(color: color),
      ),
    ),
  );
}

/// 2-4 variantli tanlov (segment). Har biri >= 48px; tanlangani rang + vazn +
/// semantika bilan bildiriladi.
class SegmentedChoice<T> extends StatelessWidget {
  const SegmentedChoice({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s1),
      decoration: BoxDecoration(
        color: AppColors.surfaceSunken,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final o in options.entries)
              Expanded(
                child: Semantics(
                  button: true,
                  inMutuallyExclusiveGroup: true,
                  selected: o.key == value,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onChanged(o.key),
                    child: AnimatedContainer(
                      duration: motion(context, AppMotion.fast),
                      constraints: const BoxConstraints(
                        minHeight: AppLayout.touchTargetMin,
                      ),
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s2,
                        vertical: AppSpacing.s1,
                      ),
                      decoration: BoxDecoration(
                        color: o.key == value
                            ? AppColors.surface
                            : const Color(0x00FFFFFF),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        boxShadow: o.key == value ? AppShadows.e1 : null,
                      ),
                      child: Text(
                        o.value,
                        textAlign: TextAlign.center,
                        style: AppTypography.bodySm.copyWith(
                          color: o.key == value
                              ? AppColors.primary700
                              : AppColors.ink700,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bo'sh / xato holat: katta ikonka, sarlavha, tushuntirish va yo'l(lar).
class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.primaryLabel,
    this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  final HidayatIconId icon;
  final String title;
  final String message;
  final String? primaryLabel;
  final VoidCallback? onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s8),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HidayatIcon(icon, size: 88),
            const SizedBox(height: AppSpacing.s5),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: AppTypography.h2,
              ),
            ),
            const SizedBox(height: AppSpacing.s2),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body.copyWith(color: AppColors.ink500),
            ),
            if (primaryLabel != null) ...[
              const SizedBox(height: AppSpacing.s6),
              FilledButton(onPressed: onPrimary, child: Text(primaryLabel!)),
            ],
            if (secondaryLabel != null) ...[
              const SizedBox(height: AppSpacing.s3),
              OutlinedButton(
                onPressed: onSecondary,
                child: Text(secondaryLabel!),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// Yuklanish skeleti: [rows] ta qator. Miltillash harakat kamaytirilganda o'chadi.
class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.rows = 8});
  final int rows;

  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _bar(double w, double h, [double r = AppRadius.xs]) => Container(
    width: w,
    height: h,
    decoration: BoxDecoration(
      color: AppColors.surfaceSunken,
      borderRadius: BorderRadius.circular(r),
    ),
  );

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Yuklanmoqda',
    child: FadeTransition(
      opacity: Tween(begin: 0.55, end: 1.0).animate(_c),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.s4),
        itemCount: widget.rows,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
          child: Row(
            children: [
              _bar(40, 40, AppRadius.sm),
              const SizedBox(width: AppSpacing.s4),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bar(i.isEven ? 120 : 96, 14),
                  const SizedBox(height: AppSpacing.s2),
                  _bar(72, 10),
                ],
              ),
              const Spacer(),
              _bar(56, 14),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Qisqa xabar. [onUndo] berilsa "Bekor qilish" tugmasi chiqadi va 5s turadi.
void showToast(BuildContext context, String message, {VoidCallback? onUndo}) {
  final m = ScaffoldMessenger.of(context);
  m.hideCurrentSnackBar();
  m.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: Duration(seconds: onUndo == null ? 4 : 5),
      persist: false,
      actionOverflowThreshold: 0.5,
      action: onUndo == null
          ? null
          : SnackBarAction(
              label: 'Bekor qilish',
              textColor: AppColors.goldLight,
              onPressed: onUndo,
            ),
    ),
  );
}

/// Pastdan chiquvchi oyna: radius 28, tutqich, balandligi ekranning 85% gacha.
/// [builder] ichidagi kontent o'zi aylanadigan (scroll) bo'lishi shart emas.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required String title,
  required WidgetBuilder builder,
  bool scrollable = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.s5,
                  0,
                  AppSpacing.s5,
                  AppSpacing.s4,
                ),
                child: Semantics(
                  header: true,
                  child: Text(title, style: AppTypography.h2),
                ),
              ),
              Flexible(
                child: scrollable
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.s5,
                          0,
                          AppSpacing.s5,
                          AppSpacing.s5,
                        ),
                        child: builder(ctx),
                      )
                    : builder(ctx),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Tasdiqlash dialogi. `true` — tasdiqlandi. [destructive] — qizil tugma.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      constraints: const BoxConstraints(maxWidth: 340),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s6,
      ),
      scrollable: true,
      title: Text(title),
      content: Text(
        message,
        style: AppTypography.body.copyWith(color: AppColors.ink700),
      ),
      actionsOverflowButtonSpacing: AppSpacing.s2,
      actions: [
        TextButton(
          style: TextButton.styleFrom(
            minimumSize: const Size(0, AppLayout.touchTargetMin),
          ),
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Bekor qilish', textAlign: TextAlign.center),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, AppLayout.touchTargetMin),
            backgroundColor: destructive
                ? AppColors.error
                : AppColors.primary700,
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel, textAlign: TextAlign.center),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Ekranlararo o'tish: yengil siljish + paydo bo'lish (240ms).
Route<T> appRoute<T>(WidgetBuilder builder) => PageRouteBuilder<T>(
  transitionDuration: AppMotion.normal,
  reverseTransitionDuration: AppMotion.fast,
  pageBuilder: (context, _, _) => builder(context),
  transitionsBuilder: (context, animation, _, child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final a = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0.06, 0),
          end: Offset.zero,
        ).animate(a),
        child: child,
      ),
    );
  },
);

/// Arabcha matn kartasi (duo, ta'lim): sepia yuza, oltin hoshiya. Matn ostida
/// gradient yoki naqsh yo'q.
class ArabicPanel extends StatelessWidget {
  const ArabicPanel(this.text, {super.key, this.fontSize = 26});
  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.s5),
    decoration: BoxDecoration(
      color: AppColors.readingSepiaBg,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.goldHairline),
    ),
    child: Text(
      text,
      locale: const Locale('ar'),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.start,
      style: AppTypography.arDua.copyWith(
        fontSize: fontSize,
        color: AppColors.readingSepiaInk,
      ),
    ),
  );
}
