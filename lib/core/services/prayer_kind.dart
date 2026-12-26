enum PrayerKind { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerKindX on PrayerKind {
  String get label => switch (this) {
    PrayerKind.fajr => 'Bomdod',
    PrayerKind.sunrise => 'Quyosh chiqishi',
    PrayerKind.dhuhr => 'Peshin',
    PrayerKind.asr => 'Asr',
    PrayerKind.maghrib => 'Shom',
    PrayerKind.isha => 'Xufton',
  };

  /// Qaratqich kelishigi: "Bomdodga 10 daqiqa qoldi".
  String get dative => switch (this) {
    PrayerKind.fajr => 'Bomdodga',
    PrayerKind.sunrise => 'Quyosh chiqishiga',
    PrayerKind.dhuhr => 'Peshinga',
    PrayerKind.asr => 'Asrga',
    PrayerKind.maghrib => 'Shomga',
    PrayerKind.isha => 'Xuftonga',
  };

  /// Tor joylar uchun (bosh sahifadagi 6 ustun).
  String get shortLabel => this == PrayerKind.sunrise ? 'Quyosh' : label;

  String get arabic => switch (this) {
    PrayerKind.fajr => 'الفجر',
    PrayerKind.sunrise => 'الشروق',
    PrayerKind.dhuhr => 'الظهر',
    PrayerKind.asr => 'العصر',
    PrayerKind.maghrib => 'المغرب',
    PrayerKind.isha => 'العشاء',
  };

  /// Quyosh chiqishi namoz emas.
  bool get isPrayer => this != PrayerKind.sunrise;
}
