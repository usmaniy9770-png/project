import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/app.dart';
import 'package:hidayat/core/util/app_clock.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Bosh sahifa ochiladi va tablar almashadi', (tester) async {
    SharedPreferences.setMockInitialValues({});
    // 2026-12-14 10:04 Toshkent: keyingisi Peshin.
    AppClock.override = () => DateTime.utc(2026, 12, 14, 5, 4);
    addTearDown(() => AppClock.override = null);
    await tester.pumpWidget(const HidayatApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('KEYINGI NAMOZ'), findsOneWidget);
    expect(find.text('12:19 da boshlanadi'), findsOneWidget);

    await tester.tap(find.text('Ko\'proq').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Zikr'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });
}
