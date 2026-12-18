import 'dart:convert';

import 'package:flutter/services.dart';

import 'quran_text.dart';
import 'surah_names.dart';

/// Bitta sura. Matn Açık Kuran (acikkuran.com) ma'lumotlaridan olingan,
/// o'zgartirilmagan holda ilova ichiga joylangan (internetsiz ishlaydi).
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.sourceName,
    required this.arabicName,
    required this.meaning,
    required this.verses,
  });

  final int number;

  /// O'zbekcha nomi: "Baqara".
  final String name;

  /// Manbadagi transliteratsiya ("Al-Baqarah") — qidiruv uchun.
  final String sourceName;
  final String arabicName;
  final String meaning;

  /// Ko'rsatishga tayyor oyatlar (qarang: quran_text.dart).
  final List<String> verses;

  bool get isMedinan => medinanSurahs.contains(number);

  /// "Makkiy" / "Madaniy"
  String get origin => isMedinan ? 'Madaniy' : 'Makkiy';

  int get verseCount => verses.length;
}

class VerseRef {
  const VerseRef(this.surah, this.verse);
  final int surah;
  final int verse;

  String get key => '$surah:$verse';

  static VerseRef parse(String key) {
    final p = key.split(':');
    return VerseRef(int.parse(p[0]), int.parse(p[1]));
  }

  @override
  bool operator ==(Object other) =>
      other is VerseRef && other.surah == surah && other.verse == verse;

  @override
  int get hashCode => Object.hash(surah, verse);
}

class QuranRepository {
  QuranRepository._(this.surahs, this.juzStarts);

  final List<Surah> surahs;

  /// 30 ta juz boshlanish oyati (manba mushafi bo'yicha).
  final List<VerseRef> juzStarts;

  static const _quranAsset = 'assets/data/quran.json';
  static const _juzAsset = 'assets/data/juz.json';
  static QuranRepository? _instance;

  static Future<QuranRepository> load() async {
    final cached = _instance;
    if (cached != null) return cached;
    try {
      return _instance = parse(
        await rootBundle.loadString(_quranAsset),
        await rootBundle.loadString(_juzAsset),
      );
    } on Object {
      // rootBundle muvaffaqiyatsiz natijani ham keshda saqlaydi: tozalanmasa
      // "Qayta urinish" hech qachon yordam bermaydi.
      rootBundle
        ..evict(_quranAsset)
        ..evict(_juzAsset);
      rethrow;
    }
  }

  static QuranRepository parse(String quranJson, String juzJson) {
    final list = (jsonDecode(quranJson) as List).cast<Map<String, dynamic>>();
    final surahs = [
      for (final m in list)
        Surah(
          number: m['n'] as int,
          name: uzbekSurahNames[(m['n'] as int) - 1],
          sourceName: m['name'] as String,
          // Manbada ba'zi nomlar harakatli, ba'zilari harakatsiz: ro'yxatda bir xil.
          arabicName: withoutHarakat(m['ar'] as String)
              .replaceAll('\u0671', '\u0627'),
          meaning: m['meaning'] as String,
          verses: [
            for (final v in (m['v'] as List).cast<String>())
              quranDisplayText(v),
          ],
        ),
    ];
    final juz = [
      for (final e in (jsonDecode(juzJson) as List))
        VerseRef((e as List)[0] as int, e[1] as int),
    ];
    return QuranRepository._(surahs, juz);
  }

  Surah surah(int number) => surahs[number - 1];

  String verseText(VerseRef r) => surah(r.surah).verses[r.verse - 1];

  /// [juz] 1..30.
  VerseRef juzStart(int juz) => juzStarts[juz - 1];

  /// Oyat qaysi juzga tegishli.
  int juzOf(VerseRef r) {
    var j = 1;
    for (var i = 0; i < juzStarts.length; i++) {
      final s = juzStarts[i];
      if (r.surah > s.surah || (r.surah == s.surah && r.verse >= s.verse)) {
        j = i + 1;
      }
    }
    return j;
  }

  int get totalVerses => surahs.fold(0, (a, s) => a + s.verseCount);
}
