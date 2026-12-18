/// Qur'on matnini EKRANDA ko'rsatish qatlami.
///
/// Manba (Açık Kuran) matni Turkiya (Diyanet) shrifti uchun kodlangan: u
/// vaqf va cho'ziqlik belgilari uchun odatdagidan boshqa Unicode kodlarini
/// ishlatadi. Shu kodlar Amiri shriftida BOSHQA ma'noli belgi bo'lib chiqadi
/// (masalan "ط" vaqfi o'rniga sakta "س", cho'ziq kasra o'rniga imola rombi).
///
/// Bu yerda faqat belgilar standart Unicode'ga o'giriladi; HARFLAR VA SO'ZLAR
/// O'ZGARMAYDI (test/quran_text_test.dart buni 6236 oyatning hammasida
/// tekshiradi). Saqlangan fayl (assets/data/quran.json) manbadagi holicha.
///
/// Moslik ikki mustaqil nashr (indopak va usmoniy) bilan so'zma-so'z
/// solishtirib aniqlangan:
///   U+06DC -> U+0615  ط  mutlaq vaqf
///   U+06D8 -> U+0617  ز  mujavvaz vaqf
///   U+06E2 -> U+06D8  م  lozim vaqf
///   U+06D4 -> U+06DC  س  sakta (4 o'rin)
///   U+06EA -> kasra (yoy oldidan) yoki U+0656 cho'ziq kasra
///   U+06EB (zammadan keyin) -> U+0657 cho'ziq zamma
///
/// Ko'rsatilmaydi: U+06D7 (ق), U+06E0 (قف) — Amiri'da mos belgi yo'q va boshqa
/// ma'no bergan bo'lardi; U+06DF (ruku' oxiri) va U+06EC/U+06EB (o'qish
/// eslatmasi) — harf yoki harakat emas.
String quranDisplayText(String source) {
  final s = source
      .replaceAll(_longKasraBeforeYeh, '\u0650')
      .replaceAll('\u06EA', '\u0656')
      .replaceAll('\u064F\u06EB', '\u0657');
  final out = StringBuffer();
  for (final c in s.runes) {
    if (_dropped.contains(c)) continue;
    out.writeCharCode(_mapped[c] ?? c);
  }
  return out.toString();
}

final _longKasraBeforeYeh = RegExp('\u06EA(?=[\u064B-\u065F\u0640]*\u064A)');

const _mapped = <int, int>{
  0x06DC: 0x0615,
  0x06D8: 0x0617,
  0x06E2: 0x06D8,
  0x06D4: 0x06DC,
};

const _dropped = <int>{0x06D7, 0x06E0, 0x06DF, 0x06EC, 0x06EB};

/// U+0654 va U+0655 (ustki/ostki hamza) HARF: manba ko'p hamzani shunday
/// yozadi ("شَيْـٔاً"), shuning uchun ular hech qachon olib tashlanmaydi.
final _marks = RegExp(
  '[\u0610-\u061A\u064B-\u0653\u0656-\u065F\u0670\u06D6-\u06ED]',
);

/// Harakatsiz ko'rinish (faqat ko'rsatish; foydalanuvchi sozlamasi).
String withoutHarakat(String display) => display.replaceAll(_marks, '');
