import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class CalendarView extends StatelessWidget {
  const CalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.calendar,
      title: 'Islomiy kalendar',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Hijriy sana hisoblash usuli (astronomik yoki ru\'yat) tasdiqlanishi kerak.',
    );
  }
}
