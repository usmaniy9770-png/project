import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/util/dates.dart';
import '../../core/widgets/app_ui.dart';
import 'calendar_controller.dart';

const _w600 = [FontVariation('wght', 600)];

/// ‹ › oy almashtirish tugmalari. Jadval chegarasida o'chadi.
List<Widget> monthArrows(CalendarController c) => [
  IconButton(
    tooltip: 'Oldingi oy',
    onPressed: c.canGoBack ? () => c.shift(-1) : null,
    disabledColor: const Color(0x66FFFFFF),
    icon: const Icon(Icons.chevron_left, size: 28),
  ),
  IconButton(
    tooltip: 'Keyingi oy',
    onPressed: c.canGoForward ? () => c.shift(1) : null,
    disabledColor: const Color(0x66FFFFFF),
    icon: const Icon(Icons.chevron_right, size: 28),
  ),
];

/// Sarlavha panelidagi "oy + yil". Bosilsa tez tanlash oynasi ochiladi.
class MonthTitle extends StatelessWidget {
  const MonthTitle(this.c, {super.key});
  final CalendarController c;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    button: true,
    liveRegion: true,
    label: '${c.month.title}. Oy va yilni tanlash',
    onTap: () => showMonthPicker(context, c),
    child: ExcludeSemantics(
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.sm),
        onTap: () => showMonthPicker(context, c),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s1),
          // Panel balandligi 56: ikki qatorli sarlavha katta shriftda
          // sig'ishi uchun cheklangan. To'liq kattalikdagi oy nomi ekran
          // tanasida qaytariladi (CalendarView).
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  c.month.name,
                  style: AppTypography.h3.copyWith(
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${c.month.year}',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.primary100,
                        height: 1.25,
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      size: 18,
                      color: AppColors.primary100,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// Oy nomi ekran tanasida: alohida (panelsiz) ko'rinishda yoki katta shriftda.
class MonthRow extends StatelessWidget {
  const MonthRow(this.c, {super.key, required this.arrows});
  final CalendarController c;
  final bool arrows;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      if (arrows)
        IconButton(
          tooltip: 'Oldingi oy',
          onPressed: c.canGoBack ? () => c.shift(-1) : null,
          icon: const Icon(Icons.chevron_left, size: 28),
        ),
      Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => showMonthPicker(context, c),
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            child: Text(
              c.month.title,
              textAlign: TextAlign.center,
              style: AppTypography.h3,
            ),
          ),
        ),
      ),
      if (arrows)
        IconButton(
          tooltip: 'Keyingi oy',
          onPressed: c.canGoForward ? () => c.shift(1) : null,
          icon: const Icon(Icons.chevron_right, size: 28),
        ),
    ],
  );
}

/// Tanlangan kun: hijriy va milodiy sana.
class SelectedDayCard extends StatelessWidget {
  const SelectedDayCard(this.c, {super.key});
  final CalendarController c;

