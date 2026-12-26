import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/device.dart';
import '../../core/services/location_settings.dart';
import '../../core/widgets/location_sheet.dart';
import 'qibla_help.dart';
import 'qibla_math.dart';
import 'qibla_panel.dart';

/// 03 — Qibla: joylashuvdan Makka yo'nalishi + (sensor bo'lsa) jonli kompas.
/// Faqat ekran tanasi: sarlavha paneli o'rab turgan ekranda.
class QiblaView extends StatefulWidget {
  const QiblaView({super.key, this.events});

  /// Testlar uchun tayyor oqim; berilmasa qurilma sensori ishlatiladi.
  final Stream<CompassEvent>? events;

  @override
  State<QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends State<QiblaView> with WidgetsBindingObserver {
  /// Shu vaqtda o'lchov kelmasa — sensor yo'q deb hisoblanadi.
  static const _sensorTimeout = Duration(seconds: 3);

  final _settings = PlaceSettings.instance;
  late final Future<Stream<CompassEvent>?> _source = _openSource();
  StreamSubscription<CompassEvent>? _sub;
  StreamSubscription<int>? _magnetSub;
  Timer? _timeout;

  /// Magnitometr holati (0..3); hali kelmagan bo'lsa `null`.
  int? _magnet;

  /// Tanlangan joydagi magnit og'ishi; noma'lum bo'lsa `null`.
  double? _declination;
  (double, double)? _declinationFor;

  bool _visible = true;
  bool _foreground = true;
  bool _listening = false;
  QiblaReading _reading = const QiblaReading.starting();

  static Future<bool>? _pluginProbe;

  /// EventChannel plagin yo'qligini oqimga emas, FlutterError'ga yozadi.
  /// Shuning uchun tinglashdan oldin bir marta tekshiriladi: plagin bo'lsa
  /// "cancel" ga PlatformException (faol oqim yo'q) yoki null qaytadi.
  static Future<bool> _hasPlugin() async {
    try {
      await const MethodChannel('hemanthraj/flutter_compass')
          .invokeMethod<void>('cancel');
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return true;
    }
  }

  Future<Stream<CompassEvent>?> _openSource() async {
    if (widget.events != null) return widget.events;
    if (!await (_pluginProbe ??= _hasPlugin())) return null;
    return FlutterCompass.events;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings
      ..addListener(_updateDeclination)
      ..ensureLoaded();
    _updateDeclination();
  }

  Future<void> _updateDeclination() async {
    final at = (_settings.place.lat, _settings.place.lon);
    if (at == _declinationFor) return;
    _declinationFor = at;
    final d = await Device.declination(at.$1, at.$2);
    if (mounted && at == _declinationFor) _declination = d;
  }

  // Ko'rinmagan tabda yoki yopilgan ekran ostida sensor o'chadi: batareya
  // sarflanmaydi va boshqa ekranda turib titramaydi.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = Visibility.of(context) && TickerMode.valuesOf(context).enabled;
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    final want = _visible && _foreground;
    if (want == _listening) return;
    _listening = want;
    if (want) {
      _start();
    } else {
      _stop();
    }
  }

  Future<void> _start() async {
    _timeout?.cancel();
    _timeout = Timer(_sensorTimeout, () {
      if (mounted && _reading.phase == CompassPhase.starting) {
        setState(() => _reading = const QiblaReading.noSensor());
      }
    });
    final source = await _source;
    if (!mounted || !_listening || _sub != null) return;
    if (source == null) {
      _timeout?.cancel();
      setState(() => _reading = const QiblaReading.noSensor());
      return;
    }
    if (widget.events == null) {
      _magnetSub = Device.magnetAccuracy.listen(
        (v) => _magnet = v,
        onError: (Object _) => _magnet = null,
      );
    }
    _sub = source.listen(
      _onEvent,
      onError: (Object _) {
        if (mounted) setState(() => _reading = const QiblaReading.noSensor());
      },
    );
  }

  void _stop() {
    _timeout?.cancel();
    _sub?.cancel();
    _sub = null;
    _magnetSub?.cancel();
    _magnetSub = null;
  }

  void _onEvent(CompassEvent e) {
    final h = e.heading;
    if (!mounted || h == null || !h.isFinite) return;
    // Magnitometri yo'q telefonda plagin to'xtovsiz aynan 0.0 yuboradi (aylanish
    // matritsasi hisoblanmaydi). Buni "shimol" deb ko'rsatib bo'lmaydi.
    if (h == 0 && _reading.phase != CompassPhase.live) return;
    setState(
      () => _reading = QiblaReading.live(
        h + (_declination ?? 0),
        widget.events != null
            ? e.accuracy
            : compassAccuracy(_magnet, e.accuracy),
        trueNorth: _declination != null,
      ),
    );
  }

  void _retry() {
    _stop();
    setState(() => _reading = const QiblaReading.starting());
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_updateDeclination);
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _settings,
    builder: (context, _) => QiblaPanel(
      place: _settings.place,
      reading: _reading,
      onChangePlace: () => showLocationSheet(context),
      onHelp: () => showQiblaHelp(context),
      onRetry: _retry,
    ),
  );
}
