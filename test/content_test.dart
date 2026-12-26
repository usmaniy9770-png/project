import 'dart:io';

import 'package:adhan/adhan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/quran_repository.dart';
import 'package:hidayat/core/services/place.dart';
import 'package:hidayat/core/services/prayer_service.dart';
import 'package:hidayat/features/asmaul_husna/asmaul_husna_data.dart';
import 'package:hidayat/features/duas/duas_view.dart';

QuranRepository _repo() => QuranRepository.parse(
  File('assets/data/quran.json').readAsStringSync(),
  File('assets/data/juz.json').readAsStringSync(),
);

void main() {
  test('Qur\'on to\'liq: 114 sura, 6236 oyat, 30 juz', () {
    final r = _repo();
    expect(r.surahs.length, 114);
    expect(r.totalVerses, 6236);
    expect(r.surah(2).verseCount, 286);
    expect(r.surah(114).verseCount, 6);
    expect(r.juzStarts.length, 30);
    expect(r.juzOf(const VerseRef(1, 1)), 1);
    expect(r.juzOf(const VerseRef(114, 6)), 30);
    expect(r.juzOf(const VerseRef(2, 142)), 2);
  });

  test('Duolar havolalari mavjud oyatlarga ishora qiladi', () {
    final r = _repo();
    for (final d in quranicDuas) {
      for (final ref in d.refs) {
        expect(
          ref.verse <= r.surah(ref.surah).verseCount,
          true,
          reason: ref.key,
        );
        expect(r.verseText(ref).isNotEmpty, true);
      }
    }
  });

  test('Asmaul Husna: 99 ta', () {
    expect(asmaulHusna.length, 99);
  });

  test('Namoz vaqtlari: Toshkent, 6 ta vaqt tartib bilan', () {
    final p = Places.byId('toshkent');
    final e = PrayerService.forDay(
      p,
      DateTime(2026, 6, 21),
      CalculationMethod.muslim_world_league,
      Madhab.hanafi,
    );
    expect(e.length, 6);
    for (var i = 1; i < e.length; i++) {
      expect(e[i].instant.isAfter(e[i - 1].instant), true);
    }
    // Toshkentda iyun oxirida peshin ~12:30 atrofida (UTC+5)
    final dhuhr = int.parse(e[2].clock.substring(0, 2));
    expect(dhuhr, inInclusiveRange(12, 13));
  });
}
