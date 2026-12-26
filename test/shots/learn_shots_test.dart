import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/data/app_prefs.dart';
import 'package:hidayat/features/asmaul_husna/asmaul_husna_detail_screen.dart';
import 'package:hidayat/features/asmaul_husna/asmaul_husna_screen.dart';
import 'package:hidayat/features/duas/duas_screen.dart';
import 'package:hidayat/features/duas/duas_view.dart';
import 'package:hidayat/features/salah_guide/salah_guide_screen.dart';
import 'package:hidayat/features/wudu_guide/wudu_guide_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shot.dart';

List<String> _upTo(int n) => [for (var i = 0; i < n; i++) '$i'];

/// Ekran ochilishidan oldin saqlangan holatni o'rnatadi (AppPrefs bitta nusxa).
Future<void> _prefs(WidgetTester t, Map<String, Object> values) =>
    t.runAsync(() async {
      final p = await AppPrefs.instance;
      await p.clear();
      for (final e in values.entries) {
        switch (e.value) {
          case final int v:
            await p.setInt(e.key, v);
          case final double v:
            await p.setDouble(e.key, v);
          case final List<String> v:
            await p.setStringList(e.key, v);
        }
      }
    });

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pump();
  await t.tap(f);
  await settle(t);
}

Future<void> Function(WidgetTester) _search(String tooltip, String q) =>
    (t) async {
      await _tap(t, find.byTooltip(tooltip));
      await t.enterText(find.byType(TextField), q);
    };

Future<void> _scroll(WidgetTester t, double dy) async {
  await t.drag(find.byType(Scrollable).last, Offset(0, -dy));
  await settle(t);
}

