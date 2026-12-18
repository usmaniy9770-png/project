import 'dart:math' as math;

import 'package:adhan/adhan.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/notify_settings.dart';
import '../../core/services/prayer_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/hidayat_icon.dart';
import '../../core/widgets/location_sheet.dart';
import 'prayer_settings_sheet.dart';
import 'prayer_snapshot.dart';

/// 02 — Namoz vaqtlari: joy va usul bo'yicha hisoblanadi, internet shart emas.
class PrayerTimesView extends StatefulWidget {
  const PrayerTimesView({super.key});

  @override
  State<PrayerTimesView> createState() => _PrayerTimesViewState();
}

class _PrayerTimesViewState extends State<PrayerTimesView>
    with MinuteTicker, AutomaticKeepAliveClientMixin {
  final _settings = PlaceSettings.instance;
  final _notify = NotifySettings.instance;
  int _shift = 0;
  bool _ready = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Boshqa tabga o'tilganda bugunga qaytadi: "Bugungi vaqtlar" kartasi har
  /// doim bugunni ochadi.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!TickerMode.valuesOf(context).enabled) _shift = 0;
  }

  Future<void> _load() async {
    try {
      await Future.wait([_settings.ensureLoaded(), _notify.ensureLoaded()]);
    } on Object catch (_) {}
    if (mounted) setState(() => _ready = true);
  }

  List<PrayerEntry>? _entries(DateTime date) {
    try {
      return PrayerService.forDay(
        _settings.place,
        date,
        _settings.method,
        _settings.madhab,
        tune: _settings.tune,
      );
    } on Object {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (!_ready) return const SkeletonList(rows: 6);
    return ListenableBuilder(
      listenable: Listenable.merge([_settings, _notify]),
      builder: (context, _) {
        final snap = PrayerSnapshot.tryCompute(_settings, now);
        final today = PrayerService.placeToday(_settings.place, now: now);
        final date = DateTime(today.year, today.month, today.day + _shift);
        final entries = _entries(date);
        if (snap == null || entries == null) {
          return StateView(
            icon: HidayatIconId.prayer,
            title: 'Vaqtlarni hisoblab bo\'lmadi',
            message:
                'Bu joyda quyosh chiqishi yoki botishi aniqlanmadi. '
                'Boshqa shaharni tanlang.',
            primaryLabel: 'Shaharni tanlash',
            onPrimary: () => showLocationSheet(context),
            secondaryLabel: _shift == 0 ? 'Qayta urinish' : 'Bugunga qaytish',
            onSecondary: () {
              _shift = 0;
              refreshNow();
            },
          );
        }
        return LayoutBuilder(
          builder: (context, c) {
            final margin = c.maxWidth < 360
                ? AppSpacing.s4
                : c.maxWidth < 600
                ? AppSpacing.s5
                : AppSpacing.s6;
            final inner = math.min(
              c.maxWidth - margin * 2,
              AppLayout.contentMaxWidth,
            );
            final side = (c.maxWidth - inner) / 2;
            final big = MediaQuery.textScalerOf(context).scale(16) > 21;
            final wide = inner >= 552 && !big;
            final nav = _DateNavigator(
              date: date,
              shift: _shift,
              onShift: (d) => setState(() => _shift += d),
              onToday: () => setState(() => _shift = 0),
            );
            final banner = _shift == 0
                ? _NextBanner(snapshot: snap)
                : _BackToToday(onTap: () => setState(() => _shift = 0));
            return ListView(
              padding: EdgeInsets.fromLTRB(
                side,
                AppSpacing.s4,
                side,
                AppSpacing.s6 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                if (!_settings.hasChosenPlace)
                  _SetupCard(
                    icon: Icons.location_on_outlined,
                    title: 'Joylashuvingizni tanlang',
                    message:
                        'Vaqtlar aniq bo\'lishi uchun GPS yoki shaharni '
                        'tanlang. Hozir ${_settings.place.name} ko\'rsatilmoqda.',
                    action: 'Joyni tanlash',
                    onTap: () => showLocationSheet(context),
                  )
                else if (!_notify.enabled)
                  _SetupCard(
                    icon: Icons.notifications_active_outlined,
                    title: 'Namoz vaqti kirganda xabar oling',
                    message:
                        'Ovozli bildirishnoma va oldindan eslatma (5, 10 '
                        'daqiqa yoki o\'zingiz xohlagancha).',
                    action: 'Yoqish',
                    onTap: () => showPrayerSettings(context),
                  ),
                if (!_settings.hasChosenPlace || !_notify.enabled)
                  const SizedBox(height: AppSpacing.s3),
                if (wide)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: nav),
                        const SizedBox(width: AppSpacing.s4),
                        Expanded(child: banner),
                      ],
                    ),
                  )
                else ...[
                  nav,
                  const SizedBox(height: AppSpacing.s3),
                  banner,
                ],
                const SizedBox(height: AppSpacing.s4),
                _TimesCard(
                  entries: entries,
                  snapshot: snap,
                  twoColumns: wide,
                  stacked: big,
                  showArabic: !big && inner >= 300,
                ),
                const SizedBox(height: AppSpacing.s4),
                _CalculationCard(settings: _settings),
              ],
            );
          },
        );
      },
    );
  }
}

