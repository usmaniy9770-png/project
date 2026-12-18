import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/notify_settings.dart';
import '../../core/services/prayer_kind.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_ui.dart';
import '../../core/widgets/location_sheet.dart';

/// Yuqori paneldagi sozlamalar tugmasi.
class PrayerSettingsButton extends StatelessWidget {
  const PrayerSettingsButton({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(right: AppSpacing.s1),
    child: IconButton(
      tooltip: 'Vaqt sozlamalari',
      icon: const Icon(Icons.settings_outlined),
      onPressed: () => showPrayerSettings(context),
    ),
  );
}

/// Joy, bildirishnoma va hisoblash usuli. O'zgarish darhol saqlanadi.
Future<void> showPrayerSettings(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Vaqt sozlamalari',
  builder: (_) => const _PrayerSettings(),
);

class _PrayerSettings extends StatefulWidget {
  const _PrayerSettings();

  @override
  State<_PrayerSettings> createState() => _PrayerSettingsState();
}

class _PrayerSettingsState extends State<_PrayerSettings> {
  final _place = PlaceSettings.instance;
  final _notify = NotifySettings.instance;
  NotifyStatus? _status;

  @override
  void initState() {
    super.initState();
    _notify.ensureLoaded();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    final st = await NotificationService.instance.status();
    if (mounted) setState(() => _status = st);
  }

  Future<void> _toggle(bool on) async {
    if (!on) {
      await _notify.setEnabled(false);
      return;
    }
    final st = await NotificationService.instance.requestPermissions();
    await _notify.setEnabled(true);
    if (mounted) setState(() => _status = st);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_place, _notify]),
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FieldLabel('Joylashuv'),
          const SizedBox(height: AppSpacing.s2),
          AppCard(
            color: AppColors.surfaceAlt,
            radius: AppRadius.md,
            shadow: const [],
            semanticLabel: '${_place.place.name}. Joyni o\'zgartirish',
            onTap: () => showLocationSheet(context),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.primary700,
                ),
                const SizedBox(width: AppSpacing.s3),
                Expanded(
                  child: Text(
                    _place.place.name,
                    style: AppTypography.h3.copyWith(fontSize: 16),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.ink400),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          const FieldLabel('Bildirishnoma'),
          const SizedBox(height: AppSpacing.s2),
          _SwitchRow(
            title: 'Namoz vaqti kirganda xabar berish',
            value: _notify.enabled,
            onChanged: _toggle,
          ),
          ..._notificationBody(context),
          const SizedBox(height: AppSpacing.s5),
          const FieldLabel('Hisoblash'),
          const SizedBox(height: AppSpacing.s2),
          _CalcSummary(place: _place),
          const SizedBox(height: AppSpacing.s2),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Qo\'shimcha sozlamalar',
                style: AppTypography.h3.copyWith(fontSize: 16),
              ),
              subtitle: Text(
                'Usul, Asr, daqiqa tuzatish, har bir namoz',
                style: AppTypography.bodySm,
              ),
              childrenPadding: const EdgeInsets.only(bottom: AppSpacing.s4),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              children: _advanced(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _notificationBody(BuildContext context) {
    if (!_notify.enabled) return const [];
    final st = _status;
    return [
      if (st != null && !st.allowed)
        _Notice(
          text:
              'Bildirishnomaga ruxsat berilmagan. Telefon sozlamalarida '
              'HIDAYAT uchun bildirishnomalarni yoqing.',
          action: 'Sozlamalarni ochish',
          onAction: Geolocator.openAppSettings,
        )
      else if (st != null && !st.exact)
        _Notice(
          text:
              'Aniq vaqt ruxsati yo\'q: bildirishnoma bir necha daqiqa '
              'kechikishi mumkin.',
          action: 'Ruxsat berish',
          onAction: () async {
            await NotificationService.instance.requestPermissions();
            await _refreshStatus();
          },
        ),
      const SizedBox(height: AppSpacing.s4),
      const FieldLabel('Oldindan eslatma'),
      const SizedBox(height: AppSpacing.s2),
      Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: [
          for (final m in NotifySettings.leadPresets)
            _ChoiceChip(
              label: m == 0 ? 'Yo\'q' : '$m daq',
              selected: _notify.leadMinutes == m,
              onTap: () => _notify.setLead(m),
            ),
          if (!NotifySettings.leadPresets.contains(_notify.leadMinutes))
            _ChoiceChip(
              label: '${_notify.leadMinutes} daq',
              selected: true,
              onTap: () {},
            ),
        ],
      ),
      const SizedBox(height: AppSpacing.s4),
      const FieldLabel('Ovoz'),
      const SizedBox(height: AppSpacing.s2),
      SegmentedChoice<NotifySound>(
        options: const {
          NotifySound.adhan: 'Azon',
          NotifySound.system: 'Odatiy',
          NotifySound.alarm: 'Signal',
          NotifySound.silent: 'Ovozsiz',
        },
        value: _notify.sound,
        onChanged: _notify.setSound,
      ),
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          onPressed: () async {
            await NotificationService.instance.requestPermissions();
            await NotificationService.instance.sendTest();
          },
          icon: const Icon(Icons.notifications_active_outlined, size: 20),
          label: const Text('Sinab ko\'rish'),
        ),
      ),
    ];
  }

  List<Widget> _advanced(BuildContext context) {
    final s = _place;
    return [
      const FieldLabel('Hisoblash usuli'),
      const SizedBox(height: AppSpacing.s2),
      _MethodRow(
        label:
            'Avtomatik \u2014 ${PlaceSettings.methodNames[s.autoMethod] ?? s.autoMethod.name}',
        selected: s.methodOverride == null,
        onTap: () => s.setMethod(null),
      ),
      for (final m in PlaceSettings.methodNames.entries)
        _MethodRow(
          label: m.value,
          selected: s.methodOverride == m.key,
          onTap: () => s.setMethod(m.key),
        ),
      const SizedBox(height: AppSpacing.s4),
      const FieldLabel('Asr vaqti'),
      const SizedBox(height: AppSpacing.s2),
      SegmentedChoice<Madhab?>(
        options: const {
          null: 'Avto',
          Madhab.hanafi: 'Hanafiy',
          Madhab.shafi: 'Standart',
        },
        value: s.madhabOverride,
        onChanged: s.setMadhab,
      ),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s2),
        child: Text(
          'Hanafiy: 2 soya (O\'zbekiston, Pokiston). Standart: 1 soya '
          '(Turkiya Diyonat, Arabiston va boshqalar).',
          style: AppTypography.bodySm,
        ),
      ),
      const SizedBox(height: AppSpacing.s5),
      const FieldLabel('Daqiqa tuzatish'),
      Padding(
        padding: const EdgeInsets.only(top: AppSpacing.s1),
        child: Text(
          'Mahalliy masjid jadvali bilan farq bo\'lsa, har bir vaqtni '
          'daqiqalarda suring.',
          style: AppTypography.bodySm,
        ),
      ),
      for (final k in PrayerKind.values)
        _StepperRow(
          label: k.label,
          value: s.tune[k] ?? 0,
          min: -30,
          max: 30,
          format: (v) => v == 0 ? 'Yo\'q' : '${v > 0 ? '+' : ''}$v daq',
          onChanged: (v) => s.setTune(k, v),
        ),
      if (_notify.enabled) ...[
        const SizedBox(height: AppSpacing.s5),
        const FieldLabel('Eslatma vaqti'),
        _StepperRow(
          label: 'Necha daqiqa oldin',
          value: _notify.leadMinutes,
          min: 0,
          max: NotifySettings.maxLead,
          format: (v) => v == 0 ? 'Yo\'q' : '$v daq',
          onChanged: _notify.setLead,
        ),
        const SizedBox(height: AppSpacing.s4),
        const FieldLabel('Qaysi vaqtlar uchun xabar'),
        for (final k in PrayerKind.values)
          _SwitchRow(
            title: k.label,
            value: _notify.isOn(k),
            onChanged: (v) => _notify.setKind(k, v),
          ),
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.s3),
          child: Text(
            'Xabar kelmasa: telefon sozlamalarida HIDAYAT uchun batareya '
            'tejashni o\'chiring (Xiaomi, Samsung, Huawei, Oppo telefonlarida '
            'ayniqsa muhim) va "Avtomatik ishga tushish"ga ruxsat bering.',
            style: AppTypography.bodySm,
          ),
        ),
      ],
    ];
  }
}

