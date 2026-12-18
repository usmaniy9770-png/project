import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/quran_repository.dart';

void main() {
  test('lotincha o\'qilishi har bir oyat uchun bor va tartibi mos', () {
    final repo = QuranRepository.parse(
      File('assets/data/quran.json').readAsStringSync(),
      File('assets/data/juz.json').readAsStringSync(),
      File('assets/data/quran_translit.json').readAsStringSync(),
    );
    for (final s in repo.surahs) {
      expect(s.translit.length, s.verseCount, reason: 'sura ${s.number}');
      expect(s.translit.every((t) => t.trim().isNotEmpty), isTrue);
    }
    expect(
      repo.verseTranslit(const VerseRef(1, 1)),
      'Bismillahir rahmanir rahim.',
    );
    expect(repo.verseTranslit(const VerseRef(112, 1)), 'Kul huvallahu ehad.');
  });

  test('translit berilmasa null qaytaradi', () {
    final repo = QuranRepository.parse(
      File('assets/data/quran.json').readAsStringSync(),
      File('assets/data/juz.json').readAsStringSync(),
    );
    expect(repo.verseTranslit(const VerseRef(1, 1)), isNull);
  });
}
