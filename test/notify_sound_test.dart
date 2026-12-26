import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hidayat/core/services/notification_service.dart';
import 'package:hidayat/core/services/notify_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('har bir ovoz fayli mavjud (ohanglar iOS uchun ham)', () {
    for (final s in NotifySound.values) {
      final f = s.file;
      if (f == null) continue;
      final ext = s == NotifySound.adhan ? 'mp3' : 'wav';
      expect(
        File('android/app/src/main/res/raw/$f.$ext').existsSync(),
        isTrue,
        reason: f,
      );
      if (s != NotifySound.adhan) {
        expect(File('ios/Runner/Sounds/$f.wav').existsSync(), isTrue);
      }
    }
  });

  test('har bir ovozga alohida Android kanali', () {
    final ids = {
      for (final s in NotifySound.values)
        NotificationService.detailsFor(s).android!.channelId,
    };
    expect(ids.length, NotifySound.values.length);
  });

  test('eslatma ovozi saqlanadi va azon tanlanmaydi', () async {
    SharedPreferences.setMockInitialValues({});
    final n = NotifySettings.instance;
    await n.setReminderSound(NotifySound.harp);
    await n.setReminderSound(NotifySound.adhan);
    expect(n.reminderSound, NotifySound.harp);
  });
}
