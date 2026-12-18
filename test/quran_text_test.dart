import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/quran_text.dart';
import 'package:hidayat/core/data/surah_names.dart';

void main() {
  final verses = [
    for (final s in jsonDecode(
      File('assets/data/quran.json').readAsStringSync(),
    ) as List)
      ...((s as Map)['v'] as List).cast<String>(),
  ];
  // Harflar (belgi va harakatlarsiz). Ustki/ostki hamza (U+0654/0655) — harf.
  String letters(String s) => s.replaceAll(
    RegExp('[\u0610-\u061A\u064B-\u0653\u0656-\u065F\u0670\u06D4\u06D6-\u06ED]'),
    '',
  );

  test('Ko\'rsatish qatlami 6236 oyatda birorta harfni o\'zgartirmaydi', () {
    expect(verses.length, 6236);
    for (final v in verses) {
      expect(letters(quranDisplayText(v)), letters(v));
    }
  });

  test('Harakatsiz ko\'rinishda ham harflar, jumladan hamza, o\'zgarmaydi', () {
    var hamza = 0;
    for (final v in verses) {
      final plain = withoutHarakat(quranDisplayText(v));
      expect(plain, letters(v));
      hamza += '\u0654'.allMatches(plain).length;
    }
    expect(hamza, greaterThan(300));
  });

  test('Diyanetga xos kodlar ekranga chiqmaydi', () {
    for (final v in verses) {
      expect(
        RegExp('[\u06EA\u06EB\u06EC\u06D4\u06DF\u06E0\u06E2\u06D7]')
            .hasMatch(quranDisplayText(v)),
        false,
        reason: v,
      );
    }
  });

  test('Sakta faqat 4 o\'rinda qoladi', () {
    final n = verses.where((v) => quranDisplayText(v).contains('\u06DC'));
    expect(n.length, 4);
  });

  test('Harakatlar soni: kasra yo\'qolmaydi', () {
    int count(String s, List<int> set) => s.runes.where(set.contains).length;
    for (final v in verses) {
      expect(
        count(quranDisplayText(v), [0x650, 0x656]),
        count(v, [0x650, 0x656, 0x6EA]),
      );
      expect(
        count(quranDisplayText(v), [0x64F, 0x657]),
        count(v, [0x64F, 0x657]),
      );
    }
  });

  test('114 ta o\'zbekcha sura nomi, takrorsiz', () {
    expect(uzbekSurahNames.toSet().length, 114);
    expect(medinanSurahs.length, 28);
  });
}
