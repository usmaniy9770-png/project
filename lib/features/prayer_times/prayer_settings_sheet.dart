import 'package:adhan/adhan.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/services/location_settings.dart';
import '../../core/services/prayer_reminders.dart';
import '../../core/services/prayer_service.dart';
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

/// Joy, Asr vaqti va hisoblash usuli. O'zgarish darhol saqlanadi.
Future<void> showPrayerSettings(BuildContext context) => showAppSheet<void>(
  context,
  title: 'Vaqt sozlamalari',
  builder: (_) => const _PrayerSettings(),
);

class _PrayerSettings extends StatelessWidget {
  const _PrayerSettings();

  @override
  Widget build(BuildContext context) {
    final s = PlaceSettings.instance;
    return ListenableBuilder(
      listenable: s,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FieldLabel('Joylashuv'),
          const SizedBox(height: AppSpacing.s2),
          AppCard(
            color: AppColors.surfaceAlt,
            radius: AppRadius.md,
            shadow: const [],
            semanticLabel: '${s.place.name}. Joyni o\'zgartirish',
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
                    s.place.name,
                    style: AppTypography.h3.copyWith(fontSize: 16),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.ink400),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s5),
          const FieldLabel('Asr vaqti'),
          const SizedBox(height: AppSpacing.s2),
          SegmentedChoice<Madhab>(
            options: const {
              Madhab.hanafi: 'Hanafiy (2 soya)',
              Madhab.shafi: 'Shofe\'iy (1 soya)',
            },
            value: s.madhab,
            onChanged: s.setMadhab,
          ),
          const SizedBox(height: AppSpacing.s5),
          const FieldLabel('Hisoblash usuli'),
          const SizedBox(height: AppSpacing.s2),
          for (final m in PlaceSettings.methodNames.entries)
            _MethodRow(
              label: m.value,
              selected: m.key == s.method,
              onTap: () => s.setMethod(m.key),
            ),
          const SizedBox(height: AppSpacing.s5),
          const _ReminderSection(),
        ],
      ),
    );
  }
}

/// Namoz vaqti kirganda bildirishnoma. Ruxsat shu yerda so'raladi.
class _ReminderSection extends StatefulWidget {
  const _ReminderSection();

  @override
  State<_ReminderSection> createState() => _ReminderSectionState();
}

class _ReminderSectionState extends State<_ReminderSection> {
  bool _denied = false;

  @override
  void initState() {
    super.initState();
    ReminderSettings.instance.ensureLoaded();
  }

  Future<void> _toggle(bool on) async {
    final r = ReminderSettings.instance;
    if (on) {
      final ok = await PrayerReminders.instance.requestPermission();
      if (!mounted) return;
      setState(() => _denied = !ok);
      if (!ok) return;
    } else {
      setState(() => _denied = false);
    }
    await r.setEnabled(on);
  }

  Future<void> _preview(ReminderSound sound) async {
    final ok = await PrayerReminders.instance.preview(sound);
    if (mounted) setState(() => _denied = !ok);
  }

  @override
  Widget build(BuildContext context) {
    final r = ReminderSettings.instance;
    return ListenableBuilder(
      listenable: r,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const FieldLabel('Eslatma'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Namoz vaqtida xabar berish'),
            subtitle: const Text('Bildirishnoma, internet kerak emas'),
            value: r.enabled,
            onChanged: _toggle,
          ),
          if (_denied)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.s2),
              child: Text(
                'Bildirishnoma ruxsati berilmadi. Telefon sozlamalaridan yoqing.',
              ),
            ),
          if (r.enabled)
            for (final k in ReminderSettings.selectable)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(k.label),
                value: r.kinds.contains(k),
                onChanged: (v) => r.setKind(k, v ?? false),
              ),
          if (r.enabled) ...[
            const SizedBox(height: AppSpacing.s3),
            const FieldLabel('Ovoz'),
            for (final snd in ReminderSound.values)
              Row(
                children: [
                  Expanded(
                    child: _MethodRow(
                      label: snd.label,
                      selected: r.sound == snd,
                      onTap: () => r.setSound(snd),
                    ),
                  ),
                  if (snd != ReminderSound.silent)
                    IconButton(
                      tooltip: '${snd.label}: eshitib ko\'rish',
                      icon: const Icon(Icons.play_arrow_rounded),
                      onPressed: () => _preview(snd),
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
          ],
        ],
      ),
    );
  }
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
