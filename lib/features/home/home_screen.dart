import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/surah_names.dart';
import '../../core/modules/app_module.dart';
import '../../core/services/location_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/location_sheet.dart';
import '../../core/widgets/module_card.dart';
import '../../core/widgets/prayer_hero_card.dart';
import '../../core/widgets/status_banner.dart';
import '../prayer_times/prayer_snapshot.dart';
import '../quran/quran_store.dart';
import 'continue_reading_screen.dart';
import 'today_times_card.dart';

/// 01 — Bosh sahifa: "Hozir nima muhim" — keyingi namozgacha qolgan vaqt.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with MinuteTicker {
  final _settings = PlaceSettings.instance;
  final _quran = QuranStore.instance;
  late final _changes = Listenable.merge([_settings, _quran]);
  bool _ready = false;

  static const _grid = [
    AppModule.quran,
    AppModule.duas,
    AppModule.asmaulHusna,
    AppModule.calendar,
    AppModule.salahGuide,
    AppModule.wuduGuide,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Saqlangan sozlamalar o'qilmasa ham ilova standart qiymatlar bilan ishlaydi.
  Future<void> _load() async {
    try {
      await Future.wait([_settings.ensureLoaded(), _quran.ensureLoaded()]);
    } on Object catch (_) {}
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _refresh() async {
    if (_settings.isGps) {
      await _settings.useGps();
      if (!mounted) return;
    }
    refreshNow();
    if (_settings.gpsFailure == null) showToast(context, 'Vaqtlar yangilandi');
  }

  static String _gpsMessage(LocateResult r) =>
      '${r == LocateResult.serviceOff ? 'Joylashuv xizmati o\'chiq' : 'Joylashuv yangilanmadi'}. '
      'Vaqtlar oxirgi aniqlangan joy bo\'yicha ko\'rsatilmoqda.';

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: const Color(0x00000000),
      ),
      child: ColoredBox(
        color: AppColors.surfaceAlt,
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: AppColors.primary700,
            backgroundColor: AppColors.surface,
            onRefresh: _refresh,
            child: LayoutBuilder(
              builder: (context, c) => ListenableBuilder(
                listenable: _changes,
                builder: (context, _) => _content(context, c.maxWidth),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, double width) {
    final margin = width < 360
        ? AppSpacing.s4
        : width < 600
        ? AppSpacing.s5
        : AppSpacing.s6;
    final inner = math.min(width - margin * 2, AppLayout.contentMaxWidth);
    final side = (width - inner) / 2;
    final big = MediaQuery.textScalerOf(context).scale(16) > 21;
    final wide = inner >= 552;

    final snap = _ready ? PrayerSnapshot.tryCompute(_settings, now) : null;
    final failed = _ready && snap == null;
    final today = PrayerService.placeToday(_settings.place, now: now);
    void openPrayer() => AppModule.prayerTimes.open(context);
    final last = _quran.last;
    final gpsFailure = _settings.isGps ? _settings.gpsFailure : null;

    final hero = PrayerHeroCard(
      snapshot: snap,
      onTap: snap == null ? null : openPrayer,
    );
    final half = (inner - AppSpacing.s4) / 2;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(side, AppSpacing.s4, side, AppSpacing.s6),
      children: [
        _Greeting(date: today, place: _settings.place.name, wide: wide && !big),
        const SizedBox(height: AppSpacing.s3),
        if (gpsFailure != null) ...[
          _GpsBanner(
            message: _gpsMessage(gpsFailure),
            onRetry: _refresh,
            onFix: locateFix(gpsFailure),
            onPick: () => showLocationSheet(context),
          ),
          const SizedBox(height: AppSpacing.s4),
        ],
        if (failed)
          _TimesFailed(onRetry: _refresh)
        else if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: hero),
                const SizedBox(width: AppSpacing.s4),
                Expanded(
                  child: TodayTimesCard(
                    snapshot: snap,
                    width: half,
                    titled: true,
                    onTap: openPrayer,
                  ),
                ),
              ],
            ),
          )
        else ...[
          hero,
          const SizedBox(height: AppSpacing.s4),
          TodayTimesCard(snapshot: snap, width: inner, onTap: openPrayer),
        ],
        const SizedBox(height: AppSpacing.s4),
        _Rows(
          columns: big && !wide ? 1 : 2,
          children: [
            for (final m in const [AppModule.qibla, AppModule.tasbeh])
              ModuleCard(
                module: m,
                horizontal: true,
                iconSize: 40,
                showSubtitle: wide,
              ),
          ],
        ),
        if (last != null) ...[
          const SizedBox(height: AppSpacing.s4),
          _ContinueCard(
            place:
                '${uzbekSurahNames[last.surah - 1]} \u00b7 ${last.verse}-oyat',
            onTap: () => Navigator.of(
              context,
            ).push(appRoute<void>((_) => ContinueReadingScreen(start: last))),
          ),
        ],
        const SizedBox(height: AppSpacing.s6),
        const SectionTitle('Bo\'limlar'),
        _Rows(
          columns: wide
              ? 3
              : big
              ? 1
              : 2,
          children: [
            for (final m in _grid)
              ModuleCard(
                module: m,
                horizontal: big || wide,
                iconSize: width < 360 ? 40 : (big || wide ? 48 : 56),
              ),
          ],
        ),
      ],
    );
  }
}

