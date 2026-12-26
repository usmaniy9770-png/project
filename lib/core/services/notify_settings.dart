import 'package:flutter/foundation.dart';

import '../data/app_prefs.dart';
import 'prayer_kind.dart';

/// Bildirishnoma ovozi.
enum NotifySound {
  /// Azon yozuvi (Android: faqat namoz vaqti kirganda; eslatmada odatiy ovoz).
  adhan,

  /// Telefonning odatiy bildirishnoma ovozi.
  system,

  /// Signal (budilnik) ovozi: ovozsiz rejim va past ovozda ham eshitiladi.
  alarm,

  /// Faqat tebranish.
  silent,

  /// Quyidagilar sintez qilingan ohanglar (`tools/sounds/make_tones.py`).
  bell,
  chime,
  wood,
  harp,
  drop,
  longBell;

  /// Ilovaga joylangan ovoz fayli nomi (kengaytmasiz); tizim ovozida `null`.
  String? get file => switch (this) {
    NotifySound.adhan => 'adhan',
    NotifySound.bell => 'tone_bell',
    NotifySound.chime => 'tone_chime',
    NotifySound.wood => 'tone_wood',
    NotifySound.harp => 'tone_harp',
    NotifySound.drop => 'tone_drop',
    NotifySound.longBell => 'tone_long_bell',
    _ => null,
  };

  String get label => switch (this) {
    NotifySound.adhan => 'Azon',
    NotifySound.system => 'Odatiy',
    NotifySound.alarm => 'Signal',
    NotifySound.silent => 'Ovozsiz',
    NotifySound.bell => 'Qo\'ng\'iroq',
    NotifySound.chime => 'Uch ohang',
    NotifySound.wood => 'Yumshoq taqillash',
    NotifySound.harp => 'Arfa',
    NotifySound.drop => 'Tomchi',
    NotifySound.longBell => 'Uzun qo\'ng\'iroq',
  };
}

/// Namoz vaqti bildirishnomalari sozlamalari.
class NotifySettings extends ChangeNotifier {
  NotifySettings._();
  static final NotifySettings instance = NotifySettings._();

  static const _kEnabled = 'notify.enabled';
  static const _kLead = 'notify.lead';
  static const _kSound = 'notify.sound';
  static const _kReminderSound = 'notify.reminderSound';
  static const _kKinds = 'notify.kinds';

  /// Oldindan eslatma uchun tez tanlovlar (daqiqa). 0 = o'chiq.
  static const leadPresets = [0, 5, 10, 15, 20, 30];
  static const maxLead = 60;

  /// Odatda bildirishnoma keladigan vaqtlar (Quyosh chiqishi alohida yoqiladi).
  static const defaultKinds = {
    PrayerKind.fajr,
    PrayerKind.dhuhr,
    PrayerKind.asr,
    PrayerKind.maghrib,
    PrayerKind.isha,
  };

  bool _loaded = false;
  bool _enabled = false;
  int _lead = 10;
  NotifySound _sound = NotifySound.adhan;
  NotifySound _reminderSound = NotifySound.system;
  Set<PrayerKind> _kinds = defaultKinds;

  bool get enabled => _enabled;

  /// Vaqtdan necha daqiqa oldin eslatish (0 = eslatma yo'q).
  int get leadMinutes => _lead;
  NotifySound get sound => _sound;

  /// Oldindan eslatma ovozi (azon bu yerda tanlanmaydi).
  NotifySound get reminderSound => _reminderSound;
  Set<PrayerKind> get kinds => _kinds;
  bool isOn(PrayerKind k) => _kinds.contains(k);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    final p = await AppPrefs.instance;
    _enabled = p.getBool(_kEnabled) ?? false;
    _lead = (p.getInt(_kLead) ?? 10).clamp(0, maxLead);
    final s = p.getString(_kSound);
    _sound = NotifySound.values.firstWhere(
      (e) => e.name == s,
      orElse: () => NotifySound.adhan,
    );
    final rs = p.getString(_kReminderSound);
    _reminderSound = NotifySound.values.firstWhere(
      (e) => e.name == rs && e != NotifySound.adhan,
      orElse: () => NotifySound.system,
    );
    final k = p.getStringList(_kKinds);
    if (k != null) {
      _kinds = {
        for (final e in PrayerKind.values)
          if (k.contains(e.name)) e,
      };
    }
    _loaded = true;
    notifyListeners();
  }

  Future<void> setEnabled(bool v) async {
    _enabled = v;
    notifyListeners();
    (await AppPrefs.instance).setBool(_kEnabled, v);
  }

  Future<void> setLead(int minutes) async {
    _lead = minutes.clamp(0, maxLead);
    notifyListeners();
    (await AppPrefs.instance).setInt(_kLead, _lead);
  }

  Future<void> setSound(NotifySound s) async {
    _sound = s;
    notifyListeners();
    (await AppPrefs.instance).setString(_kSound, s.name);
  }

  Future<void> setReminderSound(NotifySound s) async {
    if (s == NotifySound.adhan) return;
    _reminderSound = s;
    notifyListeners();
    (await AppPrefs.instance).setString(_kReminderSound, s.name);
  }

  Future<void> setKind(PrayerKind k, bool on) async {
    _kinds = {
      for (final e in PrayerKind.values)
        if (e == k ? on : _kinds.contains(e)) e,
    };
    notifyListeners();
    (await AppPrefs.instance).setStringList(_kKinds, [
      for (final e in _kinds) e.name,
    ]);
  }
}
