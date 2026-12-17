import 'package:material_ui/material_ui.dart';

import 'tasbeh_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class TasbehScreen extends StatelessWidget {
  const TasbehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Zikr tasbeh')),
      body: const TasbehView(),
    );
  }
}
