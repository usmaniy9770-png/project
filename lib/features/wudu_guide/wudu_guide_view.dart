import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class WuduGuideView extends StatelessWidget {
  const WuduGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.wudu,
      title: 'Tahorat o\'rgatish',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Mazhab va fiqhiy manba tasdiqlanishi kerak. Fiqhiy mazmun kiritilmaydi.',
    );
  }
}
