import 'package:material_ui/material_ui.dart';

import 'wudu_guide_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class WuduGuideScreen extends StatelessWidget {
  const WuduGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tahorat o\'rgatish')),
      body: const WuduGuideView(),
    );
  }
}
