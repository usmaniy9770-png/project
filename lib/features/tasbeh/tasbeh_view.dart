import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class TasbehView extends StatelessWidget {
  const TasbehView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.zikr,
      title: 'Zikr tasbeh',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Zikrlar ro\'yxati va nishon sonlari manbasi tasdiqlanishi kerak.',
    );
  }
}
