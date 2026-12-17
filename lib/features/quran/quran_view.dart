import 'package:material_ui/material_ui.dart';

import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/module_placeholder_view.dart';

class QuranView extends StatelessWidget {
  const QuranView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ModulePlaceholderView(
      icon: HidayatIconId.quran,
      title: 'Qur\'on',
      description: 'Bu modul bosqichma-bosqich quriladi.',
      awaiting: 'Qur\'on matni manbasi tasdiqlanishi kerak. Matn faqat rasmiy raqamli manbadan olinadi.',
    );
  }
}
