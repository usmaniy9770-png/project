import 'package:material_ui/material_ui.dart';

import '../../core/widgets/guide_ui.dart';
import '../../core/widgets/hidayat_icon.dart';

const salahConditions = <String>[
  'Badan, kiyim va joy toza bo\'lishi (tahorat/g\'usl)',
  'Avrat joylarining yopilishi',
  'Qiblaga qarash',
  'Namoz vaqti kirgan bo\'lishi',
  'Niyat qilish',
];

const rakatTable = <(String, String)>[
  ('Bomdod', '2 sunnat + 2 farz'),
  ('Peshin', '4 sunnat + 4 farz + 2 sunnat'),
  ('Asr', '4 farz'),
  ('Shom', '3 farz + 2 sunnat'),
  ('Xufton', '4 farz + 2 sunnat + 3 vitr'),
];

/// `fard` belgilari to'liq emas (qiroat belgilanmagan), shuning uchun ulamo
/// tasdiqlamaguncha ekranda ko'rsatilmaydi (pastdagi [salahGuide]).
const salahSteps = <GuideStep>[
  GuideStep(
    'Takbiri tahrima',
    'Qiblaga qarab turib, qo\'llar quloq qatorigacha ko\'tariladi (ayollarda yelka qatorigacha) va "Allohu akbar" deyiladi.',
    fard: true,
  ),
  GuideStep(
    'Qiyom (tik turish)',
    'Erkaklar o\'ng qo\'lini chap qo\'li ustiga kindik ostiga qo\'yadi (ayollar ko\'krak ustiga). Sano, "A\'uzu billah", "Bismillah" o\'qiladi.',
    fard: true,
  ),
  GuideStep(
    'Fotiha va zam sura',
    'Fotiha surasi, so\'ng Qur\'ondan biror sura yoki oyatlar o\'qiladi (masalan, Ixlos surasi). Matnlar quyida.',
  ),
  GuideStep(
    'Ruku\'',
    '"Allohu akbar" deb egilinadi, qo\'llar tizzada. Ruku\'da uch marta "Subhana Robbiyal azim" deyiladi.',
    fard: true,
  ),
  GuideStep(
    'Qavma',
    '"Sami\'allohu liman hamidah" deb tik turiladi, "Robbana lakal hamd" deyiladi.',
  ),
  GuideStep(
    'Sajda',
    '"Allohu akbar" deb sajdaga tushiladi: peshona, burun, ikki kaft, ikki tizza va oyoq barmoqlari yerda. Uch marta "Subhana Robbiyal a\'la" deyiladi.',
    fard: true,
  ),
  GuideStep(
    'Jalsa va ikkinchi sajda',
    'Sajdadan "Allohu akbar" bilan o\'tirishga ko\'tariladi, so\'ng yana sajda qilinadi.',
  ),
  GuideStep(
    'Ikkinchi rakat',
    'Takbir bilan turiladi; sano va a\'uzu o\'qilmaydi. Fotiha, zam sura, ruku\' va sajdalar takrorlanadi.',
  ),
  GuideStep(
    'Qa\'da (o\'tirish)',
    'Oxirgi rakatda o\'tirilib "Attahiyyot" o\'qiladi; keyin salovot va duo o\'qiladi.',
    fard: true,
  ),
  GuideStep(
    'Salom',
    'Avval o\'ng yelkaga, so\'ng chap yelkaga qarab "Assalomu alaykum va rahmatullah" deyiladi.',
  ),
];

/// Bo'limlar: shartlar, rakatlar jadvali, so'ng 10 qadam (jami 12).
final salahGuide = Guide(
  id: 'salah',
  title: "Namoz o'rgatish",
  icon: HidayatIconId.salah,
  notice:
      "Hanafiy mazhabi bo'yicha qisqa yo'riqnoma. Nashrdan oldin "
      'ulamo tomonidan tekshirilishi kerak. Attahiyyot va salovot matnlari '
      "manba tasdiqlangach qo'shiladi.",
  sections: [
    const GuideSection('Namoz shartlari', items: salahConditions),
    const GuideSection(
      'Rakatlar soni',
      table: rakatTable,
      icon: HidayatIconId.prayer,
    ),
    for (final s in salahSteps)
      // "Matnlar quyida" deyilgan qadam: Fotiha va Ixlos shu yerning o'zida.
      s.title == 'Fotiha va zam sura'
          ? GuideSection(
              s.title,
              body: s.body,
              surahs: const [1, 112],
              icon: HidayatIconId.quran,
            )
          : GuideSection(s.title, body: s.body),
  ],
);

/// 09 — Namoz o'rgatish (hanafiy mazhabi tartibi, qisqa).
class SalahGuideView extends StatelessWidget {
  const SalahGuideView({super.key});

  @override
  Widget build(BuildContext context) => GuideOverviewScreen(guide: salahGuide);
}