  @override
  Widget build(BuildContext context) {
    final g = c.selected.toGregorian();
    final isToday = c.selected == c.todayHijri;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s5),
      child: Semantics(
        container: true,
        liveRegion: true,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              FieldLabel(
                isToday ? 'Bugun' : 'Tanlangan kun',
                color: isToday ? AppColors.primary700 : null,
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                c.selected.long,
                textAlign: TextAlign.center,
                style: AppTypography.h1.copyWith(
                  fontSize: 26,
                  height: 1.25,
                  color: AppColors.primary800,
                ),
              ),
              const SizedBox(height: AppSpacing.s2),
              Text(
                '${gregorianLong(g)} \u00b7 ${weekdayName(g)}',
                textAlign: TextAlign.center,
                style: AppTypography.body.copyWith(color: AppColors.ink700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Oy setkasi: 7 ustun, dushanbadan. Chapga/o'ngga surish oyni almashtiradi.
class MonthGrid extends StatelessWidget {
  const MonthGrid(this.c, {super.key});
  final CalendarController c;

  @override
  Widget build(BuildContext context) {
    final m = c.month;
    final days = monthGrid(m);
    final table = Column(
      key: ValueKey(m),
      children: [
        for (var r = 0; r < days.length; r += 7)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final d in days.sublist(r, r + 7))
                  Expanded(
                    child: d == null
                        ? const SizedBox()
                        : _DayCell(
                            day: d,
                            isToday: d.gregorian == c.today,
                            isSelected: d.hijri == c.selected,
                            onTap: () => c.select(d.hijri),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, box) {
        // Ikki xonali son ustundan chiqib ketmasligi uchun shrift ustun
        // kengligigacha kattalashadi (320px ekranda ~1.8 barobar).
        // 6 — katakning ichki va tashqi chetlari (_DayCell 1+1, DayMark 2+2).
        final maxScale = ((box.maxWidth / 7 - 6) / 21).clamp(1.0, 3.0);
        return MediaQuery.withClampedTextScaling(
          maxScaleFactor: maxScale,
          child: GestureDetector(
            onHorizontalDragEnd: (e) {
              final v = e.primaryVelocity ?? 0;
              if (v.abs() < 150) return;
              c.shift(v < 0 ? 1 : -1);
            },
            child: Column(
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      for (final (i, w) in weekdaysShort.indexed)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: AppSpacing.s1,
                              bottom: AppSpacing.s2,
                            ),
                            child: Text(
                              w,
                              textAlign: TextAlign.center,
                              style: AppTypography.overline.copyWith(
                                letterSpacing: 0,
                                color: i == 4
                                    ? AppColors.primary700
                                    : AppColors.ink500,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                ClipRect(
                  child: AnimatedSize(
                    duration: motion(context, AppMotion.normal),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedSwitcher(
                      duration: motion(context, AppMotion.normal),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          // Eski oy o'lchamga ta'sir qilmaydi.
                          for (final p in previous)
                            Positioned(top: 0, left: 0, right: 0, child: p),
                          ?current,
                        ],
                      ),
                      transitionBuilder: (child, a) {
                        final incoming = child.key == ValueKey(m);
                        return FadeTransition(
                          opacity: a,
                          child: SlideTransition(
                            position: Tween(
                              begin: Offset(
                                0.15 * c.direction * (incoming ? 1 : -1),
                                0,
                              ),
                              end: Offset.zero,
                            ).animate(a),
                            child: child,
                          ),
                        );
                      },
                      child: table,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.onTap,
  });

  final CalendarDay day;
  final bool isToday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // 200% shriftda katakda faqat hijriy kun qoladi (design/08, 3-bo'lim);
    // milodiy sana tanlangan kun kartasida to'liq ko'rinadi.
    final showGregorian = MediaQuery.textScalerOf(context).scale(10) < 14;
    final friday = day.gregorian.weekday == DateTime.friday;
    final main = isToday
        ? Colors.white
        : !day.inMonth
        ? AppColors.ink500
        : friday
        ? AppColors.primary700
        : AppColors.ink900;
    final sub = isToday ? AppColors.primary100 : AppColors.ink500;
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${day.hijri.short}, ${gregorianLong(day.gregorian)}, '
          '${weekdayName(day.gregorian)}${isToday ? ', bugun' : ''}',
      onTap: onTap,
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
          constraints: const BoxConstraints(minHeight: 48),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.sm + 2),
            onTap: onTap,
            child: DayMark(
              today: isToday,
              selected: isSelected,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${day.hijri.day}',
                    softWrap: false,
                    style: AppTypography.body.copyWith(
                      color: main,
                      height: 1.25,
                      fontWeight: day.inMonth
                          ? FontWeight.w600
                          : FontWeight.w400,
                      fontVariations: [
                        FontVariation('wght', day.inMonth ? 600 : 400),
                      ],
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  if (showGregorian)
                    Text(
                      '${day.gregorian.day}',
                      softWrap: false,
                      style: AppTypography.bodySm.copyWith(
                        fontSize: 12,
                        height: 1.2,
                        color: sub,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kun belgisi: bugun — to'ldirilgan, tanlangan — halqa. Ikkalasi bir kunda
/// bo'lsa halqa to'ldirilgan maydon ichida oq chiziq bo'lib ko'rinadi.
class DayMark extends StatelessWidget {
  const DayMark({
    super.key,
    required this.today,
    required this.selected,
    required this.child,
  });
  final bool today;
  final bool selected;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.sm + 2);
    return Container(
      decoration: BoxDecoration(
        color: today ? AppColors.primary700 : null,
        borderRadius: radius,
        border: selected
            ? Border.all(color: AppColors.primary700, width: 2)
            : null,
      ),
      foregroundDecoration: today && selected
          ? BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: AppColors.primary700, width: 2),
            )
          : null,
      padding: selected ? EdgeInsets.zero : const EdgeInsets.all(2),
      child: today && selected
          ? DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: child,
            )
          : child,
    );
  }
}

/// Setka ostidagi izoh.
class CalendarLegend extends StatelessWidget {
  const CalendarLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(Widget mark, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: AppTypography.bodySm)),
      ],
    );
    Widget swatch({bool today = false, bool selected = false}) => SizedBox(
      width: 18,
      height: 18,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: today ? AppColors.primary700 : null,
          borderRadius: BorderRadius.circular(5),
          border: selected
              ? Border.all(color: AppColors.primary700, width: 2)
              : null,
        ),
      ),
    );
    return MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: AppSpacing.s4,
        runSpacing: AppSpacing.s1,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Katta',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.ink900,
                    fontWeight: FontWeight.w600,
                    fontVariations: _w600,
                  ),
                ),
                const TextSpan(text: ': hijriy, kichik: milodiy'),
              ],
            ),
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          ),
          item(swatch(today: true), 'Bugun'),
          item(swatch(selected: true), 'Tanlangan'),
        ],
      ),
    );
  }
}

