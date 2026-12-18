import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/widgets/guide_ui.dart';
import '../../core/widgets/hidayat_icon.dart';

const wuduSteps = <GuideStep>[
  GuideStep(
    'Niyat va "Bismillah"',
    'Tahorat qilishga niyat qilinadi va "Bismillah" deyiladi.',
  ),
  GuideStep(
    'Kaftlarni yuvish',
    'Ikkala kaft bilakkacha uch martadan yuviladi.',
  ),
  GuideStep(
    'Og\'izni chayish',
    'O\'ng qo\'l bilan suv olib, og\'iz uch marta chayiladi.',
  ),
  GuideStep(
    'Burunni chayish',
    'Burunga suv tortib, chap qo\'l bilan qoqib tozalanadi (uch marta).',
  ),
  GuideStep(
    'Yuzni yuvish',
    'Peshonaning soch o\'sadigan joyidan iyak ostigacha, bir quloq yumshog\'idan ikkinchisigacha yuviladi.',
    fard: true,
  ),
  GuideStep(
    'Qo\'llarni tirsaklar bilan yuvish',
    'Avval o\'ng, keyin chap qo\'l tirsakni qo\'shib yuviladi.',
    fard: true,
  ),
  GuideStep(
    'Boshni mash tortish',
    'Ho\'l qo\'l bilan bosh mash tortiladi (kamida to\'rtdan biri farz; hammasini mash qilish sunnat).',
    fard: true,
  ),
  GuideStep(
    'Quloqlarni mash tortish',
    'Quloqlarning ichi va orqasi ho\'l barmoqlar bilan mash qilinadi.',
  ),
  GuideStep(
    'Oyoqlarni to\'piqlar bilan yuvish',
    'Avval o\'ng, keyin chap oyoq to\'piqni qo\'shib yuviladi; barmoq oralari xilollanadi.',
    fard: true,
  ),
];

const wuduBreakers = <String>[
  'Old yoki orqa yo\'ldan biror narsa chiqishi (siydik, axlat, yel)',
  'Tanadan qon yoki yiring chiqib, oqib ketishi',
  'Og\'iz to\'lib qusish',
  'Yonboshlab yoki suyanib uxlab qolish',
  'Hushdan ketish yoki mast bo\'lish',
  'Namozda qah-qah otib kulish',
];

/// Bo'limlar: 9 qadam va tahoratni buzadigan holatlar (jami 10).
final wuduGuide = Guide(
  id: 'wudu',
  title: "Tahorat o'rgatish",
  icon: HidayatIconId.wudu,
  notice:
      "Hanafiy mazhabi bo'yicha qisqa yo'riqnoma. Nashrdan oldin "
      'ulamo tomonidan tekshirilishi kerak.',
  source: const VerseRef(5, 6),
  sections: [
    for (final s in wuduSteps) GuideSection.step(s),
    const GuideSection(
      'Tahoratni buzadigan holatlar',
      items: wuduBreakers,
      itemsForbidden: true,
    ),
  ],
);

/// 10 — Tahorat o'rgatish (hanafiy mazhabi tartibi).
class WuduGuideView extends StatelessWidget {
  const WuduGuideView({super.key});

  @override
  Widget build(BuildContext context) => GuideOverviewScreen(guide: wuduGuide);
}
