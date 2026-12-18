import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../util/app_clock.dart';
import 'location_settings.dart';
import 'notify_settings.dart';
import 'prayer_service.dart';
import 'tz.dart';

/// Ruxsatlar holati (sozlamalar oynasida ko'rsatiladi).
class NotifyStatus {
  const NotifyStatus({required this.allowed, required this.exact});

  /// Bildirishnomalarga ruxsat berilgan.
  final bool allowed;

  /// Aniq vaqtli signal (alarm) ruxsati: busiz vaqt bir necha daqiqa og'ishi mumkin.
  final bool exact;
}

/// Namoz vaqti va oldindan eslatma bildirishnomalarini rejalashtiradi.
///
/// Barcha kelgusi vaqtlar tanlangan joy, usul va tuzatishlar bo'yicha hisoblanib,
/// operatsion tizimga oldindan topshiriladi: ilova yopiq bo'lsa ham ishlaydi,
/// telefon qayta yoqilganda tiklanadi. Ilova ochilganda ro'yxat yangilanadi.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  /// iOS cheklovi: 64 ta kutilayotgan bildirishnoma.
  static const _maxScheduled = 60;
  static const _daysAhead = 8;

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _attached = false;
  Timer? _debounce;
  Future<void> _chain = Future.value();

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    if (_ready || kIsWeb) return;
    Tz.ensure();
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      final android = _android;
      if (android != null) {
        for (final s in NotifySound.values) {
          await android.createNotificationChannel(_channel(s));
        }
      }
      _ready = true;
    } on Object catch (e) {
      debugPrint('Bildirishnoma xizmati ishga tushmadi: $e');
    }
  }

  static String _channelId(NotifySound s) => 'prayer_${s.name}_v1';

  AndroidNotificationChannel _channel(NotifySound s) =>
      AndroidNotificationChannel(
        _channelId(s),
        switch (s) {
          NotifySound.adhan => 'Namoz vaqti (azon)',
          NotifySound.system => 'Namoz vaqti',
          NotifySound.alarm => 'Namoz vaqti (signal ovozi)',
          NotifySound.silent => 'Namoz vaqti (ovozsiz)',
        },
        description: 'Namoz vaqti kirganda va oldindan eslatma',
        importance: Importance.high,
        playSound: s != NotifySound.silent,
        sound: s == NotifySound.adhan
            ? const RawResourceAndroidNotificationSound('adhan')
            : null,
        enableVibration: true,
        audioAttributesUsage: s == NotifySound.alarm
            ? AudioAttributesUsage.alarm
            : AudioAttributesUsage.notification,
      );

  NotificationDetails _details(NotifySound s) => NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId(s),
      'Namoz vaqti',
      channelDescription: 'Namoz vaqti kirganda va oldindan eslatma',
      importance: Importance.high,
      priority: Priority.high,
      playSound: s != NotifySound.silent,
      sound: s == NotifySound.adhan
          ? const RawResourceAndroidNotificationSound('adhan')
          : null,
      audioAttributesUsage: s == NotifySound.alarm
          ? AudioAttributesUsage.alarm
          : AudioAttributesUsage.notification,
      category: AndroidNotificationCategory.reminder,
    ),
    iOS: DarwinNotificationDetails(
      presentSound: s != NotifySound.silent,
      interruptionLevel: InterruptionLevel.timeSensitive,
    ),
  );

  /// Bildirishnoma va aniq signal ruxsatlarini so'raydi.
  Future<NotifyStatus> requestPermissions() async {
    await init();
    if (!_ready) return const NotifyStatus(allowed: false, exact: false);
    final android = _android;
    if (android != null) {
      await android.requestNotificationsPermission();
      if (await android.canScheduleExactNotifications() != true) {
        await android.requestExactAlarmsPermission();
      }
    } else {
      await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: false, sound: true);
    }
    return status();
  }

  Future<NotifyStatus> status() async {
    await init();
    if (!_ready) return const NotifyStatus(allowed: false, exact: false);
    final android = _android;
    if (android == null) return const NotifyStatus(allowed: true, exact: true);
    return NotifyStatus(
      allowed: await android.areNotificationsEnabled() ?? false,
      exact: await android.canScheduleExactNotifications() ?? false,
    );
  }

  /// Sozlamalar o'zgarganda (joy, usul, tuzatish, bildirishnoma) ro'yxatni
  /// avtomatik qayta tuzadi.
  void attach() {
    if (_attached) return;
    _attached = true;
    PlaceSettings.instance.addListener(_changed);
    NotifySettings.instance.addListener(_changed);
  }

  void _changed() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), reschedule);
  }

  /// Rejalashtirilgan hamma bildirishnomani o'chirib, kelgusilarini qayta tuzadi.
  Future<void> reschedule() {
    _chain = _chain.then((_) => _reschedule()).catchError((Object e) {
      debugPrint('Bildirishnomalarni rejalashtirishda xato: $e');
    });
    return _chain;
  }

  Future<void> _reschedule() async {
    await init();
    if (!_ready) return;
    await PlaceSettings.instance.ensureLoaded();
    await NotifySettings.instance.ensureLoaded();
    await _plugin.cancelAllPendingNotifications();

    final n = NotifySettings.instance;
    if (!n.enabled) return;
    final plan = buildPlan(PlaceSettings.instance, n, AppClock.now());
    if (plan.isEmpty) return;

    final android = _android;
    final exact = android == null
        ? true
        : await android.canScheduleExactNotifications() ?? false;
    final mode = exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final atTime = _details(n.sound);
    // Oldindan eslatmada to'liq azon emas, qisqa odatiy ovoz.
    final reminder = _details(
      n.sound == NotifySound.adhan ? NotifySound.system : n.sound,
    );
    for (var i = 0; i < plan.length; i++) {
      final item = plan[i];
      await _plugin.zonedSchedule(
        id: i,
        title: item.title,
        body: item.body,
        scheduledDate: tz.TZDateTime.from(item.at, tz.UTC),
        notificationDetails: item.isReminder ? reminder : atTime,
        androidScheduleMode: mode,
      );
    }
  }

  /// Hozir ko'rsatish: ovoz va ruxsatni tekshirish uchun.
  Future<void> sendTest() async {
    await init();
    if (!_ready) return;
    await _plugin.show(
      id: 9999,
      title: 'Sinov: namoz vaqti',
      body: 'Bildirishnoma shunday ko\'rinadi va eshitiladi',
      notificationDetails: _details(NotifySettings.instance.sound),
    );
  }

  /// Kelgusi bildirishnomalar ro'yxati (test qilish uchun alohida funksiya).
  @visibleForTesting
  static List<PlannedNotification> buildPlan(
    PlaceSettings ps,
    NotifySettings ns,
    DateTime now,
  ) {
    final place = ps.place;
    final today = PrayerService.placeToday(place, now: now);
    final items = <PlannedNotification>[];
    for (var d = -1; d < _daysAhead; d++) {
      final day = DateTime(today.year, today.month, today.day + d);
      final List<PrayerEntry> entries;
      try {
        entries = PrayerService.forDay(
          place,
          day,
          ps.method,
          ps.madhab,
          tune: ps.tune,
        );
      } on Object {
        continue; // Qutb mintaqasida vaqt aniqlanmagan kun.
      }
      for (final e in entries) {
        if (!ns.isOn(e.kind)) continue;
        final where = place.name;
        if (e.instant.isAfter(now)) {
          items.add(
            PlannedNotification(
              e.instant,
              '${e.kind.label} vaqti kirdi',
              '${e.clock} \u00b7 $where',
            ),
          );
        }
        if (ns.leadMinutes > 0) {
          final at = e.instant.subtract(Duration(minutes: ns.leadMinutes));
          if (at.isAfter(now)) {
            items.add(
              PlannedNotification(
                at,
                '${e.kind.dative} ${ns.leadMinutes} daqiqa qoldi',
                '${e.clock} \u00b7 $where',
                isReminder: true,
              ),
            );
          }
        }
      }
    }
    items.sort((a, b) => a.at.compareTo(b.at));
    return items.take(_maxScheduled).toList();
  }
}

class PlannedNotification {
  const PlannedNotification(
    this.at,
    this.title,
    this.body, {
    this.isReminder = false,
  });
  final DateTime at;
  final String title;
  final String body;

  /// Oldindan eslatma (vaqt kirganda emas).
  final bool isReminder;
}