/// Yil va oyni tez tanlash oynasi.
Future<void> showMonthPicker(BuildContext context, CalendarController c) =>
    showAppSheet<void>(
      context,
      title: 'Oy va yilni tanlang',
      builder: (_) => _MonthPicker(c),
    );

class _MonthPicker extends StatefulWidget {
  const _MonthPicker(this.c);
  final CalendarController c;

  @override
  State<_MonthPicker> createState() => _MonthPickerState();
}

class _MonthPickerState extends State<_MonthPicker> {
  late int _year = widget.c.month.year;

  void _shift(int d) => setState(
    () =>
        _year = (_year + d).clamp(HijriMonth.first.year, HijriMonth.last.year),
  );

  Widget _step(int d, IconData icon, String tooltip) {
    final enabled = d < 0
        ? _year > HijriMonth.first.year
        : _year < HijriMonth.last.year;
    return IconButton(
      tooltip: tooltip,
      color: AppColors.primary800,
      onPressed: enabled ? () => _shift(d) : null,
      icon: Icon(icon),
    );
  }

  @override
  Widget build(BuildContext context) {
    final from = HijriMonth(_year, 1).firstDay.year;
    final to = HijriDate(
      _year,
      12,
      HijriMonth(_year, 12).days,
    ).toGregorian().year;
    final wide = MediaQuery.sizeOf(context).width >= 560;
    final large = MediaQuery.textScalerOf(context).scale(10) >= 14;
    final columns = wide ? (large ? 2 : 4) : (large ? 1 : 2);
    final year = Semantics(
      liveRegion: true,
      container: true,
      child: Column(
        children: [
          const SizedBox(height: AppSpacing.s2),
          Text(
            '$_year',
            style: AppTypography.h2.copyWith(
              color: AppColors.primary800,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          Text(
            from == to ? '$from' : '$from\u2013$to',
            textAlign: TextAlign.center,
            style: AppTypography.bodySm,
          ),
          const SizedBox(height: AppSpacing.s2),
        ],
      ),
    );
    final back = [
      _step(-10, Icons.keyboard_double_arrow_left, '10 yil oldingi'),
      _step(-1, Icons.chevron_left, 'Oldingi yil'),
    ];
    final forward = [
      _step(1, Icons.chevron_right, 'Keyingi yil'),
      _step(10, Icons.keyboard_double_arrow_right, '10 yil keyingi'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          // Katta yozuvda yil tugmalar orasiga sig'maydi: alohida qatorda.
          child: large && !wide
              ? Column(
                  children: [
                    year,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [...back, ...forward],
                    ),
                  ],
                )
              : Row(
                  children: [
                    ...back,
                    Expanded(child: year),
                    ...forward,
                  ],
                ),
        ),
        const SizedBox(height: AppSpacing.s4),
        for (var r = 0; r < 12; r += columns)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.s2),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = r; i < r + columns; i++) ...[
                    if (i > r) const SizedBox(width: AppSpacing.s2),
                    Expanded(child: _month(HijriMonth(_year, i + 1))),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _month(HijriMonth m) {
    final selected = m == widget.c.month;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primary700 : AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: BorderSide(
            color: selected ? AppColors.primary700 : AppColors.borderDecorative,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            widget.c.goTo(m);
            Navigator.pop(context);
          },
          child: Container(
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: Text(
              m.name,
              textAlign: TextAlign.center,
              style: AppTypography.bodySm.copyWith(
                color: selected ? Colors.white : AppColors.ink900,
                fontWeight: FontWeight.w600,
                fontVariations: _w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
