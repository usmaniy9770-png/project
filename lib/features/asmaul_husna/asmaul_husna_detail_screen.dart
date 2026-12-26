import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/guide_ui.dart';
import '../../core/widgets/ornaments.dart';
import 'asmaul_husna_data.dart';

/// Bitta ism: bezakli ramka, yozilishi, ma'nosi. Chap/o'ngga surib almashadi.
class AsmaulHusnaDetailScreen extends StatefulWidget {
  const AsmaulHusnaDetailScreen({super.key, required this.initialIndex});
  final int initialIndex;

  @override
  State<AsmaulHusnaDetailScreen> createState() =>
      _AsmaulHusnaDetailScreenState();
}

class _AsmaulHusnaDetailScreenState extends State<AsmaulHusnaDetailScreen> {
  late int _index = widget.initialIndex;
  late final _pages = PageController(initialPage: _index);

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

  String get _shareText {
    final n = asmaulHusna[_index];
    return '${n.arabic}\n${n.translit}\n${n.meaning}\n'
        "(Ma'nosi hali ulamo tomonidan tasdiqlanmagan)";
  }

  @override
  Widget build(BuildContext context) {
    final total = asmaulHusna.length;
    final counter = '${_index + 1} / $total';
    return Scaffold(
      appBar: HidayatAppBar(
        // Katta shriftda hisob pastki panelga sig'maydi — shu yerda turadi.
        title: largeText(context) ? counter : 'Asmaul Husna',
        actions: [
          IconButton(
            tooltip: 'Nusxalash',
            icon: const Icon(Icons.content_copy_rounded, size: 22),
            onPressed: () => copyWithToast(context, _shareText),
          ),
          IconButton(
            tooltip: 'Ulashish',
            icon: const Icon(Icons.share_rounded, size: 22),
            onPressed: () => shareOrCopy(context, _shareText),
          ),
          const SizedBox(width: AppSpacing.s1),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: total,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (_, i) => _NamePage(index: i),
      ),
      bottomNavigationBar: StepNavBar(
        counter: counter,
        onPrevious: _index == 0 ? null : () => _go(_index - 1),
        onNext: _index == total - 1 ? null : () => _go(_index + 1),
      ),
    );
  }
}

class _NamePage extends StatelessWidget {
  const _NamePage({required this.index});
  final int index;

  @override
  Widget build(BuildContext context) {
    final name = asmaulHusna[index];
    final gutter = gutterOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final sideBySide = box.maxWidth >= 600 && box.maxWidth > box.maxHeight;
        final frame = _NameFrame(
          index: index,
          name: name,
          minHeight: sideBySide
              ? math.max(0, box.maxHeight - AppSpacing.s5 * 2)
              : (box.maxHeight * 0.52).clamp(0, 380).toDouble(),
        );
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              padding: const EdgeInsets.all(AppSpacing.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel("Ma'nosi"),
                  const SizedBox(height: AppSpacing.s2),
                  Text(name.meaning, style: AppTypography.bodyLg),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.s3),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s5,
                vertical: AppSpacing.s4,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceSunken,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FieldLabel('Manba', color: AppColors.ink700),
                  const SizedBox(height: AppSpacing.s1),
                  Text(
                    "Tasdiqlanmagan. Ulamo ko'rigi kutilmoqda.",
                    style: weighted(
                      AppTypography.bodySm,
                      600,
                    ).copyWith(color: AppColors.warning),
                  ),
                ],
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
              AppSpacing.s5,
            ),
            child: sideBySide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: frame),
                      const SizedBox(width: AppSpacing.s5),
                      Expanded(child: info),
                    ],
                  )
                : Column(
                    children: [
                      frame,
                      const SizedBox(height: AppSpacing.s5),
                      info,
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _NameFrame extends StatelessWidget {
  const _NameFrame({
    required this.index,
    required this.name,
    required this.minHeight,
  });
  final int index;
  final DivineName name;
  final double minHeight;

  static const _badge = 52.0;

  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: minHeight),
    width: double.infinity,
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      boxShadow: AppShadows.e2,
    ),
    child: CustomPaint(
      painter: const _FramePainter(topGap: _badge + 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: _FramePainter.inset - _badge / 2 + 6,
            child: StarMedallion(
              label: '${index + 1}',
              size: _badge,
              fill: AppColors.readingSepiaBg,
              textColor: AppColors.readingSepiaGold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 64, 40, 44),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name.arabic,
                  locale: const Locale('ar'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: AppTypography.arName.copyWith(
                    fontSize: 48,
                    color: AppColors.primary900,
                  ),
                ),
                const SizedBox(height: AppSpacing.s3),
                const SizedBox(width: 120, child: OrnamentDivider()),
                const SizedBox(height: AppSpacing.s4),
                Text(
                  name.translit,
                  textAlign: TextAlign.center,
                  style: AppTypography.h2.copyWith(color: AppColors.primary800),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

/// Qo'sh oltin hoshiya: burchaklari ichkariga kertilgan, har kertikda kichik
/// sakkiz qirrali yulduz. Ism ostidagi yuza toza qoladi.
class _FramePainter extends CustomPainter {
  const _FramePainter({required this.topGap});

  /// Tashqi chiziqning karta chetidan masofasi.
  static const inset = 20.0;
  static const _notch = 20.0;

  /// Yuqori chiziqda raqam medalyoni uchun bo'sh joy.
  final double topGap;

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(Color c, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeJoin = StrokeJoin.miter
      ..color = c;

    // Yuqori o'rtadan boshlab aylanib, yana yuqori o'rtada tugaydi (ochiq).
    Path frame(double d, double n, double gap) {
      final r = Offset(d, d) & Size(size.width - 2 * d, size.height - 2 * d);
      final c = size.width / 2;
      return Path()
        ..moveTo(c + gap / 2, r.top)
        ..lineTo(r.right - n, r.top)
        ..lineTo(r.right - n, r.top + n)
        ..lineTo(r.right, r.top + n)
        ..lineTo(r.right, r.bottom - n)
        ..lineTo(r.right - n, r.bottom - n)
        ..lineTo(r.right - n, r.bottom)
        ..lineTo(r.left + n, r.bottom)
        ..lineTo(r.left + n, r.bottom - n)
        ..lineTo(r.left, r.bottom - n)
        ..lineTo(r.left, r.top + n)
        ..lineTo(r.left + n, r.top + n)
        ..lineTo(r.left + n, r.top)
        ..lineTo(c - gap / 2, r.top);
    }

    canvas
      ..drawPath(frame(inset, _notch, topGap), line(AppColors.gold500, 1.6))
      ..drawPath(
        frame(inset + 6, _notch, topGap),
        line(AppColors.goldHairline, 1),
      );

    const s = inset + 6;
    for (final o in [
      const Offset(s, s),
      Offset(size.width - s, s),
      Offset(s, size.height - s),
      Offset(size.width - s, size.height - s),
    ]) {
      _star(canvas, o, 9, line(AppColors.gold500, 1.2));
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    for (final rot in [0.0, math.pi / 4]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = rot + i * math.pi / 2;
        final o = c + Offset(math.cos(a), math.sin(a)) * r;
        i == 0 ? path.moveTo(o.dx, o.dy) : path.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(path..close(), p);
    }
  }

  @override
  bool shouldRepaint(_FramePainter old) => old.topGap != topGap;
}
