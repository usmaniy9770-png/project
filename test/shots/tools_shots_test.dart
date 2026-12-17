import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/services/place.dart';
import 'package:hidayat/core/util/app_clock.dart';
import 'package:hidayat/core/widgets/app_ui.dart';
import 'package:hidayat/features/calendar/calendar_screen.dart';
import 'package:hidayat/features/calendar/calendar_view.dart';
import 'package:hidayat/features/qibla/qibla_help.dart';
import 'package:hidayat/features/qibla/qibla_panel.dart';
import 'package:hidayat/features/qibla/qibla_screen.dart';
import 'package:hidayat/features/tasbeh/tasbeh_parts.dart';
import 'package:hidayat/features/tasbeh/tasbeh_screen.dart';
import 'package:material_ui/material_ui.dart';

import 'shot.dart';

Widget _qibla(QiblaReading r, {String place = 'toshkent'}) => Scaffold(
  appBar: HidayatAppBar(title: 'Qibla'),
  body: QiblaPanel(
    place: Places.byId(place),
    reading: r,
    onChangePlace: () {},
    onHelp: () {},
    onRetry: () {},
  ),
);

const _prefs27 = <String, Object>{
  'tasbeh.count': 27,
  'tasbeh.target': 33,
  'tasbeh.today': 342,
  'tasbeh.day': '2026-12-14',
};

