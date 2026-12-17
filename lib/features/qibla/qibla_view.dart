import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class QiblaView extends StatelessWidget {
  const QiblaView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.qibla,
      title: 'Qibla kompas',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Ka\'ba koordinatasi va hisoblash usuli tasdiqlanishi kerak.',
    );
  }
}
