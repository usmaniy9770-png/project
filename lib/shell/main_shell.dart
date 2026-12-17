import 'package:material_ui/material_ui.dart';

import '../core/widgets/hidayat_icon.dart';
import '../features/duas/duas_view.dart';
import '../features/home/home_screen.dart';
import '../features/prayer_times/prayer_times_view.dart';
import '../features/qibla/qibla_view.dart';
import '../features/quran/quran_view.dart';
import 'hidayat_bottom_nav.dart';
import 'more_screen.dart';

/// Asosiy qobiq: 5 tab. IndexedStack tab holatini saqlaydi.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _items = [
    NavItemData('Bosh sahifa', HidayatIconId.home),
    NavItemData('Namoz', HidayatIconId.prayer),
    NavItemData('Qur\'on', HidayatIconId.quran),
    NavItemData('Duolar', HidayatIconId.dua),
    NavItemData('Ko\'proq', HidayatIconId.more),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          HomeScreen(),
          _PrayerTab(),
          _SimpleTab(title: 'Qur\'on', child: QuranView()),
          _SimpleTab(title: 'Duolar', child: DuasView()),
          MoreScreen(),
        ],
      ),
      bottomNavigationBar: HidayatBottomNav(
        items: _items,
        currentIndex: _index,
        onSelected: (i) => setState(() => _index = i),
      ),
    );
  }
}

class _SimpleTab extends StatelessWidget {
  const _SimpleTab({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(title)), body: child);
}

/// "Namoz" tabi: Vaqtlar va Qibla sub-tablari.
class _PrayerTab extends StatelessWidget {
  const _PrayerTab();

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Namoz'),
          bottom: const TabBar(tabs: [
            Tab(text: 'Vaqtlar'),
            Tab(text: 'Qibla'),
          ]),
        ),
        body: const TabBarView(children: [PrayerTimesView(), QiblaView()]),
      ),
    );
  }
}
