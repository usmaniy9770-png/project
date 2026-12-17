import 'package:material_ui/material_ui.dart';

import 'calendar_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Islomiy kalendar')),
      body: const CalendarView(),
    );
  }
}
