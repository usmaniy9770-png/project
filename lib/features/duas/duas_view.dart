import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class DuasView extends StatelessWidget {
  const DuasView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.dua,
      title: 'Duolar',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Duolar to\'plami va tarjima manbasi tasdiqlanishi kerak.',
    );
  }
}
