import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../core/theme/app_typography.dart';
import '../core/widgets/app_ui.dart';
import '../core/widgets/hidayat_icon.dart';
import '../features/duas/duas_view.dart';
import '../features/home/home_screen.dart';
import '../features/prayer_times/prayer_settings_sheet.dart';
import '../features/prayer_times/prayer_times_view.dart';
import '../features/qibla/qibla_view.dart';
import '../features/quran/quran_view.dart';
import 'hidayat_bottom_nav.dart';
import 'more_screen.dart';
import 'shell_scope.dart';

/// Asosiy qobiq: 5 tab. Ochilgan tab xotirada qoladi (holati saqlanadi), hali
/// ochilmagani esa qurilmaydi — ilova tez ochilishi uchun.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> with TickerProviderStateMixin {
  int _index = 0;
  int _previous = 0;
  final _opened = {0};

  late final _fade = AnimationController(
    vsync: this,
    duration: AppMotion.fast,
    value: 1,
  );
  late final _prayerTabs = TabController(length: 2, vsync: this);

  /// Bosh sahifada "orqaga" ikkinchi marta bosilsa ilovadan chiqiladi.
  bool _exitArmed = false;
  Timer? _exitTimer;

  static const _items = [
    NavItemData('Bosh sahifa', HidayatIconId.home),
    NavItemData('Namoz', HidayatIconId.prayer),
    NavItemData('Qur\'on', HidayatIconId.quran),
    NavItemData('Duolar', HidayatIconId.dua),
    NavItemData('Ko\'proq', HidayatIconId.more),
  ];

  @override
  void initState() {
    super.initState();
    _fade.addStatusListener((s) {
      if (s == AnimationStatus.completed && mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    _fade.dispose();
    _prayerTabs.dispose();
    super.dispose();
  }

  void _select(ShellTab tab, {bool? qibla}) {
    if (qibla != null) _prayerTabs.index = qibla ? 1 : 0;
    if (tab.index == _index) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _previous = _index;
      _index = tab.index;
      _opened.add(_index);
      _exitArmed = false;
    });
    if (MediaQuery.disableAnimationsOf(context)) {
      _fade.value = 1;
    } else {
      _fade.forward(from: 0);
    }
  }

  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    if (_index != 0) {
      _select(ShellTab.home);
      return;
    }
    setState(() => _exitArmed = true);
    showToast(context, 'Chiqish uchun yana bir marta bosing');
    _exitTimer?.cancel();
    _exitTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _exitArmed = false);
    });
  }

  Widget _tab(int i) => switch (ShellTab.values[i]) {
    ShellTab.home => const HomeScreen(),
    // Boshqa tabda turganda kompas sensori ishlab, batareya sarflamaydi.
    ShellTab.prayer => _PrayerTab(controller: _prayerTabs, active: _index == i),
    ShellTab.quran => const QuranView(),
    ShellTab.duas => const DuasView(),
    ShellTab.more => const MoreScreen(),
  };

  /// Ikki qatlamdan ustkisining shaffofligi o'zgaradi, ostkisi to'liq turadi:
  /// oraliqda fon "chaqnab" ketmaydi.
  Widget _layer(int i) {
    final current = i == _index;
    final leaving = !current && i == _previous && _fade.isAnimating;
    final Animation<double> opacity;
    if (current && _index > _previous) {
      opacity = _fade;
    } else if (leaving && _previous > _index) {
      opacity = ReverseAnimation(_fade);
    } else {
      opacity = kAlwaysCompleteAnimation;
    }
    return Offstage(
      key: ValueKey(i),
      offstage: !current && !leaving,
      child: TickerMode(
        enabled: current,
        child: ExcludeFocus(
          excluding: !current,
          child: IgnorePointer(
            ignoring: !current,
            child: FadeTransition(
              opacity: opacity,
              child: _opened.contains(i) ? _tab(i) : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0 && _exitArmed,
      onPopInvokedWithResult: _onBack,
      child: ShellScope(
        select: _select,
        child: Scaffold(
          body: AnimatedBuilder(
            animation: _prayerTabs,
            builder: (context, _) => Stack(
              fit: StackFit.expand,
              children: [for (var i = 0; i < _items.length; i++) _layer(i)],
            ),
          ),
          bottomNavigationBar: HidayatBottomNav(
            items: _items,
            currentIndex: _index,
            onSelected: (i) => _select(ShellTab.values[i]),
          ),
        ),
      ),
    );
  }
}

/// "Namoz" tabi: Vaqtlar va Qibla.
class _PrayerTab extends StatelessWidget {
  const _PrayerTab({required this.controller, required this.active});
  final TabController controller;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final low = MediaQuery.sizeOf(context).height < 480;
    final qibla = controller.index == 1;
    final tabs = TabBar(
      controller: controller,
      isScrollable: low,
      tabAlignment: low ? TabAlignment.start : null,
      indicator: const UnderlineTabIndicator(
        borderSide: BorderSide(color: AppColors.goldLight, width: 3),
        borderRadius: BorderRadius.vertical(top: Radius.circular(3)),
        insets: EdgeInsets.symmetric(horizontal: AppSpacing.s2),
      ),
      labelStyle: AppTypography.body.copyWith(
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
      ),
      tabs: [
        for (final t in const ['Vaqtlar', 'Qibla'])
          Tab(
            height: low
                ? AppLayout.appBarHeight
                : math.max(AppLayout.touchTargetMin, scaler.scale(24) + 12),
            text: t,
          ),
      ],
    );
    return Scaffold(
      appBar: HidayatAppBar(
        title: qibla ? 'Qibla' : 'Namoz vaqtlari',
        // Landshaftda balandlik kam: tablar sarlavha o'rniga chiqadi.
        titleWidget: low ? tabs : null,
        bottom: low ? null : tabs,
        actions: [if (!qibla) const PrayerSettingsButton()],
      ),
      body: TabBarView(
        controller: controller,
        children: [
          const PrayerTimesView(),
          active ? const QiblaView() : const SizedBox.shrink(),
        ],
      ),
    );
  }
}
