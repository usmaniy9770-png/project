import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../services/city_search.dart';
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
  final _query = TextEditingController();
  Timer? _debounce;
  bool _locating = false;
  LocateResult? _failure;

  /// null — qidiruv yo'q; [] — topilmadi.
  List<Place>? _results;
  bool _searching = false;
  bool _offline = false;
  int _searchId = 0;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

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

  void _onQuery(String text) {
    _debounce?.cancel();
    final q = text.trim();
    if (q.length < 2) {
      setState(() {
        _results = null;
        _searching = false;
        _offline = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 450), () => _search(q));
  }

  Future<void> _search(String q) async {
    final id = ++_searchId;
    final r = await CitySearch.search(q);
    if (!mounted || id != _searchId) return;
    setState(() {
      _searching = false;
      _offline = r == null;
      _results = r ?? const [];
    });
  }

  void _pick(Place p) {
    if (Places.isPreset(p.id)) {
      _settings.setPlace(p.id);
    } else {
      _settings.setCustomPlace(p);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final selected = _settings.isGps ? 'gps' : _settings.placeId;
    final searching = _results != null || _searching;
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
        const FieldLabel('Dunyodagi istalgan shaharni qidiring'),
        const SizedBox(height: AppSpacing.s2),
        TextField(
          controller: _query,
          onChanged: _onQuery,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Masalan: Ankara, London, Jakarta',
            prefixIcon: Icon(Icons.search),
          ),
        ),
        const SizedBox(height: AppSpacing.s3),
        if (searching) ..._searchBody() else ..._lists(selected),
      ],
    );
  }

  List<Widget> _searchBody() {
    if (_searching && _results == null) {
      return const [
        Padding(
          padding: EdgeInsets.all(AppSpacing.s4),
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
      ];
    }
    if (_offline) {
      return [
        Text(
          'Qidirish uchun internet kerak. Quyidagi ro\'yxatdan tanlang yoki '
          'GPS ishlating.',
          style: AppTypography.bodySm.copyWith(color: AppColors.error),
        ),
        const SizedBox(height: AppSpacing.s3),
        ..._lists(_settings.placeId),
      ];
    }
    final r = _results ?? const [];
    if (r.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.s3),
          child: Text(
            'Hech narsa topilmadi. Shahar nomini lotin yoki ingliz harflarida '
            'yozib ko\'ring.',
            style: AppTypography.bodySm,
          ),
        ),
      ];
    }
    return [for (final p in r) _row(p, false)];
  }

  List<Widget> _lists(String selected) {
    final recent = _settings.recent;
    return [
      if (recent.isNotEmpty) ...[
        const FieldLabel('Oxirgi tanlanganlar'),
        const SizedBox(height: AppSpacing.s2),
        for (final p in recent) _row(p, p.id == selected),
        const SizedBox(height: AppSpacing.s4),
      ],
      const FieldLabel('Mashhur shaharlar'),
      const SizedBox(height: AppSpacing.s2),
      for (final p in Places.presets) _row(p, p.id == selected),
    ];
  }

  Widget _row(Place p, bool selected) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      onTap: () => _pick(p),
      child: Container(
        constraints: const BoxConstraints(
          minHeight: AppLayout.touchTargetMin + 4,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s3,
          vertical: AppSpacing.s2,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary50 : null,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    style: selected
                        ? AppTypography.h3.copyWith(
                            fontSize: 16,
                            color: AppColors.primary800,
                          )
                        : AppTypography.body,
                  ),
                  if (p.region != null)
                    Text(p.region!, style: AppTypography.bodySm),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check, color: AppColors.primary700),
          ],
        ),
      ),
    ),
  );
}
