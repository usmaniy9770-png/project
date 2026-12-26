import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/services/location_settings.dart';
import 'package:hidayat/core/services/notify_settings.dart';
import 'package:hidayat/core/data/quran_repository.dart';
import 'package:hidayat/core/util/app_clock.dart';
import 'package:hidayat/features/home/home_screen.dart';
import 'package:hidayat/features/prayer_times/prayer_times_screen.dart';
import 'package:hidayat/features/quran/quran_store.dart';
import 'package:hidayat/shell/main_shell.dart';
import 'package:hidayat/shell/more_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'shot.dart';

const _shell = MainShell();

Future<void> _scroll(WidgetTester t, [double dy = -600]) =>
    t.drag(find.byType(Scrollable).first, Offset(0, dy));

Future<void> _tab(WidgetTester t, String label) =>
    t.tap(find.bySemanticsLabel(label).last);

/// Katta shriftda yorliq ko'rinmaydi, semantikada qoladi.
Future<void> _prayer(WidgetTester t) => _tab(t, 'Namoz');
Future<void> _more(WidgetTester t) => _tab(t, 'Ko\'proq');

/// Bildirishnoma yoqilgan, joy — Ankara; test tugagach asl holatga qaytadi.
Future<void> _ankaraWithNotify(WidgetTester t) async {
  await t.runAsync(() async {
    await PlaceSettings.instance.setPlace('ankara');
    await NotifySettings.instance.setEnabled(true);
  });
  addTearDown(() async {
    await PlaceSettings.instance.setPlace('toshkent');
    await NotifySettings.instance.setEnabled(false);
  });
  await t.pump();
}

