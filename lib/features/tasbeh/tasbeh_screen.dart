import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_ui.dart';
import 'tasbeh_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class TasbehScreen extends StatelessWidget {
  const TasbehScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HidayatAppBar(title: 'Zikr'),
      body: const TasbehView(),
    );
  }
}
