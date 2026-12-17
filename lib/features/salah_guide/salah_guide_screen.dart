import 'package:material_ui/material_ui.dart';

import 'salah_guide_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class SalahGuideScreen extends StatelessWidget {
  const SalahGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Namoz o\'rgatish')),
      body: const SalahGuideView(),
    );
  }
}
