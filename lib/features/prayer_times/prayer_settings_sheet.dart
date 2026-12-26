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

/// Joy, bildirishnoma va hisoblash. O'zgarish darhol saqlanadi.
Future<void> showPrayerSettings(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Vaqt sozlamalari',
  builder: (_) => const _PrayerSettings(),
);

/// Eslatma uchun tanlanadigan daqiqalar (0 = eslatma yo'q).
const _leadOptions = [0, 5, 10, 15, 20, 25, 30, 45, 60];

/// Daqiqa tuzatish: -15..+15.
final _tuneOptions = [for (var i = -15; i <= 15; i++) i];

String _lead(int m) => m == 0 ? 'Yo\'q' : '$m daqiqa oldin';
String _tune(int v) => v == 0 ? 'Yo\'q' : '${v > 0 ? '+' : ''}$v daq';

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
      builder: (context, _) {
        final s = _place;
        final autoName =
            PlaceSettings.methodNames[s.autoMethod] ?? s.autoMethod.name;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Tap(
              label: 'Joylashuv',
              value: s.place.name,
              icon: Icons.location_on_outlined,
              onTap: () => showLocationSheet(context),
            ),
            const _Gap(),
            _SwitchRow(
              title: 'Namoz vaqtida xabar',
              value: _notify.enabled,
              onChanged: _toggle,
            ),
            if (_notify.enabled) ...[
              ..._notice(),
              _DropRow<int>(
                label: 'Oldindan eslatma',
                value: _notify.leadMinutes,
                items: {
                  for (final m in {
                    ..._leadOptions,
                    _notify.leadMinutes,
                  }.toList()..sort())
                    m: _lead(m),
                },
                onChanged: _notify.setLead,
              ),
              _DropRow<NotifySound>(
                label: 'Vaqt kirganda ovoz',
                value: _notify.sound,
                items: {for (final x in NotifySound.values) x: x.label},
                onChanged: _notify.setSound,
              ),
              _TestSound(label: 'Sinab ko\'rish', sound: _notify.sound),
              if (_notify.leadMinutes > 0) ...[
                _DropRow<NotifySound>(
                  label: 'Eslatma ovozi',
                  value: _notify.reminderSound,
                  items: {
                    for (final x in NotifySound.values)
                      if (x != NotifySound.adhan) x: x.label,
                  },
                  onChanged: _notify.setReminderSound,
                ),
                _TestSound(
                  label: 'Eslatmani sinab ko\'rish',
                  sound: _notify.reminderSound,
                ),
              ],
            ],
            const _Gap(),
            _DropRow<CalculationMethod?>(
              label: 'Hisoblash usuli',
              value: s.methodOverride,
              display: s.methodOverride == null
                  ? 'Avto \u00b7 $autoName'
                  : null,
              items: {
                null: 'Avtomatik ($autoName)',
                for (final m in PlaceSettings.methodNames.entries)
                  m.key: m.value,
              },
              onChanged: s.setMethod,
            ),
            _DropRow<Madhab?>(
              label: 'Asr vaqti',
              value: s.madhabOverride,
              display: s.madhabOverride == null
                  ? 'Avto \u00b7 ${_madhab(s.autoMadhab)}'
                  : null,
              items: {
                null: 'Avtomatik (${_madhab(s.autoMadhab)})',
                Madhab.hanafi: 'Hanafiy (2 soya)',
                Madhab.shafi: 'Standart (1 soya)',
              },
              onChanged: s.setMadhab,
            ),
            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Qo\'shimcha',
                  style: AppTypography.h3.copyWith(fontSize: 16),
                ),
                childrenPadding: const EdgeInsets.only(bottom: AppSpacing.s3),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: _more(),
              ),
            ),
          ],
        );
      },
    );
  }

  static String _madhab(Madhab m) =>
      m == Madhab.hanafi ? 'hanafiy' : 'standart';

  List<Widget> _notice() {
    final st = _status;
    if (st == null) return const [];
    if (!st.allowed) {
      return [
        _Notice(
          text: 'Bildirishnomaga ruxsat berilmagan.',
          action: 'Sozlamalarni ochish',
          onAction: Geolocator.openAppSettings,
        ),
      ];
    }
    if (!st.exact) {
      return [
        _Notice(
          text: 'Aniq vaqt ruxsati yo\'q: xabar kechikishi mumkin.',
          action: 'Ruxsat berish',
          onAction: () async {
            await NotificationService.instance.requestPermissions();
            await _refreshStatus();
          },
        ),
      ];
    }
    return const [];
  }

  List<Widget> _more() => [
    const _SubLabel('Daqiqa tuzatish (masjid jadvaliga moslash)'),
    for (final k in PrayerKind.values)
      _DropRow<int>(
        label: k.label,
        value: _place.tune[k] ?? 0,
        items: {for (final v in _tuneOptions) v: _tune(v)},
        onChanged: (v) => _place.setTune(k, v),
      ),
    if (_notify.enabled) ...[
      const SizedBox(height: AppSpacing.s3),
      const _SubLabel('Xabar beriladigan vaqtlar'),
      Wrap(
        spacing: AppSpacing.s2,
        runSpacing: AppSpacing.s2,
        children: [
          for (final k in PrayerKind.values)
            _ChoiceChip(
              label: k.shortLabel,
              selected: _notify.isOn(k),
              onTap: () => _notify.setKind(k, !_notify.isOn(k)),
            ),
        ],
      ),
    ],
    const SizedBox(height: AppSpacing.s3),
    Text(
      'Xabar kelmasa: telefon sozlamalarida HIDAYAT uchun batareya '
      'tejashni o\'chiring.',
      style: AppTypography.bodySm,
    ),
  ];
}

