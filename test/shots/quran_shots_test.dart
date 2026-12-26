// Qur'on moduli ekran tasvirlari: ro'yxatlar, o'qish ekrani, oynalar, holatlar.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/quran_repository.dart';
import 'package:hidayat/features/quran/quran_view.dart';
import 'package:hidayat/features/quran/surah_reader_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../quran_module_test.dart' show resetQuran, testRepo;
import 'shot.dart';

const _marks = ['2:255@1765688640000', '36:1@1765002240000', '112:1'];

void main() {
  void s(
    String name,
    Widget Function() child, {
    Size size = phone,
    double scale = 1,
    Map<String, Object> prefs = const {},
    Future<void> Function(WidgetTester t)? act,
  }) => testWidgets(name, (t) async {
    await t.runAsync(() => resetQuran(prefs));
    await shot(
      t,
      'quran_$name',
      child(),
      size: size,
      textScale: scale,
      prefs: prefs,
      act: act,
    );
  });

  Widget view() => QuranView(loader: () async => testRepo);
  Widget reader(int surah, int verse) =>
      SurahReaderScreen(repo: testRepo, start: VerseRef(surah, verse));
  Future<void> tapText(WidgetTester t, String text) =>
      t.tap(find.text(text).last);
  Future<void> tip(WidgetTester t, String text) =>
      t.tap(find.byTooltip(text).last);

  const last = {'quran.last': '2:255'};
  const marked = {'quran.last': '2:255', 'quran.bookmarks': _marks};
  const mushaf = {'quran.mushaf': true};

  // Ro'yxatlar
  s('list', view, prefs: last);
  s('list_320_x2', view, prefs: last, size: small, scale: 2);
  s('list_land', view, prefs: last, size: landscape);
  s('list_tablet', view, prefs: last, size: tablet);
  s('juz', view, act: (t) => tapText(t, 'Juzlar'));
  s('marks', view, prefs: marked, act: (t) => tip(t, 'Xatcho\'plar'));
  s(
    'marks_320_x2',
    view,
    prefs: marked,
    size: small,
    scale: 2,
    act: (t) => tip(t, 'Xatcho\'plar'),
  );
  s(
    'marks_undo',
    view,
    prefs: marked,
    act: (t) async {
      await tip(t, 'Xatcho\'plar');
      await settle(t);
      await t.tap(find.byTooltip('Xatcho\'pni o\'chirish').first);
    },
  );
  s('marks_empty', view, act: (t) => tip(t, 'Xatcho\'plar'));
  s(
    'marks_empty_land',
    view,
    size: landscape,
    act: (t) => tip(t, 'Xatcho\'plar'),
  );
  Future<void> Function(WidgetTester) search(String q) => (t) async {
    await tip(t, 'Sura qidirish');
    await settle(t);
    await t.enterText(find.byType(TextField), q);
  };
  s('search', view, act: search('mo'));
  s('search_empty', view, act: search('xyz'));
  s('search_empty_320_x2', view, size: small, scale: 2, act: search('xyz'));
  s(
    'loading',
    () => QuranView(
      // Hech qachon tugamaydigan yuklash (osilgan taymersiz).
      loader: () => Completer<QuranRepository>().future,
    ),
    act: (t) => t.pump(const Duration(milliseconds: 300)),
  );
  s('error', () => QuranView(loader: () async => throw 'x'));
  s(
    'error_320_x2',
    () => QuranView(loader: () async => throw 'x'),
    size: small,
    scale: 2,
  );

  // O'qish: oyat rejimi
  s('r_fotiha', () => reader(1, 1));
  s('r_baqara', () => reader(2, 1));
  s('r_tavba', () => reader(9, 1));
  s('r_baqara255', () => reader(2, 255), prefs: marked);
  s('r_white', () => reader(36, 1), prefs: const {'quran.surface': 'white'});
  s(
    'r_night',
    () => reader(2, 255),
    prefs: const {'quran.surface': 'night', 'quran.bookmarks': _marks},
  );
  s(
    'r_end',
    () => reader(2, 286),
    act: (t) async {
      await t.drag(find.byType(Scaffold), const Offset(0, -3000));
    },
  );
  s('r_last', () => reader(114, 6));
  s(
    'r_hidden',
    () => reader(2, 5),
    act: (t) async {
      await t.drag(find.byType(Scaffold), const Offset(0, -400));
    },
  );
  s('r_noharakat', () => reader(1, 1), prefs: const {'quran.harakat': false});
  s('r_40', () => reader(2, 282), prefs: const {'quran.fontSize': 40.0});
  s('r_320_x2', () => reader(2, 1), size: small, scale: 2);
  s(
    'r_320_x2_marked',
    () => reader(2, 255),
    size: small,
    scale: 2,
    prefs: marked,
  );
  s('r_land', () => reader(2, 1), size: landscape);
  s('r_tablet', () => reader(2, 1), size: tablet);

  // Mushaf rejimi
  s('m_fotiha', () => reader(1, 1), prefs: mushaf);
  s('m_baqara', () => reader(2, 1), prefs: mushaf);
  s('m_255', () => reader(2, 255), prefs: {...marked, ...mushaf});
  s(
    'm_night',
    () => reader(2, 255),
    prefs: {...marked, ...mushaf, 'quran.surface': 'night'},
  );
  s('m_320_x2', () => reader(2, 5), prefs: mushaf, size: small, scale: 2);
  s('m_tablet', () => reader(2, 1), prefs: mushaf, size: tablet);

  // Oynalar
  Future<void> picker(WidgetTester t) => tapText(t, 'Sura tanlash');
  s('picker', () => reader(2, 1), act: picker);
  s(
    'picker_error',
    () => reader(2, 1),
    act: (t) async {
      await picker(t);
      await settle(t);
      await t.enterText(find.byType(TextField).last, '300');
      await tapText(t, 'O\'tish');
    },
  );
  s(
    'picker_empty',
    () => reader(2, 1),
    act: (t) async {
      await picker(t);
      await settle(t);
      await t.enterText(find.byType(TextField).first, 'xyz');
    },
  );
  s('picker_320_x2', () => reader(2, 1), size: small, scale: 2, act: picker);
  s('picker_land', () => reader(2, 1), size: landscape, act: picker);
  Future<void> settings(WidgetTester t) => tip(t, 'O\'qish sozlamalari');
  s('settings', () => reader(2, 1), act: settings);
  s(
    'settings_night',
    () => reader(2, 1),
    prefs: const {'quran.surface': 'night', 'quran.fontSize': 40.0},
    act: settings,
  );
  s(
    'settings_320_x2',
    () => reader(2, 1),
    size: small,
    scale: 2,
    act: settings,
  );
  s('settings_land', () => reader(2, 1), size: landscape, act: settings);
  s(
    'verse_sheet',
    () => reader(2, 255),
    act: (t) async {
      await t.longPress(find.text(testRepo.verseText(const VerseRef(2, 255))));
    },
  );
  s(
    'verse_sheet_320_x2',
    () => reader(2, 255),
    size: small,
    scale: 2,
    act: (t) => tip(t, '255-oyat amallari'),
  );
  s(
    'verse_sheet_land',
    () => reader(2, 255),
    size: landscape,
    act: (t) => tip(t, '255-oyat amallari'),
  );
  s(
    'toast',
    () => reader(2, 255),
    act: (t) => tip(t, '255-oyatga xatcho\'p qo\'shish'),
  );
}