/// Teng balandlikdagi qatorlar: balandlik matnga qarab o'sadi.
class _Rows extends StatelessWidget {
  const _Rows({required this.columns, required this.children});
  final int columns;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var r = 0; r < children.length; r += columns) ...[
        if (r > 0) const SizedBox(height: AppSpacing.s3),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = r; i < r + columns; i++) ...[
                if (i > r) const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: i < children.length
                      ? children[i]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );
}

/// Hijriy sana (katta), milodiy sana va joylashuv.
class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.date,
    required this.place,
    required this.wide,
  });
  final DateTime date;
  final String place;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final dates = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            HijriDate.fromGregorian(date).long,
            style: AppTypography.h2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          '${gregorianLong(date)} \u00b7 ${weekdayName(date)}',
          style: AppTypography.bodySm,
        ),
      ],
    );
    final location = Semantics(
      container: true,
      button: true,
      label: 'Joylashuv: $place. O\'zgartirish',
      onTap: () => showLocationSheet(context),
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => showLocationSheet(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppLayout.touchTargetMin,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.location_on,
                  size: 18,
                  color: AppColors.primary700,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Wrap(
                    spacing: AppSpacing.s3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        place,
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.ink900,
                          fontWeight: FontWeight.w600,
                          fontVariations: const [FontVariation('wght', 600)],
                        ),
                      ),
                      Text(
                        'O\'zgartirish',
                        style: AppTypography.bodySm.copyWith(
                          color: AppColors.primary700,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColors.primary200,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (wide) {
      return Row(
        children: [
          Expanded(child: dates),
          location,
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [dates, location],
    );
  }
}

class _GpsBanner extends StatelessWidget {
  const _GpsBanner({
    required this.message,
    required this.onRetry,
    required this.onPick,
    this.onFix,
  });
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onPick;
  final VoidCallback? onFix;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Semantics(
        liveRegion: true,
        child: StatusBanner(kind: StatusKind.warning, message: message),
      ),
      Wrap(
        spacing: AppSpacing.s2,
        children: [
          if (onFix != null)
            TextButton(
              onPressed: onFix,
              child: const Text('Sozlamalarni ochish'),
            ),
          TextButton(onPressed: onRetry, child: const Text('Qayta urinish')),
          TextButton(onPressed: onPick, child: const Text('Shaharni tanlash')),
        ],
      ),
    ],
  );
}

class _TimesFailed extends StatelessWidget {
  const _TimesFailed({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: const EdgeInsets.all(AppSpacing.s5),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Vaqtlarni hisoblab bo\'lmadi', style: AppTypography.h3),
        const SizedBox(height: AppSpacing.s1),
        Text(
          'Bu joyda bugun quyosh chiqishi yoki botishi aniqlanmadi. '
          'Boshqa shaharni tanlang.',
          style: AppTypography.bodySm,
        ),
        const SizedBox(height: AppSpacing.s4),
        FilledButton(
          onPressed: () => showLocationSheet(context),
          child: const Text('Shaharni tanlash'),
        ),
        const SizedBox(height: AppSpacing.s2),
        OutlinedButton(onPressed: onRetry, child: const Text('Qayta urinish')),
      ],
    ),
  );
}

class _ContinueCard extends StatelessWidget {
  const _ContinueCard({required this.place, required this.onTap});
  final String place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.primary50,
    shadow: const [],
    border: Border.all(color: AppColors.primary100),
    semanticLabel: 'Davom ettirish: $place',
    onTap: onTap,
    child: Row(
      children: [
        const HidayatIcon(HidayatIconId.quran, size: 40),
        const SizedBox(width: AppSpacing.s3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DAVOM ETTIRISH',
                style: AppTypography.overline.copyWith(
                  color: AppColors.primary700,
                ),
              ),
              const SizedBox(height: 2),
              Text(place, style: AppTypography.h3.copyWith(fontSize: 16)),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.s2),
        const Icon(Icons.chevron_right, color: AppColors.primary700),
      ],
    ),
  );
}
