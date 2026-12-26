import 'package:material_ui/material_ui.dart';

import '../../core/data/quran_repository.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../quran/surah_reader_screen.dart';

/// Oxirgi o'qilgan oyatni ochadi. Matn to'liq yuklanmaguncha hech narsa
/// ko'rsatilmaydi (design/05: qisman matn ko'rsatilmaydi).
class ContinueReadingScreen extends StatefulWidget {
  const ContinueReadingScreen({super.key, required this.start});
  final VerseRef start;

  @override
  State<ContinueReadingScreen> createState() => _ContinueReadingScreenState();
}

class _ContinueReadingScreenState extends State<ContinueReadingScreen> {
  Future<QuranRepository> _repo = QuranRepository.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<QuranRepository>(
    future: _repo,
    builder: (context, snap) {
      if (snap.hasData && !snap.hasError) {
        return SurahReaderScreen(repo: snap.data!, start: widget.start);
      }
      final failed =
          snap.hasError && snap.connectionState == ConnectionState.done;
      return Scaffold(
        appBar: HidayatAppBar(title: 'Qur\'on'),
        body: failed
            ? StateView(
                icon: HidayatIconId.quran,
                title: 'Qur\'on matni ochilmadi',
                message:
                    'Qayta urinib ko\'ring. Yana ochilmasa, ilovani '
                    'yopib, qaytadan oching.',
                primaryLabel: 'Qayta urinish',
                onPrimary: () => setState(() => _repo = QuranRepository.load()),
                secondaryLabel: 'Orqaga qaytish',
                onSecondary: () => Navigator.of(context).pop(),
              )
            : const SkeletonList(),
      );
    },
  );
}
