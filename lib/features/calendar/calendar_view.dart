import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/status_banner.dart';
import 'calendar_controller.dart';
import 'calendar_parts.dart';

/// 05 — Islomiy kalendar: hijriy oy setkasi, har kunda milodiy sana.
/// Hisob jadvali — Umm al-Qura. Bayram va voqealar V1.0 tarkibida yo'q.
class CalendarView extends StatefulWidget {
  const CalendarView({super.key, this.controller});

  /// Berilsa oy nomi sarlavha panelida ko'rinadi; berilmasa setka ustida.
  final CalendarController? controller;

  @override
  State<CalendarView> createState() => _CalendarViewState();
}

class _CalendarViewState extends State<CalendarView>
    with WidgetsBindingObserver {
  final _settings = PlaceSettings.instance;
  late final CalendarController _c =
      widget.controller ??
      CalendarController(PrayerService.placeToday(_settings.place));
  bool _browseAnyway = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings.addListener(_refreshToday);
    _settings.ensureLoaded();
  }

  // Ilova tunda ochiq qolsa, qaytganda "bugun" yangilanadi.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshToday();
  }

  void _refreshToday() =>
      _c.updateToday(PrayerService.placeToday(_settings.place));

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _settings.removeListener(_refreshToday);
    if (widget.controller == null) _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _c,
    builder: (context, _) {
      if (_c.todayHijri == null && !_browseAnyway) {
        return StateView(
          icon: HidayatIconId.calendar,
          title: 'Sanani hisoblab bo\'lmadi',
          message:
              'Telefondagi sana kalendar jadvalidan tashqarida. '
              'Telefon sozlamalarida sanani to\'g\'rilang.',
          primaryLabel: 'Qayta tekshirish',
          onPrimary: _refreshToday,
          secondaryLabel: 'Kalendarni ko\'rish',
          onSecondary: () => setState(() => _browseAnyway = true),
        );
      }
      return LayoutBuilder(builder: (context, box) => _content(box));
    },
  );

  Widget _content(BoxConstraints box) {
    final wide = box.maxWidth >= 600;
    final narrow = box.maxWidth < 360;
    final bigText = MediaQuery.textScalerOf(context).scale(10) > 13;
    final standalone = widget.controller == null;

    final header = SelectedDayCard(_c);
    final grid = AppCard(
      padding: EdgeInsets.fromLTRB(
        narrow ? 4 : AppSpacing.s2,
        AppSpacing.s3,
        narrow ? 4 : AppSpacing.s2,
        AppSpacing.s4,
      ),
      child: Column(
        children: [
          if (standalone || bigText) ...[
            MonthRow(_c, arrows: standalone),
            const SizedBox(height: AppSpacing.s2),
          ],
          MonthGrid(_c),
          const SizedBox(height: AppSpacing.s3),
          const CalendarLegend(),
        ],
      ),
    );
    final after = [
      if (!_c.atToday && _c.todayHijri != null) ...[
        OutlinedButton.icon(
          onPressed: _c.backToToday,
          icon: const Icon(Icons.today, size: 20),
          label: const Text('Bugunga qaytish'),
        ),
        const SizedBox(height: AppSpacing.s4),
      ],
      const StatusBanner(
        kind: StatusKind.warning,
        message:
            'Sanalar Umm al-Qura hisobi bo\'yicha. Oy ko\'rinishiga qarab '
            'mahalliy e\'londan 1-2 kun farq qilishi mumkin.',
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.s4),
      child: ContentBox(
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: grid),
                  const SizedBox(width: AppSpacing.s4),
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        header,
                        const SizedBox(height: AppSpacing.s4),
                        ...after,
                      ],
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  const SizedBox(height: AppSpacing.s4),
                  grid,
                  const SizedBox(height: AppSpacing.s4),
                  ...after,
                ],
              ),
      ),
    );
  }
}
