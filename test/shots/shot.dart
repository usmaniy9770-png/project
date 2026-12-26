// Ekran tasvirlari: haqiqiy shrift va ikonkalar bilan PNG chiqaradi.
// Ishga tushirish: flutter test test/shots
// Natija: build/shots/<nom>.png
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/theme/app_theme.dart';
import 'package:hidayat/core/util/app_clock.dart';
import 'package:hidayat/core/widgets/hidayat_icon.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Qotirilgan vaqt: 2026-12-14 10:04 Toshkent.
final shotNow = DateTime.utc(2026, 12, 14, 5, 4);

const phone = Size(360, 780);
const small = Size(320, 640);
const landscape = Size(780, 360);
const tablet = Size(905, 1200);

bool _ready = false;

Future<void> _prepare() async {
  if (_ready) return;
  _ready = true;
  Future<ByteData> file(String p) async =>
      ByteData.sublistView(File(p).readAsBytesSync());
  await (FontLoader('Inter')..addFont(file('assets/fonts/Inter.ttf'))).load();
  await (FontLoader('Amiri')
        ..addFont(file('assets/fonts/Amiri-Regular.ttf'))
        ..addFont(file('assets/fonts/Amiri-Bold.ttf')))
      .load();
  final sdk = File(Platform.resolvedExecutable).parent.path;
  for (final c in [
    '$sdk/../../dart-sdk/bin/resources/devtools/assets/fonts/MaterialIcons-Regular.otf',
    '$sdk/../../../dart-sdk/bin/resources/devtools/assets/fonts/MaterialIcons-Regular.otf',
    'C:/src/flutter/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/MaterialIcons-Regular.otf',
  ]) {
    if (File(c).existsSync()) {
      await (FontLoader('MaterialIcons')..addFont(file(c))).load();
      break;
    }
  }
  for (final id in HidayatIconId.values) {
    final loader = SvgAssetLoader(id.path);
    await svg.cache.putIfAbsent(
      loader.cacheKey(null),
      () => loader.loadBytes(null),
    );
  }
}

/// [child]ni chizadi, [act] bilan (bosish, aylantirish) holatga keltiradi va
/// build/shots/[name].png ga saqlaydi. Toshib ketish (overflow) testni yiqitadi.
Future<void> shot(
  WidgetTester tester,
  String name,
  Widget child, {
  Size size = phone,
  double textScale = 1,
  Map<String, Object> prefs = const {},
  Future<void> Function(WidgetTester t)? act,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  AppClock.override = () => shotNow;
  debugDisableShadows = false;
  tester.view.physicalSize = size * 2;
  tester.view.devicePixelRatio = 2;
  final key = GlobalKey();
  try {
    await tester.runAsync(_prepare);
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            devicePixelRatio: 2,
            textScaler: TextScaler.linear(textScale),
          ),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: child,
          ),
        ),
      ),
    );
    await settle(tester);
    if (act != null) {
      await act(tester);
      await settle(tester);
    }
    await tester.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await b.toImage(pixelRatio: 2);
      final data = await img.toByteData(format: ui.ImageByteFormat.png);
      final f = File('build/shots/$name.png')..createSync(recursive: true);
      f.writeAsBytesSync(data!.buffer.asUint8List());
    });
  } finally {
    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
    AppClock.override = null;
    tester.view.reset();
  }
}

/// Asinxron yuklashlar (asset, prefs) va animatsiyalar tugashini kutadi.
/// pumpAndSettle ishlatilmaydi: taymerli ekranlar hech qachon "tinmaydi".
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 40)),
    );
    await tester.pump(const Duration(milliseconds: 150));
  }
}
