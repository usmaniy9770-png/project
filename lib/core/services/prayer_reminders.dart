import 'package:adhan/adhan.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/app_prefs.dart';
import '../util/app_clock.dart';
import 'location_settings.dart';
import 'place.dart';
import 'prayer_service.dart';

/// Namoz vaqti kirganda bildirishnoma (D1 — foydalanuvchi so'ragan).
/// Faqat mahalliy bildirishnoma: internet, hisob va server kerak emas.

/// Rejalashtirilgan bitta bildirishnoma.
@immutable
class PlannedReminder {
  const PlannedReminder({
    required this.id,
    required this.kind,
    required this.instant,
    required this.title,
    required this.body,
  });

  final int id;
  final PrayerKind kind;
  final DateTime instant;
  final String title;
  final String body;
}

/// Hozirdan keyingi [days] kun uchun bildirishnomalar ro'yxati (sof hisob).
/// Quyosh chiqishi namoz emas: ro'yxatga kiritilmaydi.
List<PlannedReminder> planReminders({
  required Place place,
  required CalculationMethod method,
  required Madhab madhab,
  required Set<PrayerKind> kinds,
  required DateTime now,
  int days = 7,
}) {
  final out = <PlannedReminder>[];
  final today = PrayerService.placeToday(place, now: now);
  for (var d = 0; d < days; d++) {
    final day = DateTime(today.year, today.month, today.day + d);
    final List<PrayerEntry> entries;
    try {
      entries = PrayerService.forDay(place, day, method, madhab);
    } on Object {
      continue; // qutb doirasi yaqinida ayrim kunlar hisoblanmaydi
    }
    for (final e in entries) {
      if (!e.kind.isPrayer || !kinds.contains(e.kind)) continue;
      if (!e.instant.isAfter(now)) continue;
      out.add(
        PlannedReminder(
          // Barqaror ID: sana * 10 + namoz tartibi (iOS/Android int32 ichida).
          id:
              (day.year * 10000 + day.month * 100 + day.day) * 10 +
              e.kind.index,
          kind: e.kind,
          instant: e.instant,
          title: '${e.kind.label} vaqti',
          body: '${place.name} \u00B7 ${e.clock}',
        ),
      );
    }
  }
  return out;
}

/// Tanlanadigan ovozlar. Ohanglar `tools/sounds/make_tones.py` bilan sintez
/// qilingan (original). Azon yozuvlari keyin shu ro'yxatga qo'shiladi.
enum ReminderSound {
  system('Tizim ovozi', null),
  bell('Qo\'ng\'iroq', 'tone_bell'),
  chime('Uch ohang', 'tone_chime'),
  wood('Yumshoq taqillash', 'tone_wood'),
  harp('Arfa', 'tone_harp'),
  drop('Tomchi', 'tone_drop'),
  longBell('Uzun qo\'ng\'iroq', 'tone_long_bell'),
  silent('Ovozsiz', null);

  const ReminderSound(this.label, this.file);
  final String label;

  /// Android `res/raw` va iOS bundle'dagi fayl nomi (kengaytmasiz).
  final String? file;
}

/// Android'da kanal ovozi o'zgarmaydi: har bir ovozga alohida kanal.
NotificationDetails reminderDetails(ReminderSound sound) {
  final file = sound.file;
  final play = sound != ReminderSound.silent;
  return NotificationDetails(
    android: AndroidNotificationDetails(
      'prayer_${sound.name}',
      'Namoz vaqtlari: ${sound.label}',
      channelDescription: 'Namoz vaqti kirganda xabar beradi',
      importance: Importance.high,
      priority: Priority.high,
      playSound: play,
      sound: file == null ? null : RawResourceAndroidNotificationSound(file),
    ),
    iOS: DarwinNotificationDetails(
      presentSound: play,
      sound: file == null ? null : '$file.wav',
    ),
  );
}

/// Bildirishnoma sozlamalari (qurilmada saqlanadi). Standart: o'chiq.
class ReminderSettings extends ChangeNotifier {
  ReminderSettings._();
  static final ReminderSettings instance = ReminderSettings._();