void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  void s(
    String name,
    Widget w, {
    Size size = phone,
    double x = 1,
    Map<String, Object> prefs = const {},
    Future<void> Function(WidgetTester)? act,
  }) => testWidgets(name, (t) async {
    await _prefs(t, prefs);
    await shot(t, 'learn_$name', w, size: size, textScale: x, act: act);
  });

  // --- Asmaul Husna
  const asma = AsmaulHusnaScreen();
  s('asma_list', asma);
  s(
    'asma_list_long',
    asma,
    act: (t) async {
      await t.scrollUntilVisible(
        find.text('Zul-Jalali val-Ikrom'),
        400,
        scrollable: find.byType(Scrollable).last,
      );
    },
  );
  s('asma_search', asma, act: _search('Ism qidirish', 'rahm'));
  s('asma_empty', asma, act: _search('Ism qidirish', 'zzz'));
  s(
    'asma_empty_320',
    asma,
    size: small,
    x: 2,
    act: _search('Ism qidirish', 'zzz'),
  );
  s('asma_list_320', asma, size: small, x: 2);
  s('asma_list_land', asma, size: landscape);
  s('asma_list_tab', asma, size: tablet);
  s('asma_detail', const AsmaulHusnaDetailScreen(initialIndex: 6));
  s('asma_detail_first', const AsmaulHusnaDetailScreen(initialIndex: 0));
  s('asma_detail_long', const AsmaulHusnaDetailScreen(initialIndex: 84));
  s(
    'asma_detail_toast',
    const AsmaulHusnaDetailScreen(initialIndex: 98),
    act: (t) => _tap(t, find.byTooltip('Nusxalash')),
  );
  s(
    'asma_detail_320',
    const AsmaulHusnaDetailScreen(initialIndex: 84),
    size: small,
    x: 2,
  );
  s(
    'asma_detail_land',
    const AsmaulHusnaDetailScreen(initialIndex: 84),
    size: landscape,
  );
  s(
    'asma_detail_tab',
    const AsmaulHusnaDetailScreen(initialIndex: 6),
    size: tablet,
  );

  // --- Duolar
  const duas = DuasScreen();
  Future<void> openDua(WidgetTester t, String title) async {
    await t.scrollUntilVisible(
      find.text(title),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await _tap(t, find.text(title));
  }

  s('duas_list', duas);
  s('duas_list_end', duas, act: (t) => _scroll(t, 2000));
  s('duas_search', duas, act: _search('Duo qidirish', 'ibrohim'));
  s('duas_empty', duas, act: _search('Duo qidirish', 'zzz'));
  s('duas_loading', DuasView(load: () => Completer<Never>().future));
  s('duas_error', DuasView(load: () async => throw StateError('test')));
  s('duas_list_320', duas, size: small, x: 2);
  s('duas_list_land', duas, size: landscape);
  s('duas_list_tab', duas, size: tablet);
  s('dua_read', duas, act: (t) => openDua(t, 'Dunyo va oxirat yaxshiligi'));
  const musa = 'Ko\'ngil kengligi va ish yengilligi';
  s('dua_read_multi', duas, act: (t) => openDua(t, musa));
  s(
    'dua_read_40',
    duas,
    prefs: {'dua.fontSize': 40.0},
    act: (t) => openDua(t, 'Xato va unutishni kechirish'),
  );
  s(
    'dua_font_sheet',
    duas,
    act: (t) async {
      await openDua(t, 'Dunyo va oxirat yaxshiligi');
      await _tap(t, find.byTooltip("Arabcha matn o'lchami"));
      await _tap(t, find.text('34'));
    },
  );
  s(
    'dua_font_sheet_320',
    duas,
    size: small,
    x: 2,
    act: (t) async {
      await openDua(t, 'Dunyo va oxirat yaxshiligi');
      await _tap(t, find.byTooltip("Arabcha matn o'lchami"));
    },
  );
  s('dua_read_320', duas, size: small, x: 2, act: (t) => openDua(t, musa));
  s(
    'dua_read_320_end',
    duas,
    size: small,
    x: 2,
    act: (t) async {
      await openDua(t, musa);
      await t.ensureVisible(find.text('Ulashish'));
    },
  );
  s('dua_read_land', duas, size: landscape, act: (t) => openDua(t, musa));
  s('dua_read_tab', duas, size: tablet, act: (t) => openDua(t, musa));

  // --- Namoz o'rgatish
  const salah = SalahGuideScreen();
  Map<String, Object> at(int n) => {
    'guide.salah.done': _upTo(n),
    'guide.salah.last': n.clamp(0, 11),
  };
  Future<void> go(WidgetTester t) => _tap(t, find.text('Davom ettirish'));

  s('salah_start', salah);
  s('salah_progress', salah, prefs: at(3));
  s('salah_progress_end', salah, prefs: at(3), act: (t) => _scroll(t, 2000));
  s('salah_all_done', salah, prefs: at(12));
  s(
    'salah_reset_dialog',
    salah,
    prefs: at(12),
    act: (t) => _tap(t, find.text('Boshidan boshlash')),
  );
  s(
    'salah_reset_toast',
    salah,
    prefs: at(12),
    act: (t) async {
      await _tap(t, find.text('Boshidan boshlash'));
      await _tap(t, find.text('Boshidan boshlash').last);
    },
  );
  s('salah_step1', salah, act: (t) => _tap(t, find.text('Boshlash')));
  s('salah_step2_table', salah, prefs: at(1), act: go);
  s('salah_step4', salah, prefs: at(3), act: go);
  s('salah_step5_surahs', salah, prefs: at(4), act: go);
  s(
    'salah_step5_surahs_end',
    salah,
    prefs: at(4),
    act: (t) async {
      await go(t);
      await t.ensureVisible(find.text('Ixlos surasi'));
    },
  );
  s('salah_step12', salah, prefs: at(11), act: go);
  s(
    'salah_step_list',
    salah,
    prefs: at(3),
    act: (t) async {
      await go(t);
      await _tap(t, find.byTooltip("Bo'limlar ro'yxati"));
    },
  );
  s(
    'salah_finished',
    salah,
    prefs: at(11),
    act: (t) async {
      await go(t);
      await _tap(t, find.text('Tugatish'));
    },
  );
  s(
    'salah_finished_partial',
    salah,
    prefs: {'guide.salah.done': _upTo(8), 'guide.salah.last': 11},
    act: (t) async {
      await go(t);
      await _tap(t, find.text('Tugatish'));
    },
  );
  s('salah_320', salah, size: small, x: 2, prefs: at(3));
  s(
    'salah_320_list',
    salah,
    size: small,
    x: 2,
    prefs: at(3),
    act: (t) => _scroll(t, 900),
  );
  s(
    'salah_step2_320',
    salah,
    size: small,
    x: 2,
    prefs: at(1),
    act: (t) async {
      await go(t);
      await t.ensureVisible(find.text('Shom'));
    },
  );
  s('salah_step4_320', salah, size: small, x: 2, prefs: at(3), act: go);
  s('salah_step12_320', salah, size: small, x: 2, prefs: at(11), act: go);
  s(
    'salah_finished_320',
    salah,
    size: small,
    x: 2,
    prefs: at(11),
    act: (t) async {
      await go(t);
      await _tap(t, find.text('Tugatish'));
    },
  );
  s(
    'salah_dialog_320',
    salah,
    size: small,
    x: 2,
    prefs: at(12),
    act: (t) => _tap(t, find.text('Boshidan boshlash')),
  );
  s('salah_land', salah, size: landscape, prefs: at(3));
  s('salah_step4_land', salah, size: landscape, prefs: at(3), act: go);
  s('salah_tab', salah, size: tablet, prefs: at(3));
  s('salah_step4_tab', salah, size: tablet, prefs: at(3), act: go);

  // --- Tahorat o'rgatish
  const wudu = WuduGuideScreen();
  s('wudu_start', wudu);
  s(
    'wudu_step',
    wudu,
    prefs: {'guide.wudu.done': _upTo(4), 'guide.wudu.last': 4},
    act: go,
  );
  s(
    'wudu_breakers',
    wudu,
    prefs: {'guide.wudu.done': _upTo(9), 'guide.wudu.last': 9},
    act: go,
  );
  s('wudu_source', wudu, act: (t) => _tap(t, find.text("Oyatni ko'rish")));
  s('wudu_320', wudu, size: small, x: 2);
  s(
    'wudu_step_land',
    wudu,
    size: landscape,
    prefs: {'guide.wudu.done': _upTo(8), 'guide.wudu.last': 8},
    act: go,
  );
}
