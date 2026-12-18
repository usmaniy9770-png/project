import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/widgets/app_ui.dart';
import 'calendar_controller.dart';
import 'calendar_parts.dart';
import 'calendar_view.dart';

/// Alohida ekran sifatida ochiladi (bosh sahifa yoki "Ko'proq" dan).
/// Ko'rsatilayotgan hijriy oy sarlavha panelida turadi.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final _c = CalendarController(
    PrayerService.placeToday(PlaceSettings.instance.place),
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _c,
    builder: (context, _) => Scaffold(
      appBar: HidayatAppBar(
        titleWidget: MonthTitle(_c),
        actions: [...monthArrows(_c), const SizedBox(width: 4)],
      ),
      body: CalendarView(controller: _c),
    ),
  );
}
