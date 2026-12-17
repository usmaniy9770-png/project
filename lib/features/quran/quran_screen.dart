import 'package:material_ui/material_ui.dart';

import 'quran_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class QuranScreen extends StatelessWidget {
  const QuranScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Qur\'on')),
      body: const QuranView(),
    );
  }
}
