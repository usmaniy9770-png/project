import 'package:material_ui/material_ui.dart';

import '../../features/asmaul_husna/asmaul_husna_screen.dart';
import '../../features/calendar/calendar_screen.dart';
import '../../features/duas/duas_screen.dart';
import '../../features/prayer_times/prayer_times_screen.dart';
import '../../features/qibla/qibla_screen.dart';
import '../../features/quran/quran_screen.dart';
import '../../features/salah_guide/salah_guide_screen.dart';
import '../../features/tasbeh/tasbeh_screen.dart';
import '../../features/wudu_guide/wudu_guide_screen.dart';
import '../../shell/shell_scope.dart';
import '../widgets/app_ui.dart';
import '../widgets/hidayat_icon.dart';

/// V1.0 ning 10 moduli (01 "Bosh sahifa" tab sifatida alohida).
/// Yangi modul qo'shish yoki olib tashlash — faqat foydalanuvchi ruxsati bilan.
enum AppModule {
  prayerTimes('Namoz vaqtlari', 'Bugungi vaqtlar', HidayatIconId.prayer),
  qibla('Qibla', 'Kompas', HidayatIconId.qibla),
  tasbeh('Zikr', 'Tasbeh hisoblagich', HidayatIconId.zikr),
  calendar('Kalendar', 'Hijriy / milodiy', HidayatIconId.calendar),
  asmaulHusna('Asmaul Husna', '99 go\'zal ism', HidayatIconId.asmaHusna),
  quran('Qur\'on', '114 sura', HidayatIconId.quran),
  duas('Duolar', 'Qur\'ondagi duolar', HidayatIconId.dua),
  salahGuide('Namoz o\'rgatish', 'Qadamba-qadam', HidayatIconId.salah),
  wuduGuide('Tahorat o\'rgatish', 'Qadamba-qadam', HidayatIconId.wudu);

  const AppModule(this.title, this.subtitle, this.icon);

  final String title;
  final String subtitle;
  final HidayatIconId icon;

  Widget buildScreen() => switch (this) {
    AppModule.prayerTimes => const PrayerTimesScreen(),
    AppModule.qibla => const QiblaScreen(),
    AppModule.tasbeh => const TasbehScreen(),
    AppModule.calendar => const CalendarScreen(),
    AppModule.asmaulHusna => const AsmaulHusnaScreen(),
    AppModule.quran => const QuranScreen(),
    AppModule.duas => const DuasScreen(),
    AppModule.salahGuide => const SalahGuideScreen(),
    AppModule.wuduGuide => const WuduGuideScreen(),
  };

  /// Modulning o'z tabi bo'lsa — shu tabga o'tadi (pastki navigatsiya joyida
  /// qoladi); bo'lmasa yangi ekran ochiladi.
  void open(BuildContext context) {
    final shell = ShellScope.maybeOf(context);
    if (shell != null) {
      switch (this) {
        case AppModule.prayerTimes:
          return shell.select(ShellTab.prayer, qibla: false);
        case AppModule.qibla:
          return shell.select(ShellTab.prayer, qibla: true);
        case AppModule.quran:
          return shell.select(ShellTab.quran);
        case AppModule.duas:
          return shell.select(ShellTab.duas);
        default:
      }
    }
    Navigator.of(context).push(appRoute<void>((_) => buildScreen()));
  }
}
