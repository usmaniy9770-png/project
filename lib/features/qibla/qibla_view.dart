import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/widgets/location_sheet.dart';
import 'qibla_help.dart';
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
  Timer? _timeout;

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
    _settings.ensureLoaded();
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
  }

  void _onEvent(CompassEvent e) {
    final h = e.heading;
    if (!mounted || h == null || !h.isFinite) return;
    // Magnitometri yo'q telefonda plagin to'xtovsiz aynan 0.0 yuboradi (aylanish
    // matritsasi hisoblanmaydi). Buni "shimol" deb ko'rsatib bo'lmaydi.
    if (h == 0 && _reading.phase != CompassPhase.live) return;
    setState(() => _reading = QiblaReading.live(h, e.accuracy));
  }

  void _retry() {
    _stop();
    setState(() => _reading = const QiblaReading.starting());
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