/// ‹ Bugun ›: o'rtasi bosilsa bugunga qaytadi.
class _DateNavigator extends StatelessWidget {
  const _DateNavigator({
    required this.date,
    required this.shift,
    required this.onShift,
    required this.onToday,
  });
  final DateTime date;
  final int shift;
  final ValueChanged<int> onShift;
  final VoidCallback onToday;

  @override
  Widget build(BuildContext context) {
    final title = switch (shift) {
      0 => 'Bugun',
      1 => 'Ertaga',
      -1 => 'Kecha',
      _ => weekdayName(date),
    };
    final sub =
        '${HijriDate.fromGregorian(date).short} \u00b7 ${gregorianShort(date)}'
        '${shift.abs() > 180 ? ' ${date.year}' : ''}';
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s2),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Oldingi kun',
            color: AppColors.primary700,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            icon: const Icon(Icons.chevron_left),
            onPressed: () => onShift(-1),
          ),
          Expanded(
            child: Semantics(
              container: true,
              liveRegion: true,
              button: shift != 0,
              label: '$title, $sub${shift == 0 ? '' : '. Bugunga qaytish'}',
              onTap: shift == 0 ? null : onToday,
              child: ExcludeSemantics(
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  onTap: shift == 0 ? null : onToday,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppLayout.touchTargetMin,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.center,
                          style: AppTypography.h3,
                        ),
                        Text(
                          sub,
                          textAlign: TextAlign.center,
                          style: AppTypography.bodySm,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Keyingi kun',
            color: AppColors.primary700,
            constraints: const BoxConstraints.tightFor(width: 48, height: 48),
            icon: const Icon(Icons.chevron_right),
            onPressed: () => onShift(1),
          ),
        ],
      ),
    );
  }
}

/// "Peshingacha 2 soat 14 daqiqa"
class _NextBanner extends StatelessWidget {
  const _NextBanner({required this.snapshot});
  final PrayerSnapshot snapshot;

  @override
  Widget build(BuildContext context) => _BannerBox(
    icon: Icons.schedule,
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '${snapshot.next.kind.label}gacha ',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontVariations: [FontVariation('wght', 600)],
            ),
          ),
          TextSpan(text: snapshot.remaining),
        ],
      ),
      style: AppTypography.body.copyWith(
        color: AppColors.primary900,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );
}

class _BackToToday extends StatelessWidget {
  const _BackToToday({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _BannerBox(
    icon: Icons.today,
    onTap: onTap,
    child: Text(
      'Bugunga qaytish',
      style: AppTypography.body.copyWith(
        color: AppColors.primary800,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
      ),
    ),
  );
}

class _BannerBox extends StatelessWidget {
  const _BannerBox({required this.icon, required this.child, this.onTap});
  final IconData icon;
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    child: AppCard(
      color: AppColors.primary50,
      radius: AppRadius.md,
      shadow: const [],
      border: Border.all(color: AppColors.primary100),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s3,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 24, color: AppColors.primary700),
          const SizedBox(width: AppSpacing.s3),
          Expanded(child: child),
        ],
      ),
    ),
  );
}

class _TimesCard extends StatelessWidget {
  const _TimesCard({
    required this.entries,
    required this.snapshot,
    required this.twoColumns,
    required this.stacked,
    required this.showArabic,
  });
  final List<PrayerEntry> entries;
  final PrayerSnapshot snapshot;
  final bool twoColumns;
  final bool stacked;
  final bool showArabic;