/// Tanlangan ovoz bilan namuna bildirishnoma.
class _TestSound extends StatelessWidget {
  const _TestSound({required this.label, required this.sound});
  final String label;
  final NotifySound sound;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () async {
        await NotificationService.instance.requestPermissions();
        await NotificationService.instance.sendTest(sound);
      },
      icon: const Icon(Icons.notifications_active_outlined, size: 20),
      label: Text(label),
    ),
  );
}

class _Gap extends StatelessWidget {
  const _Gap();
  @override
  Widget build(BuildContext context) => const Divider(height: AppSpacing.s6);
}

class _SubLabel extends StatelessWidget {
  const _SubLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.s1),
    child: Text(text, style: AppTypography.bodySm),
  );
}

bool _big(BuildContext c) => MediaQuery.textScalerOf(c).scale(16) > 21;

/// Qator: chapda nom, o'ngda joriy qiymat. Katta shriftda nom tepada.
class _RowShell extends StatelessWidget {
  const _RowShell({
    required this.label,
    required this.value,
    required this.trailing,
    this.leading,
  });
  final String label;
  final String value;
  final IconData trailing;
  final IconData? leading;

  @override
  Widget build(BuildContext context) {
    final valueText = Text(
      value,
      textAlign: _big(context) ? TextAlign.start : TextAlign.end,
      style: AppTypography.bodySm.copyWith(
        color: AppColors.primary800,
        fontWeight: FontWeight.w600,
        fontVariations: const [FontVariation('wght', 600)],
      ),
    );
    final labelText = Text(label, style: AppTypography.body);
    return Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s2),
      child: Row(
        children: [
          if (leading != null) ...[
            Icon(leading, color: AppColors.primary700),
            const SizedBox(width: AppSpacing.s3),
          ],
          Expanded(
            child: _big(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [labelText, valueText],
                  )
                : Row(
                    children: [
                      Expanded(flex: 4, child: labelText),
                      const SizedBox(width: AppSpacing.s2),
                      Expanded(flex: 5, child: valueText),
                    ],
                  ),
          ),
          const SizedBox(width: AppSpacing.s1),
          Icon(trailing, color: AppColors.ink400),
        ],
      ),
    );
  }
}

/// Bosilganda boshqa oyna ochadigan qator.
class _Tap extends StatelessWidget {
  const _Tap({
    required this.label,
    required this.value,
    required this.onTap,
    this.icon,
  });
  final String label;
  final String value;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '$label: $value',
    excludeSemantics: true,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: _RowShell(
        label: label,
        value: value,
        leading: icon,
        trailing: Icons.chevron_right,
      ),
    ),
  );
}

/// Ochiladigan ro'yxat (dropdown): tanlov shu yerning o'zida.
class _DropRow<T> extends StatelessWidget {
  const _DropRow({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.display,
  });
  final String label;
  final T value;
  final Map<T, String> items;
  final ValueChanged<T> onChanged;

  /// Qiymatdan boshqacha ko'rsatiladigan matn (masalan "Avto · Diyonat").
  final String? display;

  @override
  Widget build(BuildContext context) {
    final shown = display ?? items[value] ?? '';
    return PopupMenuButton<T>(
      tooltip: label,
      initialValue: value,
      position: PopupMenuPosition.under,
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
      onSelected: onChanged,
      itemBuilder: (_) => [
        for (final e in items.entries)
          PopupMenuItem<T>(
            value: e.key,
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    e.value,
                    style: e.key == value
                        ? AppTypography.body.copyWith(
                            color: AppColors.primary800,
                            fontWeight: FontWeight.w600,
                          )
                        : AppTypography.body,
                  ),
                ),
                if (e.key == value)
                  const Icon(Icons.check, color: AppColors.primary700),
              ],
            ),
          ),
      ],
      child: Semantics(
        label: '$label: $shown',
        excludeSemantics: true,
        child: _RowShell(
          label: label,
          value: shown,
          trailing: Icons.arrow_drop_down,
        ),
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
        child: Row(
          children: [
            const Icon(Icons.notifications_none, color: AppColors.primary700),
            const SizedBox(width: AppSpacing.s3),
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

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.action, this.onAction});
  final String text;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Semantics(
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
  );
}
