import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/app_prefs.dart';
import 'package:hidayat/core/data/quran_repository.dart';
import 'package:hidayat/core/data/quran_text.dart';
import 'package:hidayat/core/theme/app_theme.dart';
import 'package:hidayat/features/quran/mushaf_text.dart';
import 'package:hidayat/features/quran/quran_search.dart';
import 'package:hidayat/features/quran/quran_store.dart';
import 'package:hidayat/features/quran/quran_view.dart';
import 'package:hidayat/features/quran/reader_settings.dart';
import 'package:hidayat/features/quran/surah_reader_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

final testRepo = QuranRepository.parse(
  File('assets/data/quran.json').readAsStringSync(),
  File('assets/data/juz.json').readAsStringSync(),
);

/// Xotira va yagona nusxalarni berilgan boshlang'ich holatga keltiradi.
Future<void> resetQuran([Map<String, Object> prefs = const {}]) async {
  SharedPreferences.setMockInitialValues(prefs);
  await (await AppPrefs.instance).reload();
  QuranStore.instance.reset();
  ReaderSettings.instance.reset();
  await QuranStore.instance.ensureLoaded();
  await ReaderSettings.instance.ensureLoaded();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final store = QuranStore.instance;
  final deviceCalls = <MethodCall>[];

  // Haqiqiy shriftsiz o'lchamlar soxta bo'ladi (har harf to'liq kvadrat).
  setUpAll(() async {
    for (final (name, path) in [
      ('Inter', 'assets/fonts/Inter.ttf'),
      ('Amiri', 'assets/fonts/Amiri-Regular.ttf'),
    ]) {
      await (FontLoader(name)..addFont(
            Future.value(ByteData.sublistView(File(path).readAsBytesSync())),
          ))
          .load();
    }
  });

  setUp(() {
    deviceCalls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('uz.hidayat/device'), (
          c,
        ) async {
          deviceCalls.add(c);
          return null;
        });
  });

  Future<void> open(
    WidgetTester t,
    Widget child, {
    Map<String, Object> prefs = const {},
  }) async {
    await t.runAsync(() => resetQuran(prefs));
    t.view.physicalSize = const Size(360, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.light(), home: child));
    await t.pumpAndSettle();
  }

  Widget reader(int s, int v) =>
      SurahReaderScreen(repo: testRepo, start: VerseRef(s, v));
  Finder verse(int s, int v) => find.text(testRepo.verseText(VerseRef(s, v)));
  Finder enabled(String tip) => find.byWidgetPredicate(
    (w) => w is IconButton && w.tooltip == tip && w.onPressed != null,
  );

  group('Qidiruv', () {
    List<int> q(String s) =>
        searchSurahs(testRepo.surahs, s).map((e) => e.number).toList();

    test('raqam', () {
      expect(q('114'), [114]);
      expect(q('36'), [36]);
      expect(q('11').first, 11);
      expect(q('115'), isEmpty);
    });

    test('o\'zbekcha va manbadagi nom, katta-kichik harf', () {
      expect(q('BAQARA'), [2]);
      expect(q('baqarah'), [2]);
      expect(q('al-baqarah'), [2]);
      expect(q('ya-sin'), [36]);
      expect(q('yosin'), [36]);
      expect(q('oli imron'), [3]);
    });

    test('tutuq belgisining har xil yozilishi bir xil natija beradi', () {
      for (final a in ["'", '\u02BB', '\u02BC', '\u2018', '\u2019', '`', '']) {
        expect(q('mo${a}minun'), [23], reason: a);
        expect(q('g${a}ofir'), [40], reason: a);
      }
    });

    test('bo\'sh so\'rov — hammasi, topilmasa — bo\'sh', () {
      expect(q('  ').length, 114);
      expect(q('xyz'), isEmpty);
      expect(q("'"), isEmpty);
    });
  });

  group('Xatcho\'plar', () {
    Future<List<String>?> saved() async =>
        (await AppPrefs.instance).getStringList('quran.bookmarks');

    test(
      'eski yozuv o\'qiladi va saqlab qolinadi, buzug\'i tashlanadi',
      () async {
        await resetQuran({
          'quran.bookmarks': ['2:255', 'buzuq', '115:1', '36:1@1765688640000'],
          'quran.last': '18:10',
        });
        expect(store.last, const VerseRef(18, 10));
        expect(store.bookmarks, const [VerseRef(2, 255), VerseRef(36, 1)]);
        expect(store.marks[0].savedAt, null);
        expect(store.marks[1].savedAt!.millisecondsSinceEpoch, 1765688640000);

        await store.addBookmark(const VerseRef(1, 1));
        final raw = await saved();
        expect(raw!.first, startsWith('1:1@'));
        expect(raw.skip(1), ['2:255', '36:1@1765688640000']);
      },
    );

    test('saqlanadi; bekor qilish joyi va sanasini qaytaradi', () async {
      await resetQuran({
        'quran.bookmarks': ['1:1', '2:2@1765688640000', '3:3'],
      });
      final removed = store.removeBookmark(const VerseRef(2, 2))!;
      await pumpEventQueue();
      expect(await saved(), ['1:1', '3:3']);
      await store.restoreBookmark(removed.$1, removed.$2);
      expect(await saved(), ['1:1', '2:2@1765688640000', '3:3']);
      await store.restoreBookmark(removed.$1, removed.$2);
      expect(store.bookmarks.length, 3);
    });

    testWidgets('surib o\'chirish va bekor qilish', (t) async {
      await open(
        t,
        QuranView(loader: () async => testRepo),
        prefs: {
          'quran.bookmarks': ['2:255@1765688640000'],
        },
      );
      await t.tap(find.byTooltip('Xatcho\'plar'));
      await t.pumpAndSettle();
      expect(find.text('Baqara, 255-oyat'), findsOneWidget);
      expect(find.textContaining('da saqlangan'), findsOneWidget);
      await t.drag(find.text('Baqara, 255-oyat'), const Offset(-340, 0));
      await t.pumpAndSettle();
      expect(store.bookmarks, isEmpty);
      expect(find.text('Xatcho\'plar yo\'q'), findsOneWidget);
      await t.tap(find.text('Bekor qilish'));
      await t.pumpAndSettle();
      expect(store.bookmarks, const [VerseRef(2, 255)]);
      expect(store.marks.single.savedAt, isNotNull);
    });

    testWidgets('tugma bilan o\'chirish (surmasdan)', (t) async {
      await open(
        t,
        QuranView(loader: () async => testRepo),
        prefs: {
          'quran.bookmarks': ['2:255', '3:8'],
        },
      );
      await t.tap(find.byTooltip('Xatcho\'plar'));
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Xatcho\'pni o\'chirish').first);
      await t.pumpAndSettle();
      expect(store.bookmarks, const [VerseRef(3, 8)]);
    });
  });

  group('Qur\'on ekrani', () {
    testWidgets('qidiruv, natijasiz holat, tozalash', (t) async {
      await open(t, QuranView(loader: () async => testRepo));
      await t.tap(find.byTooltip('Sura qidirish'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'ixlos');
      await t.pump();
      expect(find.text('Makkiy \u00B7 4 oyat'), findsOneWidget);
      await t.enterText(find.byType(TextField), 'xyz');
      await t.pump();
      expect(find.text('Sura topilmadi'), findsOneWidget);
      await t.tap(find.text('Tozalash'));
      await t.pump();
      expect(find.text('Fotiha'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Suralar'), findsOneWidget);
    });

    testWidgets('juz boshlanish oyatida ochiladi', (t) async {
      await open(t, QuranView(loader: () async => testRepo));
      await t.tap(find.text('Juzlar'));
      await t.pumpAndSettle();
      await t.tap(find.text('Baqara, 142-oyatdan'));
      await t.pumpAndSettle();
      expect(verse(2, 142), findsOneWidget);
    });

    testWidgets('xato: matn yo\'q, qayta urinish ishlaydi', (t) async {
      var n = 0;
      await open(
        t,
        QuranView(
          loader: () async {
            if (n++ == 0) throw const FormatException('x');
            return testRepo;
          },
        ),
      );
      expect(find.text('Qur\'on matnini yuklab bo\'lmadi'), findsOneWidget);
      expect(find.text('Fotiha'), findsNothing);
      await t.tap(find.text('Qayta urinish'));
      await t.pumpAndSettle();
      expect(find.text('Fotiha'), findsOneWidget);
    });

    testWidgets('to\'liq bo\'lmagan matn xato deb qaraladi', (t) async {
      final part = QuranRepository.parse(
        '[{"n":1,"name":"Al-Fatihah","ar":"x","meaning":"","v":["x"]}]',
        '[[1,1]]',
      );
      await open(t, QuranView(loader: () async => part));
      expect(find.text('Qur\'on matnini yuklab bo\'lmadi'), findsOneWidget);
    });

    testWidgets('davom ettirish kartasi saqlangan oyatni ochadi', (t) async {
      await open(
        t,
        QuranView(loader: () async => testRepo),
        prefs: {'quran.last': '2:255'},
      );
      await t.tap(find.text('Baqara, 255-oyat'));
      await t.pumpAndSettle();
      expect(verse(2, 255), findsOneWidget);
    });
  });

  group('O\'qish ekrani', () {
    testWidgets('berilgan oyat panel ostida ochiladi, o\'qilgan joy o\'zgarmaydi', (
      t,
    ) async {
      await open(t, reader(2, 255), prefs: {'quran.last': '18:50'});
      final y = t.getTopLeft(verse(2, 255)).dy;
      // panel (58) + raqam qatori (12 + 48) + yozuvga mos bo'shliq
      expect(y, inInclusiveRange(58 + 64, 58 + 78));
      expect(find.textContaining('255-oyat \u00B7 3-juz'), findsOneWidget);
      await t.pump(const Duration(seconds: 1));
      expect(store.last, const VerseRef(18, 50));
      await t.drag(find.byType(ScrollablePositionedList), const Offset(0, -30));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(store.last, const VerseRef(2, 255));
      expect((await AppPrefs.instance).getString('quran.last'), '2:255');
    });

    testWidgets('ro\'yxatdan ochilgan sura darhol saqlanadi', (t) async {
      await open(
        t,
        QuranView(loader: () async => testRepo),
        prefs: {'quran.last': '18:50'},
      );
      await t.tap(find.text('Fotiha'));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(store.last, const VerseRef(1, 1));
    });

    testWidgets('mushaf: qator o\'rtasida boshlangan oyat orqaga surilmaydi', (
      t,
    ) async {
      await open(t, reader(2, 255), prefs: {'quran.mushaf': true});
      await t.drag(find.byType(ScrollablePositionedList), const Offset(0, -21));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(store.last, const VerseRef(2, 255));
    });

    testWidgets('mushaf rejimida ham aynan shu oyatda ochiladi', (t) async {
      await open(t, reader(2, 255), prefs: {'quran.mushaf': true});
      final i = mushafChunks(testRepo.surah(2).verses)
          .indexWhere((c) => c.last >= 255);
      final c = mushafChunks(testRepo.surah(2).verses)[i];
      final chunk = find.byWidgetPredicate(
        (w) => w is MushafChunk && w.first == c.first,
      );
      final w = t.widget<MushafChunk>(chunk);
      final dy = MushafLayout(
        first: c.first,
        texts: w.texts,
        style: w.style,
        markerColor: Colors.black,
      ).topOf(255, 320);
      expect(dy, greaterThan(0));
      expect(t.getTopLeft(chunk).dy + dy, closeTo(58, 2));
    });

    testWidgets('aylantirish panelni yashiradi, joy kechiktirib saqlanadi', (
      t,
    ) async {
      await open(t, reader(2, 1), prefs: {'quran.last': '2:1'});
      await t.pump(const Duration(seconds: 1));
      await t.drag(
        find.byType(ScrollablePositionedList),
        const Offset(0, -900),
      );
      await t.pump(const Duration(milliseconds: 100));
      expect(store.last, const VerseRef(2, 1));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      expect(store.last!.verse, greaterThan(1));
      expect(t.getSize(find.byType(AnimatedAlign).first).height, 0);
      await t.tapAt(const Offset(180, 400));
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byType(AnimatedAlign).first).height,
        greaterThan(56),
      );
      await t.drag(
        find.byType(ScrollablePositionedList),
        const Offset(0, -300),
      );
      await t.pumpAndSettle();
      await t.drag(find.byType(ScrollablePositionedList), const Offset(0, 100));
      await t.pumpAndSettle();
      expect(
        t.getSize(find.byType(AnimatedAlign).first).height,
        greaterThan(56),
      );
    });

    testWidgets('oldingi/keyingi: 1 va 114 da to\'xtaydi', (t) async {
      await open(t, reader(1, 1));
      expect(enabled('Oldingi sura yo\'q'), findsNothing);
      expect(find.byTooltip('Oldingi sura yo\'q'), findsOneWidget);
      await t.tap(find.byTooltip('Keyingi sura: Baqara'));
      await t.pumpAndSettle();
      expect(find.textContaining('2-sura'), findsOneWidget);
      await t.tap(find.byTooltip('Oldingi sura: Fotiha'));
      await t.pumpAndSettle();
      expect(find.textContaining('1-sura'), findsOneWidget);

      await open(t, const SizedBox());
      await open(t, reader(114, 1));
      expect(enabled('Keyingi sura yo\'q'), findsNothing);
      expect(find.byTooltip('Keyingi sura yo\'q'), findsOneWidget);
      expect(enabled('Oldingi sura: Falaq'), findsOneWidget);
    });

    testWidgets('basmala: 1 da takrorlanmaydi, 9 da yo\'q, 2 da bor', (
      t,
    ) async {
      const key = ValueKey('basmala');
      final basmala = testRepo.verseText(const VerseRef(1, 1));
      await open(t, reader(1, 1));
      expect(find.byKey(key), findsNothing);
      expect(find.text(basmala), findsOneWidget);
      await open(t, const SizedBox());
      await open(t, reader(2, 1));
      expect(t.widget<Text>(find.byKey(key)).data, basmala);
      await open(t, const SizedBox());
      await open(t, reader(9, 1));
      expect(find.byKey(key), findsNothing);
      expect(find.text(basmala), findsNothing);
    });

    testWidgets('uzoq bosish: xatcho\'p, bekor qilish, nusxa, ulashish', (
      t,
    ) async {
      String? clip;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (c) async {
          if (c.method == 'Clipboard.setData') {
            clip = (c.arguments as Map)['text'] as String;
          }
          return null;
        },
      );
      await open(t, reader(112, 1));
      await t.longPress(verse(112, 2));
      await t.pumpAndSettle();
      await t.tap(find.text('Xatcho\'p qo\'shish'));
      await t.pumpAndSettle();
      expect(store.bookmarks, const [VerseRef(112, 2)]);
      expect(find.text('Xatcho\'p qo\'yilgan'), findsOneWidget);
      await t.tap(find.text('Bekor qilish'));
      await t.pumpAndSettle();
      expect(store.bookmarks, isEmpty);

      final expected =
          '${testRepo.verseText(const VerseRef(112, 2))}\nIxlos, 2-oyat';
      await t.tap(find.byTooltip('2-oyat amallari'));
      await t.pumpAndSettle();
      await t.tap(find.text('Nusxalash'));
      await t.pumpAndSettle();
      expect(clip, expected);

      await t.tap(find.byTooltip('2-oyat amallari'));
      await t.pumpAndSettle();
      await t.tap(find.text('Ulashish'));
      await t.pumpAndSettle();
      final share = deviceCalls.singleWhere((c) => c.method == 'share');
      expect(share.arguments, expected);
    });

    testWidgets('mushafda uzoq bosish to\'g\'ri oyatni tanlaydi', (t) async {
      await open(t, reader(112, 1), prefs: {'quran.mushaf': true});
      final r = t.getRect(find.byType(MushafChunk));
      await t.longPressAt(r.topRight + const Offset(-12, 30));
      await t.pumpAndSettle();
      expect(find.text('Ixlos, 1-oyat'), findsOneWidget);
      Navigator.pop(t.element(find.text('Ixlos, 1-oyat')));
      await t.pumpAndSettle();
      await t.longPressAt(r.bottomRight + const Offset(-12, -30));
      await t.pumpAndSettle();
      expect(find.text('Ixlos, 4-oyat'), findsOneWidget);
    });

    testWidgets('oyatga o\'tish: chegara xatosi va o\'tish', (t) async {
      await open(t, reader(2, 1));
      await t.tap(find.text('Sura tanlash'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).last, '287');
      await t.tap(find.text('O\'tish'));
      await t.pump();
      expect(find.text('1 dan 286 gacha raqam kiriting'), findsOneWidget);
      await t.enterText(find.byType(TextField).last, '255');
      await t.tap(find.text('O\'tish'));
      await t.pumpAndSettle();
      expect(verse(2, 255), findsOneWidget);
    });

    testWidgets('sura tanlash oynasida qidirib ochish', (t) async {
      await open(t, reader(2, 1));
      await t.tap(find.text('Sura tanlash'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField).first, 'kahf');
      await t.pump();
      await t.tap(find.text('Kahf'));
      await t.pumpAndSettle();
      expect(find.textContaining('18-sura'), findsOneWidget);
    });

    testWidgets('sozlamalar saqlanadi; ekran yoniqligi chiqishda qaytariladi', (
      t,
    ) async {
      await open(t, reader(1, 1));
      await t.tap(find.byTooltip('O\'qish sozlamalari'));
      await t.pumpAndSettle();
      await t.tap(find.text('34'));
      await t.tap(find.text('Mushaf'));
      await t.tap(find.text('Tungi'));
      await t.pump();
      await t.ensureVisible(find.text('Ekranni o\'chirmaslik'));
      await t.pumpAndSettle();
      await t.tap(find.text('Harakat (tashkil)'));
      await t.tap(find.text('Ekranni o\'chirmaslik'));
      await t.pumpAndSettle();
      final p = await AppPrefs.instance;
      expect(p.getDouble('quran.fontSize'), 34);
      expect(p.getBool('quran.mushaf'), true);
      expect(p.getString('quran.surface'), 'night');
      expect(p.getBool('quran.harakat'), false);
      expect(p.getBool('quran.keepAwake'), true);
      expect(deviceCalls.last.arguments, true);
      final chunk = t.widget<MushafChunk>(find.byType(MushafChunk));
      expect(
        chunk.texts.first,
        withoutHarakat(testRepo.verseText(const VerseRef(1, 1))),
      );
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      expect(deviceCalls.last.arguments, false);
    });

    testWidgets('rejim almashganda o\'qilayotgan oyat saqlanadi', (t) async {
      await open(t, reader(2, 200));
      await ReaderSettings.instance.setMushaf(true);
      await t.pumpAndSettle();
      expect(find.textContaining('200-oyat'), findsOneWidget);
      await ReaderSettings.instance.setMushaf(false);
      await t.pumpAndSettle();
      expect(verse(2, 200), findsOneWidget);
    });
  });

  test('eski shrift o\'lchami eng yaqin variantga o\'tadi', () async {
    for (final (old, now) in [
      (20.0, 26.0),
      (32.0, 30.0),
      (36.0, 34.0),
      (44.0, 40.0),
    ]) {
      await resetQuran({'quran.fontSize': old});
      expect(ReaderSettings.instance.fontSizeFor(360), now);
    }
    await resetQuran();
    expect(ReaderSettings.instance.fontSizeFor(360), 30);
    expect(ReaderSettings.instance.fontSizeFor(320), 26);
  });

  group('Mushaf matni', () {
    test('bo\'laklar hamma oyatni bir martadan, tartibda qamraydi', () {
      for (final s in testRepo.surahs) {
        var next = 1;
        for (final c in mushafChunks(s.verses)) {
          expect(c.first, next);
          expect(c.last, greaterThanOrEqualTo(c.first));
          next = c.last + 1;
        }
        expect(next, s.verseCount + 1);
      }
    });

    test('oyat matni o\'zgarmaydi; raqam belgisi arabcha', () {
      final l = MushafLayout(
        first: 254,
        texts: testRepo.surah(2).verses.sublist(253, 255),
        style: const TextStyle(),
        markerColor: Colors.black,
      );
      final plain = l.span.toPlainText(includeSemanticsLabels: false);
      expect(plain, contains(testRepo.verseText(const VerseRef(2, 255))));
      expect(plain, endsWith('\u06DD\u0662\u0665\u0665'));
      expect(l.verseAt(l.starts[1] - 2), 254);
      expect(l.verseAt(l.starts[1]), 255);
    });

    testWidgets('eng uzun so\'z longestWordEm ichida (so\'z uzilmaydi)', (
      t,
    ) async {
      await t.runAsync(() async {
        final f = FontLoader('Amiri')
          ..addFont(
            Future.value(
              ByteData.sublistView(
                File('assets/fonts/Amiri-Regular.ttf').readAsBytesSync(),
              ),
            ),
          );
        await f.load();
      });
      final words = {
        for (final s in testRepo.surahs)
          for (final v in s.verses) ...v.split(' '),
      }.toList()..sort((a, b) => b.length - a.length);
      var max = 0.0;
      for (final w in words.take(3000)) {
        final p = TextPainter(
          text: TextSpan(
            text: w,
            style: ayahStyle(100, const Color(0xFF000000)),
          ),
          textDirection: TextDirection.rtl,
        )..layout();
        if (p.width > max) max = p.width;
        p.dispose();
      }
      debugPrint('eng uzun so\'z: ${max / 100} em');
      expect(max / 100, lessThan(longestWordEm));
    });
  });
}