  @override
  Widget build(BuildContext context) {
    Widget column(List<PrayerEntry> list) => Column(
      children: [
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const Divider(),
          _TimeRow(
            entry: list[i],
            next: snapshot.isNext(list[i]),
            past: snapshot.isPast(list[i]),
            stacked: stacked,
            showArabic: showArabic,
          ),
        ],
      ],
    );
    return AppCard(
      padding: EdgeInsets.zero,
      child: twoColumns
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: column(entries.sublist(0, 3))),
                  const VerticalDivider(),
                  Expanded(child: column(entries.sublist(3))),
                ],
              ),
            )
          : column(entries),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.entry,
    required this.next,
    required this.past,
    required this.stacked,
    required this.showArabic,
  });
  final PrayerEntry entry;
  final bool next;
  final bool past;
  final bool stacked;
  final bool showArabic;

  static IconData _icon(PrayerKind k) => switch (k) {
    PrayerKind.fajr => Icons.nights_stay_outlined,
    PrayerKind.sunrise => Icons.wb_twilight,
    PrayerKind.dhuhr => Icons.light_mode,
    PrayerKind.asr => Icons.light_mode_outlined,
    PrayerKind.maghrib => Icons.wb_twilight,
    PrayerKind.isha => Icons.bedtime_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final color = next
        ? AppColors.primary800
        : past
        ? AppColors.ink500
        : AppColors.ink900;
    final weight = next ? 700.0 : 600.0;
    final base = AppTypography.h3.copyWith(
      color: color,
      fontWeight: next ? FontWeight.w700 : FontWeight.w600,
      fontVariations: [FontVariation('wght', weight)],
    );
    final name = Text(
      entry.kind.shortLabel,
      style: base.copyWith(fontSize: 16),
    );
    final time = Text(
      entry.clock,
      style: base.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    );
    return Semantics(
      container: true,
      label:
          '${entry.kind.label} ${entry.clock}'
          '${next
              ? ', keyingi vaqt'
              : past
              ? ', o\'tdi'
              : ''}',
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Container(
              constraints: const BoxConstraints(minHeight: 64),
              color: next ? AppColors.primary50 : null,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s2,
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: next ? AppColors.primary700 : AppColors.primary50,
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Icon(
                      _icon(entry.kind),
                      size: 20,
                      color: next
                          ? Colors.white
                          : past
                          ? AppColors.ink500
                          : AppColors.primary700,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s3),
                  if (stacked)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [name, time],
                      ),
                    )
                  else ...[
                    Expanded(child: name),
                    if (showArabic) ...[
                      Text(
                        entry.kind.arabic,
                        locale: const Locale('ar'),
                        textDirection: TextDirection.rtl,
                        style: AppTypography.arLabel.copyWith(
                          color: next ? AppColors.primary800 : AppColors.ink500,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                    ],
                    time,
                  ],
                ],
              ),
            ),
            if (next)
              const Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ColoredBox(color: AppColors.primary700),
              ),
          ],
        ),
      ),
    );
  }
}

/// Vaqtlar nimaga asoslangani va aniqligi haqida ochiq ma'lumot.
class _CalculationCard extends StatelessWidget {
  const _CalculationCard({required this.settings});
  final PlaceSettings settings;

  @override
  Widget build(BuildContext context) {
    final line = [
      settings.place.name,
      PlaceSettings.methodNames[settings.method] ?? settings.method.name,
      'Asr: ${settings.madhab == Madhab.hanafi ? 'hanafiy' : 'standart'}',
    ].join(' \u00b7 ');
    return AppCard(
      semanticLabel: '$line. Sozlamalarni ochish',
      onTap: () => showPrayerSettings(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.tune, size: 20, color: AppColors.primary700),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Text(
                  line,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.ink900,
                    fontWeight: FontWeight.w600,
                    fontVariations: const [FontVariation('wght', 600)],
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.ink400),
            ],
          ),
          const SizedBox(height: AppSpacing.s2),
          Text(
            'Vaqtlar astronomik hisob. Mahalliy masjid jadvali bilan '
            'solishtirib ko\'ring.',
            style: AppTypography.bodySm,
          ),
        ],
      ),
    );
  }
}

/// Joy yoki bildirishnoma hali sozlanmaganini eslatuvchi karta.
class _SetupCard extends StatelessWidget {
  const _SetupCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.action,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final String message;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.primary50,
    shadow: const [],
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary700),
            const SizedBox(width: AppSpacing.s3),
            Expanded(
              child: Text(
                title,
                style: AppTypography.h3.copyWith(fontSize: 16),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s2),
        Text(message, style: AppTypography.bodySm),
        const SizedBox(height: AppSpacing.s2),
        FilledButton(onPressed: onTap, child: Text(action)),
      ],
    ),
  );
}
