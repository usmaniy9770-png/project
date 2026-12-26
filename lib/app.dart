import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'shell/main_shell.dart';

class HidayatApp extends StatelessWidget {
  const HidayatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HIDAYAT',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const MainShell(),
    );
  }
}
