import 'package:material_ui/material_ui.dart';

import '../../core/widgets/app_ui.dart';
import 'qibla_help.dart';
import 'qibla_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
class QiblaScreen extends StatelessWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HidayatAppBar(
        title: 'Qibla',
        actions: [
          IconButton(
            tooltip: 'Kompas qanday ishlaydi?',
            onPressed: () => showQiblaHelp(context),
            icon: const Icon(Icons.help_outline),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: const QiblaView(),
    );
  }
}