  static const _kOn = 'reminder.on';
  static const _kKinds = 'reminder.kinds';
  static const _kSound = 'reminder.sound';

  static const selectable = [
    PrayerKind.fajr,
    PrayerKind.dhuhr,
    PrayerKind.asr,
    PrayerKind.maghrib,
    PrayerKind.isha,
  ];

  bool _loaded = false;
  bool _enabled = false;
  Set<PrayerKind> _kinds = {...selectable};
  ReminderSound _sound = ReminderSound.system;

  bool get enabled => _enabled;
  ReminderSound get sound => _sound;
  Set<PrayerKind> get kinds => Set.unmodifiable(_kinds);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final p = await AppPrefs.instance;
    _enabled = p.getBool(_kOn) ?? false;
    _sound =
        ReminderSound.values.asNameMap()[p.getString(_kSound)] ??
        ReminderSound.system;
    final saved = p.getStringList(_kKinds);
    if (saved != null) {
      _kinds = {
        for (final n in saved)
          if (PrayerKind.values.asNameMap()[n] case final k?
              when selectable.contains(k))
            k,
      };
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool v) async {
    _enabled = v;
    notifyListeners();
    await (await AppPrefs.instance).setBool(_kOn, v);
  }

  Future<void> setSound(ReminderSound v) async {
    _sound = v;
    notifyListeners();
    await (await AppPrefs.instance).setString(_kSound, v.name);
  }

  Future<void> setKind(PrayerKind k, bool on) async {
    on ? _kinds.add(k) : _kinds.remove(k);
    notifyListeners();
    await (await AppPrefs.instance).setStringList(_kKinds, [
      for (final x in _kinds) x.name,
    ]);
  }
}

/// Bildirishnomalarni tizimga rejalashtiradi. Har o'zgarishda hammasi
/// o'chirilib qayta rejalashtiriladi (eskirib qolgan vaqt qolmasligi uchun).
class PrayerReminders {
  PrayerReminders._();
  static final PrayerReminders instance = PrayerReminders._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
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
    _ready = true;
  }

  /// Ruxsat so'raydi. Rad etilsa `false`.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  /// Tanlangan ovozni darhol eshittirish (namuna bildirishnoma).
  Future<bool> preview(ReminderSound sound) async {
    if (!await requestPermission()) return false;
    await _plugin.show(
      id: 1,
      title: 'Ovoz namunasi',
      body: sound.label,
      notificationDetails: reminderDetails(sound),
    );
    return true;
  }

  bool _auto = false;

  /// Sozlama o'zgarganda va ilova fondan qaytganda (7 kunlik oyna yangilanishi
  /// uchun) avtomatik qayta rejalashtiradi.
  void startAutoSync() {
    if (_auto) return;
    _auto = true;
    void run() => sync().catchError((Object _) {});
    PlaceSettings.instance.addListener(run);
    ReminderSettings.instance.addListener(run);
    AppLifecycleListener(onResume: run);
    run();
  }

  /// Joriy sozlamalar bo'yicha qayta rejalashtiradi.
  Future<void> sync() async {
    final r = ReminderSettings.instance;
    final s = PlaceSettings.instance;
    await Future.wait([r.ensureLoaded(), s.ensureLoaded()]);
    await init();
    await _plugin.cancelAllPendingNotifications();
    if (!r.enabled || r.kinds.isEmpty) return;

    final plan = planReminders(
      place: s.place,
      method: s.method,
      madhab: s.madhab,
      kinds: r.kinds,
      now: AppClock.now(),
    );
    for (final p in plan) {
      await _plugin.zonedSchedule(
        id: p.id,
        title: p.title,
        body: p.body,
        scheduledDate: tz.TZDateTime.from(p.instant, tz.UTC),
        notificationDetails: reminderDetails(r.sound),
        // Aniq signal ruxsati talab qilmaydigan rejim: vaqt bir necha daqiqa
        // kechikishi mumkin (Doze).
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
