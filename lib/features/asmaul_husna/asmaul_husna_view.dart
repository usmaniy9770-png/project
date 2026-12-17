import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class AsmaulHusnaView extends StatelessWidget {
  const AsmaulHusnaView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.asmaHusna,
      title: 'Asmaul Husna',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Ismlar ro\'yxati va ma\'nolari manbasi tasdiqlanishi kerak (Tirmiziy va Ibn Moja ro\'yxatlari farq qiladi).',
    );
  }
}
