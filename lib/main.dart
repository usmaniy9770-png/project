import 'dart:async';

import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/services/location_settings.dart';
import 'core/services/notification_service.dart';
import 'core/services/notify_settings.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HidayatApp());
  unawaited(_Bootstrap.start());
}

/// Ilova ochilganda va oldinga qaytganda: joyni (GPS rejimida) yangilaydi va
/// bildirishnomalar ro'yxatini joriy sozlamalar bilan qayta tuzadi.
class _Bootstrap with WidgetsBindingObserver {
  _Bootstrap._();

  static Future<void> start() async {
    final b = _Bootstrap._();
    WidgetsBinding.instance.addObserver(b);
    final service = NotificationService.instance;
    await PlaceSettings.instance.ensureLoaded();
    await NotifySettings.instance.ensureLoaded();
    await service.init();
    service.attach();
    await b._refresh();
  }

  Future<void> _refresh() async {
    await PlaceSettings.instance.refreshGpsSilently();
    await NotificationService.instance.reschedule();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refresh());
  }
}
