import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../services/location_settings.dart';
import '../services/place.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_ui.dart';

/// GPS natijasini foydalanuvchiga tushunarli xabar bilan bildiradi.
String locateMessage(LocateResult r) => switch (r) {
  LocateResult.ok => 'Joylashuv aniqlandi',
  LocateResult.serviceOff =>
    'Qurilmada joylashuv xizmati o\'chiq. Uni yoqing yoki shaharni tanlang',
  LocateResult.denied =>
    'Joylashuvga ruxsat berilmadi. Shaharni ro\'yxatdan tanlang',
  LocateResult.deniedForever =>
    'Ruxsat telefon sozlamalarida yopilgan. Shaharni ro\'yxatdan tanlang',
  LocateResult.failed =>
    'Joylashuvni aniqlab bo\'lmadi. Shaharni ro\'yxatdan tanlang',
};

/// Muammo telefon sozlamalarida bo'lsa — o'sha sozlamani ochadigan amal.
VoidCallback? locateFix(LocateResult? r) => switch (r) {
  LocateResult.serviceOff => Geolocator.openLocationSettings,
  LocateResult.deniedForever => Geolocator.openAppSettings,
  _ => null,
};

/// "Joylashuv" oynasi: GPS yoki shahar ro'yxati. Bosh sahifa, Namoz vaqtlari va
/// Qibla shu bitta oynani ochadi.
Future<void> showLocationSheet(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Joylashuv',
  builder: (_) => const _LocationPicker(),
);

class _LocationPicker extends StatefulWidget {
  const _LocationPicker();

  @override
  State<_LocationPicker> createState() => _LocationPickerState();
}

class _LocationPickerState extends State<_LocationPicker> {
  final _settings = PlaceSettings.instance;
  bool _locating = false;
  LocateResult? _failure;

  Future<void> _gps() async {
    setState(() {
      _locating = true;
      _failure = null;
    });
    final r = await _settings.useGps();
    if (!mounted) return;
    if (r == LocateResult.ok) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _locating = false;
      _failure = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selected = _settings.isGps ? 'gps' : _settings.placeId;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: _locating ? null : _gps,
          icon: _locating
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(selected == 'gps' ? Icons.check : Icons.my_location),
          label: Text(
            _locating
                ? 'Aniqlanmoqda\u2026'
                : selected == 'gps'
                ? 'GPS ishlatilmoqda. Yangilash'
                : 'Joylashuvimni aniqlash',
          ),
        ),
        if (_failure != null) ...[
          const SizedBox(height: AppSpacing.s3),
          Semantics(
            liveRegion: true,
            child: Text(
              locateMessage(_failure!),
              style: AppTypography.bodySm.copyWith(color: AppColors.error),
            ),
          ),
          if (locateFix(_failure) != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: locateFix(_failure),
                child: const Text('Sozlamalarni ochish'),
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.s5),
        const FieldLabel('Yoki shaharni tanlang'),
        const SizedBox(height: AppSpacing.s2),
        for (final p in Places.presets)
          Semantics(
            button: true,
            selected: p.id == selected,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              onTap: () {
                _settings.setPlace(p.id);
                Navigator.pop(context);
              },
              child: Container(
                constraints: const BoxConstraints(
                  minHeight: AppLayout.touchTargetMin + 4,
                ),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
                decoration: BoxDecoration(
                  color: p.id == selected ? AppColors.primary50 : null,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        p.name,
                        style: p.id == selected
                            ? AppTypography.h3.copyWith(
                                fontSize: 16,
                                color: AppColors.primary800,
                              )
                            : AppTypography.body,
                      ),
                    ),
                    if (p.id == selected)
                      const Icon(Icons.check, color: AppColors.primary700),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