/// Tanlangan joy uchun amalda ishlatilayotgan usul.
class _CalcSummary extends StatelessWidget {
  const _CalcSummary({required this.place});
  final PlaceSettings place;

  @override
  Widget build(BuildContext context) {
    final auto = place.methodOverride == null;
    final name = PlaceSettings.methodNames[place.method] ?? place.method.name;
    final asr = place.madhab == Madhab.hanafi ? 'hanafiy' : 'standart';
    return AppCard(
      color: AppColors.surfaceAlt,
      radius: AppRadius.md,
      shadow: const [],
      semanticLabel: '$name, Asr $asr',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: AppTypography.h3.copyWith(fontSize: 16)),
          const SizedBox(height: AppSpacing.s1),
          Text(
            '${auto ? 'Mamlakat bo\'yicha avtomatik' : 'Qo\'lda tanlangan'}'
            ' \u00b7 Asr: $asr',
            style: AppTypography.bodySm,
          ),
        ],
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
        child: Row(
          children: [
            Expanded(child: Text(title, style: AppTypography.body)),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    ),
  );
}

class _ChoiceChip extends StatelessWidget {
  const _ChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s3),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary700 : AppColors.surfaceSunken,
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppLayout.touchTargetMin,
            minWidth: 48,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              label,
              style: AppTypography.bodySm.copyWith(
                color: selected ? AppColors.surface : AppColors.ink700,
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });
  final String label;
  final int value;
  final int min;
  final int max;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final big = MediaQuery.textScalerOf(context).scale(16) > 21;
    final controls = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: '$label: kamaytirish',
          onPressed: value > min ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 64),
          child: Text(
            format(value),
            textAlign: TextAlign.center,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.ink900,
              fontWeight: FontWeight.w600,
              fontVariations: const [FontVariation('wght', 600)],
            ),
          ),
        ),
        IconButton(
          tooltip: '$label: ko\'paytirish',
          onPressed: value < max ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: big ? const EdgeInsets.only(top: AppSpacing.s2) : null,
      child: big
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.body),
                controls,
              ],
            )
          : Row(
              children: [
                Expanded(child: Text(label, style: AppTypography.body)),
                controls,
              ],
            ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.action, this.onAction});
  final String text;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.s2),
    child: Semantics(
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: AppTypography.bodySm.copyWith(color: AppColors.warning),
          ),
          TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    ),
  );
}

class _MethodRow extends StatelessWidget {
  const _MethodRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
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
              child: Text(
                label,
                style: selected
                    ? AppTypography.h3.copyWith(
                        fontSize: 16,
                        color: AppColors.primary800,
                      )
                    : AppTypography.body,
              ),
            ),
            if (selected) const Icon(Icons.check, color: AppColors.primary700),
          ],
        ),
      ),
    ),
  );
}