void main() {
  // --- Qibla ---
  final qibla = <String, Widget>{
    'turn': _qibla(const QiblaReading.live(216, 15)),
    'left': _qibla(const QiblaReading.live(-40, 15)),
    'aligned': _qibla(const QiblaReading.live(240, 15)),
    'medium': _qibla(const QiblaReading.live(200, 30)),
    'low': _qibla(const QiblaReading.live(200, null)),
    'starting': _qibla(const QiblaReading.starting()),
    'nosensor': _qibla(const QiblaReading.noSensor()),
    'makka': _qibla(const QiblaReading.live(20, 15), place: 'makka'),
  };
  for (final e in qibla.entries) {
    testWidgets('qibla ${e.key}', (t) => shot(t, 'qibla_${e.key}', e.value));
  }
  for (final k in ['turn', 'low', 'nosensor', 'makka']) {
    testWidgets(
      'qibla $k 320 x2',
      (t) => shot(t, 'qibla_${k}_320_x2', qibla[k]!, size: small, textScale: 2),
    );
    testWidgets(
      'qibla $k landscape',
      (t) => shot(t, 'qibla_${k}_land', qibla[k]!, size: landscape),
    );
  }
  testWidgets(
    'qibla bottom 320 x2',
    (t) => shot(
      t,
      'qibla_turn_320_x2_b',
      qibla['turn']!,
      size: small,
      textScale: 2,
      act: _scrollDown,
    ),
  );
  testWidgets(
    'qibla bottom',
    (t) => shot(t, 'qibla_turn_b', qibla['turn']!, act: _scrollDown),
  );
  testWidgets(
    'qibla tablet',
    (t) => shot(t, 'qibla_tablet', qibla['turn']!, size: tablet),
  );
  testWidgets(
    'qibla help',
    (t) => shot(t, 'qibla_help', const QiblaScreen(), act: _help),
  );
  testWidgets(
    'qibla help 320 x2',
    (t) => shot(
      t,
      'qibla_help_320_x2',
      const QiblaScreen(),
      size: small,
      textScale: 2,
      act: _help,
    ),
  );

  // --- Zikr ---
  testWidgets('zikr zero', (t) => shot(t, 'zikr_zero', const TasbehScreen()));
  testWidgets(
    'zikr 27',
    (t) => shot(t, 'zikr_27', const TasbehScreen(), prefs: _prefs27),
  );
  testWidgets(
    'zikr reached',
    (t) => shot(
      t,
      'zikr_reached',
      const TasbehScreen(),
      prefs: _prefs27,
      act: (t) async {
        for (var i = 0; i < 6; i++) {
          await t.tap(find.byType(TasbehButton));
        }
        await t.pump();
        expect(find.text('Yetildi'), findsOneWidget);
      },
    ),
  );
  testWidgets(
    'zikr unlimited',
    (t) => shot(
      t,
      'zikr_unlimited',
      const TasbehScreen(),
      prefs: {..._prefs27, 'tasbeh.count': 12345, 'tasbeh.target': 0},
    ),
  );
  testWidgets(
    'zikr dialog',
    (t) => shot(
      t,
      'zikr_dialog',
      const TasbehScreen(),
      prefs: _prefs27,
      act: _openReset,
    ),
  );
  testWidgets(
    'zikr toast',
    (t) => shot(
      t,
      'zikr_toast',
      const TasbehScreen(),
      prefs: _prefs27,
      act: (t) async {
        await _openReset(t);
        await settle(t);
        await t.tap(find.text('Qayta boshlash').last);
      },
    ),
  );
  testWidgets(
    'zikr sheet',
    (t) => shot(
      t,
      'zikr_sheet',
      const TasbehScreen(),
      prefs: _prefs27,
      act: _openTarget,
    ),
  );
  testWidgets(
    'zikr sheet error',
    (t) => shot(
      t,
      'zikr_sheet_error',
      const TasbehScreen(),
      prefs: {..._prefs27, 'tasbeh.target': 40},
      act: (t) async {
        await _openTarget(t);
        await settle(t);
        await t.enterText(find.byType(TextField), '0');
        await t.tap(find.text('Shu sonni saqlash'));
      },
    ),
  );
  testWidgets(
    'zikr 320 x2',
    (t) => shot(
      t,
      'zikr_320_x2',
      const TasbehScreen(),
      size: small,
      textScale: 2,
      prefs: _prefs27,
    ),
  );
  testWidgets(
    'zikr 320 x2 bottom',
    (t) => shot(
      t,
      'zikr_320_x2_b',
      const TasbehScreen(),
      size: small,
      textScale: 2,
      prefs: _prefs27,
      act: _scrollDown,
    ),
  );
  testWidgets(
    'zikr 320',
    (t) => shot(t, 'zikr_320', const TasbehScreen(), size: small),
  );
  testWidgets(
    'zikr sheet 320 x2',
    (t) => shot(
      t,
      'zikr_sheet_320_x2',
      const TasbehScreen(),
      size: small,
      textScale: 2,
      prefs: _prefs27,
      act: _openTarget,
    ),
  );
  testWidgets(
    'zikr dialog 320 x2',
    (t) => shot(
      t,
      'zikr_dialog_320_x2',
      const TasbehScreen(),
      size: small,
      textScale: 2,
      prefs: _prefs27,
      act: (t) async {
        await _scrollDown(t);
        await _openReset(t);
      },
    ),
  );
  testWidgets(
    'zikr landscape',
    (t) => shot(
      t,
      'zikr_land',
      const TasbehScreen(),
      size: landscape,
      prefs: _prefs27,
    ),
  );
  testWidgets(
    'zikr tablet',
    (t) => shot(
      t,
      'zikr_tablet',
      const TasbehScreen(),
      size: tablet,
      prefs: _prefs27,
    ),
  );

  // --- Kalendar ---
  testWidgets('calendar', (t) => shot(t, 'calendar', const CalendarScreen()));
  testWidgets(
    'calendar away',
    (t) => shot(
      t,
      'calendar_away',
      const CalendarScreen(),
      act: (t) async {
        await t.tap(find.text('19').first);
        await t.pump();
      },
    ),
  );
  testWidgets(
    'calendar next',
    (t) => shot(
      t,
      'calendar_next',
      const CalendarScreen(),
      act: (t) => t.tap(find.byTooltip('Keyingi oy')),
    ),
  );
  testWidgets(
    'calendar picker',
    (t) => shot(t, 'calendar_picker', const CalendarScreen(), act: _picker),
  );
  testWidgets(
    'calendar picker 320 x2',
    (t) => shot(
      t,
      'calendar_picker_320_x2',
      const CalendarScreen(),
      size: small,
      textScale: 2,
      act: _picker,
    ),
  );
  testWidgets(
    'calendar picker landscape',
    (t) => shot(
      t,
      'calendar_picker_land',
      const CalendarScreen(),
      size: landscape,
      act: _picker,
    ),
  );
  testWidgets(
    'calendar 320 x2',
    (t) => shot(
      t,
      'calendar_320_x2',
      const CalendarScreen(),
      size: small,
      textScale: 2,
    ),
  );
  testWidgets(
    'calendar 320 x2 grid',
    (t) => shot(
      t,
      'calendar_320_x2_b',
      const CalendarScreen(),
      size: small,
      textScale: 2,
      act: _scrollDown,
    ),
  );
  testWidgets(
    'calendar 320',
    (t) => shot(t, 'calendar_320', const CalendarScreen(), size: small),
  );
  testWidgets(
    'calendar landscape',
    (t) => shot(t, 'calendar_land', const CalendarScreen(), size: landscape),
  );
  testWidgets(
    'calendar tablet',
    (t) => shot(t, 'calendar_tablet', const CalendarScreen(), size: tablet),
  );
  testWidgets(
    'calendar standalone',
    (t) => shot(
      t,
      'calendar_standalone',
      const Scaffold(body: SafeArea(child: CalendarView())),
    ),
  );
  testWidgets(
    'calendar error',
    (t) => shot(
      t,
      'calendar_error',
      const CalendarScreen(),
      act: (t) async {
        AppClock.override = () => DateTime.utc(1930, 1, 2);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await t.pump();
        expect(find.text('Sanani hisoblab bo\'lmadi'), findsOneWidget);
      },
    ),
  );
}

Future<void> _help(WidgetTester t) async {
  showQiblaHelp(t.element(find.byType(QiblaPanel)));
  await t.pump();
}

Future<void> _scrollDown(WidgetTester t) async {
  final s = t.state<ScrollableState>(find.byType(Scrollable).first);
  s.position.jumpTo(s.position.maxScrollExtent);
  await t.pump();
}

Future<void> _openReset(WidgetTester t) async {
  final b = find.text('Qayta boshlash');
  await t.ensureVisible(b);
  await t.pump();
  await t.tap(b);
}

Future<void> _openTarget(WidgetTester t) => t.tap(
  find.text('33 marta').evaluate().isEmpty
      ? find.text('40 marta')
      : find.text('33 marta'),
);

Future<void> _picker(WidgetTester t) =>
    t.tap(find.byIcon(Icons.arrow_drop_down));