void main() {
  testWidgets('home', (t) => shot(t, 'home', _shell));
  testWidgets(
    'home bottom',
    (t) => shot(t, 'home_bottom', _shell, act: _scroll),
  );
  testWidgets('home 320', (t) => shot(t, 'home_320', _shell, size: small));
  testWidgets(
    'home 320 x2',
    (t) => shot(t, 'home_320_x2', _shell, size: small, textScale: 2),
  );
  testWidgets(
    'home 320 x2 b',
    (t) => shot(
      t,
      'home_320_x2_b',
      _shell,
      size: small,
      textScale: 2,
      act: _scroll,
    ),
  );
  testWidgets(
    'home 320 x2 c',
    (t) => shot(
      t,
      'home_320_x2_c',
      _shell,
      size: small,
      textScale: 2,
      act: (t) => _scroll(t, -1200),
    ),
  );
  testWidgets('home x1.3', (t) => shot(t, 'home_x13', _shell, textScale: 1.3));
  testWidgets(
    'home landscape',
    (t) => shot(t, 'home_land', _shell, size: landscape),
  );
  testWidgets(
    'home landscape x2',
    (t) => shot(t, 'home_land_x2', _shell, size: landscape, textScale: 2),
  );
  testWidgets(
    'home tablet',
    (t) => shot(t, 'home_tablet', _shell, size: tablet),
  );

  testWidgets('home continue', (t) async {
    SharedPreferences.setMockInitialValues({});
    await QuranStore.instance.setLast(const VerseRef(2, 255));
    await shot(t, 'home_continue', _shell, act: (t) => _scroll(t, -220));
  });

  // Tong oldi: keyingisi — quyosh chiqishi (namoz emas); tun: ertangi Bomdod.
  Widget at(DateTime d, Widget child) => Builder(
    builder: (_) {
      AppClock.override = () => d;
      return child;
    },
  );
  testWidgets(
    'home sunrise',
    (t) => shot(
      t,
      'home_sunrise',
      at(DateTime.utc(2026, 12, 14, 1, 40), const Scaffold(body: HomeScreen())),
    ),
  );
  testWidgets(
    'home night',
    (t) => shot(
      t,
      'home_night',
      at(DateTime.utc(2026, 12, 14, 16, 0), const Scaffold(body: HomeScreen())),
    ),
  );
  testWidgets(
    'home location sheet',
    (t) => shot(
      t,
      'home_location',
      _shell,
      act: (t) => t.tap(find.text('O\'zgartirish')),
    ),
  );

  testWidgets('prayer', (t) => shot(t, 'prayer', _shell, act: _prayer));
  testWidgets(
    'prayer bottom',
    (t) => shot(
      t,
      'prayer_bottom',
      _shell,
      act: (t) async {
        await _prayer(t);
        await settle(t);
        await t.drag(find.text('Xufton').last, const Offset(0, -400));
      },
    ),
  );
  testWidgets(
    'prayer 320',
    (t) => shot(t, 'prayer_320', _shell, size: small, act: _prayer),
  );
  testWidgets(
    'prayer 320 x2',
    (t) => shot(
      t,
      'prayer_320_x2',
      _shell,
      size: small,
      textScale: 2,
      act: _prayer,
    ),
  );
  testWidgets(
    'prayer 320 x2 b',
    (t) => shot(
      t,
      'prayer_320_x2_b',
      const PrayerTimesScreen(),
      size: small,
      textScale: 2,
      act: (t) => _scroll(t, -1100),
    ),
  );
  testWidgets(
    'prayer landscape',
    (t) => shot(t, 'prayer_land', _shell, size: landscape, act: _prayer),
  );
  testWidgets(
    'prayer landscape x2',
    (t) => shot(
      t,
      'prayer_land_x2',
      _shell,
      size: landscape,
      textScale: 2,
      act: _prayer,
    ),
  );
  testWidgets(
    'prayer tablet',
    (t) => shot(t, 'prayer_tablet', _shell, size: tablet, act: _prayer),
  );
  testWidgets(
    'prayer other day',
    (t) => shot(
      t,
      'prayer_tomorrow',
      const PrayerTimesScreen(),
      act: (t) => t.tap(find.byTooltip('Keyingi kun')),
    ),
  );
  testWidgets(
    'prayer night',
    (t) => shot(
      t,
      'prayer_night',
      at(DateTime.utc(2026, 12, 14, 16, 0), const PrayerTimesScreen()),
    ),
  );
  for (final (n, s, x) in [
    ('', phone, 1.0),
    ('_320_x2', small, 2.0),
    ('_land', landscape, 1.0),
  ]) {
    testWidgets(
      'prayer settings$n',
      (t) => shot(
        t,
        'prayer_settings$n',
        const PrayerTimesScreen(),
        size: s,
        textScale: x,
        act: (t) => t.tap(find.byTooltip('Vaqt sozlamalari')),
      ),
    );
  }

  for (final (n, s, x) in [
    ('', phone, 1.0),
    ('_320_x2', small, 2.0),
  ]) {
    testWidgets(
      'prayer settings notify$n',
      (t) => shot(
        t,
        'prayer_settings_notify$n',
        const PrayerTimesScreen(),
        size: s,
        textScale: x,
        act: (t) async {
          await _ankaraWithNotify(t);
          await t.tap(find.byTooltip('Vaqt sozlamalari'));
        },
      ),
    );
    testWidgets(
      'prayer settings advanced$n',
      (t) => shot(
        t,
        'prayer_settings_advanced$n',
        const PrayerTimesScreen(),
        size: s,
        textScale: x,
        act: (t) async {
          await _ankaraWithNotify(t);
          await t.tap(find.byTooltip('Vaqt sozlamalari'));
          await settle(t);
          await t.ensureVisible(find.text('Qo\'shimcha'));
          await t.tap(find.text('Qo\'shimcha'));
          await settle(t);
          await t.ensureVisible(find.text('Xufton').last);
          await settle(t);
        },
      ),
    );
  }

  testWidgets(
    'prayer settings dropdown',
    (t) => shot(
      t,
      'prayer_settings_dropdown',
      const PrayerTimesScreen(),
      act: (t) async {
        await _ankaraWithNotify(t);
        await t.tap(find.byTooltip('Vaqt sozlamalari'));
        await settle(t);
        await t.tap(find.byTooltip('Oldindan eslatma'));
        await settle(t);
      },
    ),
  );

  testWidgets(
    'qibla tab',
    (t) =>
        shot(t, 'shell_qibla', _shell, act: (t) => t.tap(find.text('Qibla'))),
  );

  testWidgets('more', (t) => shot(t, 'more', _shell, act: _more));
  testWidgets(
    'more 320 x2',
    (t) =>
        shot(t, 'more_320_x2', _shell, size: small, textScale: 2, act: _more),
  );
  testWidgets(
    'more landscape',
    (t) => shot(t, 'more_land', _shell, size: landscape, act: _more),
  );
  testWidgets(
    'more tablet',
    (t) => shot(t, 'more_tablet', _shell, size: tablet, act: _more),
  );
  for (final (n, s, x) in [('', phone, 1.0), ('_320_x2', small, 2.0)]) {
    testWidgets(
      'about$n',
      (t) => shot(
        t,
        'about$n',
        _shell,
        size: s,
        textScale: x,
        act: (t) async {
          await _more(t);
          await settle(t);
          final about = find.text('Ilova haqida');
          await t.scrollUntilVisible(
            about,
            200,
            scrollable: find
                .descendant(
                  of: find.byType(MoreScreen),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await settle(t);
          await t.tap(about);
        },
      ),
    );
  }
}
