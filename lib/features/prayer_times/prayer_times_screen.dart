import 'package:material_ui/material_ui.dart';

import 'prayer_times_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Namoz vaqtlari')),
      body: const PrayerTimesView(),
    );
  }
}
