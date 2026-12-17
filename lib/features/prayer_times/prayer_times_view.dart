import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class PrayerTimesView extends StatelessWidget {
  const PrayerTimesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.prayer,
      title: 'Namoz vaqtlari',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting:
          'Hisoblash usuli va Asr vaqti qoidasi tasdiqlanishi kerak (design/10, 7-bo\'lim).',
    );
  }
}
