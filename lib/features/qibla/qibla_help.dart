import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import 'qibla_dial.dart';

/// "Kompas qanday ishlaydi?" oynasi.
Future<void> showQiblaHelp(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Kompas qanday ishlaydi?',
  builder: (_) => const _QiblaHelp(),
);

class _QiblaHelp extends StatelessWidget {
  const _QiblaHelp();

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      NumberedStep(1, 'Telefonni yerga parallel, tekis ushlang.'),
      NumberedStep(
        2,
        'Oltin uchli mil qiblani ko\'rsatadi. Mil tepadagi belgiga '
        'to\'g\'ri kelguncha o\'zingiz buriling.',
      ),
      NumberedStep(
        3,
        'To\'g\'rilanganda halqa yashil bo\'ladi, tasdiq belgisi chiqadi '
        'va telefon qisqa titraydi.',
      ),
      _Block(
        'Aniqlik past bo\'lsa',
        'Telefonni havoda 8 shaklida bir necha marta aylantiring. Magnit, '
            'metall buyum va elektr jihozlardan uzoqlashing.',
        trailing: FigureEight(),
      ),
      _Block(
        'Nega bir necha daraja farq bo\'lishi mumkin?',
        'Qibla burchagi haqiqiy (geografik) shimoldan hisoblanadi. Telefon '
            'kompasi esa magnit shimolni ko\'rsatadi; ilova bu farqni '
            'tanlangan joy bo\'yicha tuzatadi. Yaqindagi metall va sensor '
            'xatosi qoladi, shuning uchun natijani taxminiy deb oling.',
      ),
      _Block(
        'Harflar nimani bildiradi?',
        'Sh: shimol, Sq: sharq, J: janub, G\': g\'arb.',
      ),
    ],
  );
}

class _Block extends StatelessWidget {
  const _Block(this.title, this.text, {this.trailing});
  final String title;
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s4),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: AppTypography.h3)),
        const SizedBox(height: AppSpacing.s1),
        Text(text, style: AppTypography.body.copyWith(color: AppColors.ink700)),
        if (trailing != null) ...[
          const SizedBox(height: AppSpacing.s3),
          trailing!,
        ],
      ],
    ),
  );
}

/// Raqamli qadam: yashil doiradagi raqam va matn.
class NumberedStep extends StatelessWidget {
  const NumberedStep(this.n, this.text, {super.key});
  final int n;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.primary50,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$n',
            textScaler: MediaQuery.textScalerOf(context)
                .clamp(maxScaleFactor: 1.3),
            style: AppTypography.bodySm.copyWith(
              height: 1.2,
              color: AppColors.primary800,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              text,
              style: AppTypography.body.copyWith(color: AppColors.ink700),
            ),
          ),
        ),
      ],
    ),
  );
}
