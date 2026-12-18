import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';

/// 月历热度：每天一格，颜色深浅代表当天距离，5 级。
/// 自绘，无依赖。分级阈值见 [WalkPalette.heatLevel]。
class WalkHeatCalendar extends StatelessWidget {
  const WalkHeatCalendar({
    super.key,
    required this.year,
    required this.month,
    required this.kmByDay,
    this.today,
    this.onDayTap,
    this.weekStartsOnMonday = true,
  });

  final int year;
  final int month;

  /// key = 日（1~31），value = 当天总距离（km）。缺省视为 0。
  final Map<int, double> kmByDay;

  /// 今天（加描边）；晚于它的日期按「未来」显示为空格
  final DateTime? today;
  final ValueChanged<int>? onDayTap;
  final bool weekStartsOnMonday;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final days = DateUtils.getDaysInMonth(year, month);
    final first = DateTime(year, month, 1).weekday; // 1=Mon..7=Sun
    final lead = weekStartsOnMonday ? first - 1 : first % 7;
    const monFirst = ['一', '二', '三', '四', '五', '六', '日'];
    const sunFirst = ['日', '一', '二', '三', '四', '五', '六'];
    final heads = weekStartsOnMonday ? monFirst : sunFirst;

    Widget cell(int day) {
      final isFuture =
          today != null &&
          DateTime(
            year,
            month,
            day,
          ).isAfter(DateTime(today!.year, today!.month, today!.day));
      final isToday =
          today != null &&
          today!.year == year &&
          today!.month == month &&
          today!.day == day;
      final km = kmByDay[day] ?? 0;
      final level = p.heatLevel(km);
      final bg = isFuture ? Colors.transparent : p.heat[level];
      final fg = isFuture ? cs.outlineVariant : p.onHeat[level];
      return Semantics(
        button: onDayTap != null && !isFuture,
        label:
            '$month月$day日，${isFuture ? '尚未到来' : '${km.toStringAsFixed(1)}公里'}',
        child: GestureDetector(
          onTap: onDayTap == null || isFuture ? null : () => onDayTap!(day),
          child: Container(
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(WalkRadius.sm),
              border: isToday
                  ? Border.all(color: cs.onSurface, width: 2)
                  : null,
            ),
            alignment: Alignment.center,
            child: Text(
              '$day',
              style: text.labelMedium?.copyWith(
                color: fg,
                fontWeight: isFuture ? FontWeight.w400 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      );
    }

    final cells = <Widget>[
      for (final h in heads)
        Center(
          child: Text(
            h,
            style: text.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      for (var i = 0; i < lead; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) cell(d),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(WalkRadius.lg),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GridView.count(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1,
            children: cells,
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '少',
                style: text.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(width: 4),
              for (var i = 1; i < p.heat.length; i++)
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: p.heat[i],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              Text(
                '多',
                style: text.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
