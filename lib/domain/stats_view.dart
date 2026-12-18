import '../data/models.dart';
import '../data/repo/repositories.dart';
import 'formatters.dart';
import 'time_zone_utils.dart';

enum StatsPeriod { day, month, year }

/// 前后翻一个周期。月、年视图把日期归到 1 号，避免 31 日翻月出错。
DateTime shiftAnchor(StatsPeriod p, DateTime a, int delta) => switch (p) {
  StatsPeriod.day => DateTime(a.year, a.month, a.day + delta),
  StatsPeriod.month => DateTime(a.year, a.month + delta, 1),
  StatsPeriod.year => DateTime(a.year + delta, 1, 1),
};

/// [anchor] 所在的周期是不是「今天」所在的周期（是的话不能再往后翻）。
bool isCurrentPeriod(StatsPeriod p, DateTime anchor, DateTime today) =>
    switch (p) {
      StatsPeriod.day =>
        anchor.year == today.year &&
            anchor.month == today.month &&
            anchor.day == today.day,
      StatsPeriod.month =>
        anchor.year == today.year && anchor.month == today.month,
      StatsPeriod.year => anchor.year == today.year,
    };

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// 统计页要显示的全部内容。纯数据，方便测试。
class StatsView {
  const StatsView({
    required this.period,
    required this.periodLabel,
    required this.isCurrent,
    required this.summary,
    required this.values,
    required this.labels,
    required this.labelStep,
    required this.highlight,
    required this.inProgress,
    required this.annotate,
    required this.line,
    required this.heading,
    required this.caption,
    required this.kmByDay,
  });

  final StatsPeriod period;
  final String periodLabel;
  final bool isCurrent;
  final StatSummary summary;

  /// 柱状图：每根柱子的距离（km），null = 还没到的日期 / 月份
  final List<double?> values;
  final List<String> labels;
  final int labelStep;
  final int? highlight;
  final Set<int> inProgress;
  final Map<int, String> annotate;

  /// 卡路里折线（只有年视图有）
  final List<double>? line;

  /// 图表标题，写结论
  final String heading;
  final String caption;

  /// 月视图：日 → 距离（km），给月历用
  final Map<int, double> kmByDay;

  bool get isEmpty => summary.sessionCount == 0;
}

int? _argMax(List<double?> v) {
  int? best;
  var top = 0.0;
  for (var i = 0; i < v.length; i++) {
    final x = v[i];
    if (x != null && x > top) {
      top = x;
      best = i;
    }
  }
  return best;
}

Future<StatsView> buildStatsView({
  required StatsRepository stats,
  required SessionRepository sessions,
  required StatsPeriod period,
  required DateTime anchor,
  required DateTime today,
}) async {
  final current = isCurrentPeriod(period, anchor, today);
  switch (period) {
    case StatsPeriod.day:
      final summary = await stats.summaryForDay(anchor);
      final list = await sessions.sessionsOn(anchor);
      final hourly = List<double>.filled(24, 0);
      // 每小时距离按「记录开始的那一小时」归属；精确分布需要逐点统计，先不做
      for (final s in list) {
        hourly[localTimeIn(s.startTime, s.timezone).hour] += s.distanceM / 1000;
      }
      final values = <double?>[...hourly];
      final peak = _argMax(values);
      final label =
          '${anchor.month}月${anchor.day}日 ${weekdayZh(anchor.weekday)}${current ? ' · 今天' : ''}';
      return StatsView(
        period: period,
        periodLabel: label,
        isCurrent: current,
        summary: summary,
        values: values,
        labels: [for (var h = 0; h < 24; h++) '$h'],
        labelStep: 4,
        highlight: peak,
        inProgress: const {},
        annotate: const {},
        line: null,
        heading: peak == null ? '这一天没有记录' : '$peak 点这一小时走得最多',
        caption: '每小时距离（按开始时间）',
        kmByDay: const {},
      );

    case StatsPeriod.month:
      final y = anchor.year;
      final m = anchor.month;
      final summary = await stats.summaryForMonth(y, m);
      final daily = await stats.dailyInMonth(y, m);
      final kmByDay = <int, double>{
        for (final d in daily) d.date.day: d.distanceM / 1000,
      };
      final days = daysInMonth(y, m);
      final lastDay = current ? today.day : days;
      final values = <double?>[
        for (var d = 1; d <= days; d++)
          d <= lastDay ? (kmByDay[d] ?? 0.0) : null,
      ];
      final peak = _argMax(values);
      return StatsView(
        period: period,
        periodLabel: '$y年$m月',
        isCurrent: current,
        summary: summary,
        values: values,
        labels: [for (var d = 1; d <= days; d++) '$d'],
        labelStep: 7,
        highlight: peak,
        inProgress: const {},
        annotate: peak == null
            ? const {}
            : {peak: values[peak]!.toStringAsFixed(1)},
        line: null,
        heading: peak == null
            ? '这个月没有记录'
            : '${peak + 1} 日走得最远，${values[peak]!.toStringAsFixed(1)} km',
        caption: '每日距离',
        kmByDay: kmByDay,
      );

    case StatsPeriod.year:
      final y = anchor.year;
      final summary = await stats.summaryForYear(y);
      final months = await stats.monthlyInYear(y);
      // 今年只画到当前月，没到的月份不画（否则折线会掉到 0）
      final count = y == today.year ? today.month : 12;
      final values = <double?>[
        for (var i = 0; i < count; i++) months[i].distanceM / 1000,
      ];
      final peak = _argMax(values);
      return StatsView(
        period: period,
        periodLabel: '$y年',
        isCurrent: current,
        summary: summary,
        values: values,
        labels: [for (var i = 0; i < count; i++) '${i + 1}月'],
        labelStep: 1,
        highlight: peak,
        inProgress: y == today.year && peak != count - 1
            ? {count - 1}
            : const {},
        annotate: const {},
        line: [for (var i = 0; i < count; i++) months[i].caloriesKcal],
        heading: peak == null
            ? '这一年没有记录'
            : '${peak + 1} 月最多，${fmtDecimal(values[peak]!, 0)} km',
        caption: '每月距离',
        kmByDay: const {},
      );
  }
}
