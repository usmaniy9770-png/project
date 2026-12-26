import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/services/prayer_reminders.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HidayatApp());
  // Bildirishnomalar ilova chizilgandan keyin tayyorlanadi; xato ilovani to'xtatmasin.
  try {
    PrayerReminders.instance.startAutoSync();
  } on Object {
    // Qo'llab-quvvatlanmaydigan platforma.
  }
}
