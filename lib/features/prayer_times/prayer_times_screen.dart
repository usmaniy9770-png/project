import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_ui.dart';
import 'prayer_settings_sheet.dart';
import 'prayer_times_view.dart';

/// Alohida ekran sifatida ochilganda (qobiqdan tashqarida).
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HidayatAppBar(
        title: 'Namoz vaqtlari',
        actions: const [PrayerSettingsButton()],
      ),
      body: const PrayerTimesView(),
    );
  }
}
