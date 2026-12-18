import '../../core/data/quran_repository.dart';

/// Qur'ondagi duolar. Arabcha matn to'g'ridan-to'g'ri Qur'on ma'lumotidan
/// (sura:oyat havolasi bo'yicha) olinadi — qo'lda ko'chirilmaydi.
class QuranicDua {
  const QuranicDua(this.title, this.situation, this.refs);
  final String title;
  final String situation;
  final List<VerseRef> refs;
}

const quranicDuas = <QuranicDua>[
  QuranicDua(
    'Dunyo va oxirat yaxshiligi',
    'Dunyo va oxiratda yaxshilik so\'rash',
    [VerseRef(2, 201)],
  ),
  QuranicDua('Xato va unutishni kechirish', 'Baqara surasining oxirgi oyati', [
    VerseRef(2, 286),
  ]),
  QuranicDua(
    'Qalb hidoyatda qolishi uchun',
    'Qalb og\'ishidan panoh so\'rash',
    [VerseRef(3, 8)],
  ),
  QuranicDua('Gunohlardan tavba qilish', 'Odam va Havvo duosi', [
    VerseRef(7, 23),
  ]),
  QuranicDua('Namozni mukammal ado etish uchun', 'Ibrohim alayhissalom duosi', [
    VerseRef(14, 40),
  ]),
  QuranicDua(
    'Ota-ona va mo\'minlar uchun mag\'firat',
    'Ibrohim alayhissalom duosi',
    [VerseRef(14, 41)],
  ),
  QuranicDua('Ota-onaga rahm so\'rash', 'Ota-ona haqqiga', [VerseRef(17, 24)]),
  QuranicDua('Ko\'ngil kengligi va ish yengilligi', 'Musa alayhissalom duosi', [
    VerseRef(20, 25),
    VerseRef(20, 26),
    VerseRef(20, 27),
    VerseRef(20, 28),
  ]),
  QuranicDua('Ilm ziyoda bo\'lishi uchun', 'Ilm so\'rash', [VerseRef(20, 114)]),
  QuranicDua('Qiyinchilikdan najot so\'rash', 'Yunus alayhissalom duosi', [
    VerseRef(21, 87),
  ]),
  QuranicDua('Oila va farzandlar uchun', 'Rahmonning bandalari duosi', [
    VerseRef(25, 74),
  ]),
  QuranicDua('Mo\'minlar uchun mag\'firat', 'Birodarlar haqqiga', [
    VerseRef(59, 10),
  ]),
];
