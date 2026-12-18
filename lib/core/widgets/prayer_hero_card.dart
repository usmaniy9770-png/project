import 'package:material_ui/material_ui.dart';

import '../../features/prayer_times/prayer_snapshot.dart';
import '../services/prayer_service.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_ui.dart';
import 'ornaments.dart';

/// card-hero: keyingi vaqtgacha qancha qoldi. Zumrad gradient, chetga qarab
/// ochiladigan yulduz naqshi, oltin progress chizig'i.
class PrayerHeroCard extends StatelessWidget {
  const PrayerHeroCard({super.key, required this.snapshot, this.onTap});

  /// `null` — sozlamalar hali o'qilmoqda (bo'sh zumrad karta).
  final PrayerSnapshot? snapshot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = snapshot;
    final at = s == null
        ? ''
        : '${s.nextIsTomorrow ? 'Ertaga ' : ''}${s.next.clock} da'
              '${s.next.kind.isPrayer ? ' boshlanadi' : ' chiqadi'}';
    // Quyosh chiqishi namoz emas — "keyingi namoz" deb atalmaydi.
    final overline = s == null || s.next.kind.isPrayer
        ? 'Keyingi namoz'
        : 'Keyingi vaqt';
    return Semantics(
      container: true,
      button: onTap != null,
      onTap: onTap,
      label: s == null
          ? 'Yuklanmoqda'
          : '$overline: ${s.next.kind.label}. ${s.remaining} qoldi. $at',
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.e2,
          ),
          child: Material(
            color: AppColors.primary800,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: const BoxDecoration(gradient: AppColors.heroGradient),
              child: InkWell(
                onTap: onTap,
                child: Stack(
                  // Yonidagi karta balandroq bo'lsa, matn o'rtada turadi.
                  alignment: Alignment.center,
                  children: [
                    const Positioned.fill(child: _FadedLattice()),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.s5),
                      child: s == null
                          ? const SizedBox(height: 172, width: double.infinity)
                          : _Body(snapshot: s, overline: overline, at: at),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.snapshot,
    required this.overline,
    required this.at,
  });
  final PrayerSnapshot snapshot;
  final String overline;
  final String at;

  @override
  Widget build(BuildContext context) {
    final kind = snapshot.next.kind;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          overline.toUpperCase(),
          style: AppTypography.overline.copyWith(color: AppColors.primary100),
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s3,
          children: [
            Text(
              kind.label,
              style: AppTypography.h1.copyWith(color: Colors.white),
            ),
            Text(
              kind.arabic,
              locale: const Locale('ar'),
              textDirection: TextDirection.rtl,
              style: AppTypography.arInline.copyWith(
                color: AppColors.primary100,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        RemainingText(snapshot.remaining),
        const SizedBox(height: AppSpacing.s1),
        Row(
          children: [
            Expanded(
              child: Text(
                at,
                style: AppTypography.body.copyWith(
                  color: AppColors.primary50,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 24,
              color: AppColors.primary100,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s3),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: snapshot.progress,
            minHeight: 6,
            backgroundColor: const Color(0x38FFFFFF),
            color: AppColors.goldLight,
          ),
        ),
      ],
    );
  }
}

/// "2 soat 14 daqiqa": raqamlar katta (display), birliklar kichikroq. Raqam
/// birligidan ajralib, boshqa qatorga tushib qolmaydi.
class RemainingText extends StatelessWidget {
  const RemainingText(this.words, {super.key});
  final String words;

  @override
  Widget build(BuildContext context) {
    final parts = words.split(' ');
    final unit = AppTypography.h2.copyWith(color: Colors.white);
    return Wrap(
      spacing: AppSpacing.s2,
      children: [
        for (var i = 0; i + 1 < parts.length; i += 2)
          // Tor ekran va juda katta yozuvda juftlik bo'linmaydi, kichrayadi.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                text: parts[i],
                children: [
                  TextSpan(text: '\u00a0${parts[i + 1]}', style: unit),
                ],
              ),
              softWrap: false,
              style: AppTypography.display.copyWith(
                color: Colors.white,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
      ],
    );
  }
}

/// Naqsh matn tomonda yo'qolib boradi — o'qishga xalaqit bermaydi.
class _FadedLattice extends StatelessWidget {
  const _FadedLattice();

  @override
  Widget build(BuildContext context) => ShaderMask(
    blendMode: BlendMode.dstIn,
    shaderCallback: (r) => const LinearGradient(
      begin: Alignment.bottomLeft,
      end: Alignment.topRight,
      colors: [Color(0x26FFFFFF), Color(0x66FFFFFF), Color(0xFFFFFFFF)],
      stops: [0, 0.5, 1],
    ).createShader(r),
    child: const CustomPaint(
      painter: StarLatticePainter(color: Colors.white, opacity: 0.17, cell: 56),
    ),
  );
}
