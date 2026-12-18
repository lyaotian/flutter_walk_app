import 'package:material_ui/material_ui.dart';

import '../data/walk_data.dart';
import '../domain/formatters.dart';
import '../domain/stats_view.dart';
import '../ui/components/components.dart';

/// 统计页：日 / 月 / 年，数据来自 DailyStat 预聚合，不扫描轨迹点。
class StatsPage extends StatefulWidget {
  const StatsPage({
    super.key,
    required this.data,
    required this.refresh,
    required this.onOpenSettings,
  });

  final WalkData data;

  /// 数据变化（记录结束、删除）时通知刷新
  final Listenable refresh;

  /// 打开设置页
  final VoidCallback onOpenSettings;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  StatsPeriod _period = StatsPeriod.month;
  late DateTime _anchor = _today();
  StatsView? _view;
  Object? _error;
  int _token = 0;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final token = ++_token;
    try {
      final view = await buildStatsView(
        stats: widget.data.stats,
        sessions: widget.data.sessions,
        period: _period,
        anchor: _anchor,
        today: _today(),
      );
      if (!mounted || token != _token) return;
      setState(() {
        _view = view;
        _error = null;
      });
    } catch (e, st) {
      debugPrint('统计加载失败：$e\n$st');
      if (!mounted || token != _token) return;
      setState(() => _error = e);
    }
  }

  WalkPeriod _toWalk(StatsPeriod p) => switch (p) {
    StatsPeriod.day => WalkPeriod.day,
    StatsPeriod.month => WalkPeriod.month,
    StatsPeriod.year => WalkPeriod.year,
  };

  StatsPeriod _fromWalk(WalkPeriod p) => switch (p) {
    WalkPeriod.day => StatsPeriod.day,
    WalkPeriod.month => StatsPeriod.month,
    WalkPeriod.year => StatsPeriod.year,
  };

  void _shift(int delta) {
    setState(() => _anchor = shiftAnchor(_period, _anchor, delta));
    _load();
  }

  List<WalkStatCell> _cells(StatsView v) {
    final s = v.summary;
    final none = s.sessionCount == 0;
    final avg = none ? '—' : s.avgSpeedKmh.toStringAsFixed(1);
    if (v.period == StatsPeriod.day) {
      return [
        WalkStatCell(label: '平均速度', value: avg, unit: none ? null : 'km/h'),
        WalkStatCell(
          label: '累计爬升',
          value: s.elevationGainM.round().toString(),
          unit: 'm',
        ),
      ];
    }
    return [
      WalkStatCell(
        label: '总距离',
        value: fmtKm(s.distanceM, digits: 1),
        unit: 'km',
      ),
      WalkStatCell(
        label: '总卡路里',
        value: fmtInt(s.caloriesKcal),
        unit: 'kcal',
        note: '估算值',
      ),
      WalkStatCell(label: '总时长', value: fmtHm(s.durationS)),
      WalkStatCell(label: '平均速度', value: avg, unit: none ? null : 'km/h'),
      WalkStatCell(label: '最长一次', value: fmtKm(s.longestSessionM), unit: 'km'),
      WalkStatCell(label: '累计爬升', value: fmtInt(s.elevationGainM), unit: 'm'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final view = _view;
    final isCurrent = isCurrentPeriod(_period, _anchor, _today());

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 0, 0, 12),
            child: Row(
              children: [
                Expanded(child: Text('统计', style: text.headlineSmall)),
                IconButton(
                  onPressed: widget.onOpenSettings,
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: '设置',
                ),
              ],
            ),
          ),
          WalkPeriodSwitch(
            value: _toWalk(_period),
            onChanged: (p) {
              setState(() => _period = _fromWalk(p));
              _load();
            },
          ),
          const SizedBox(height: 8),
          WalkPeriodPicker(
            label: view?.periodLabel ?? '',
            onPrev: () => _shift(-1),
            onNext: isCurrent ? null : () => _shift(1),
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 32),
              child: Text(
                '统计加载失败：$_error',
                style: text.bodyMedium?.copyWith(color: cs.error),
              ),
            )
          else if (view == null)
            const Padding(
              padding: EdgeInsets.only(top: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else
            ..._content(context, view),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, StatsView view) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final s = view.summary;
    final isMonth = view.period == StatsPeriod.month;
    final isYear = view.period == StatsPeriod.year;
    final summaryLine = s.sessionCount == 0
        ? '这段时间没有记录'
        : '${s.sessionCount} 次 · ${fmtInt(s.caloriesKcal)} kcal（估算）· ${fmtHm(s.durationS)}';

    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            WalkMetric.large(
              value: fmtKm(
                s.distanceM,
                digits: view.period == StatsPeriod.day ? 2 : 1,
              ),
              unit: 'km',
            ),
            const SizedBox(height: 2),
            Text(
              summaryLine,
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            if (s.runDistanceM > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '步行 ${fmtKm(s.walkDistanceM)} km · 跑步 ${fmtKm(s.runDistanceM)} km',
                  style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                ),
              ),
          ],
        ),
      ),
      if (isMonth) ...[
        WalkHeatCalendar(
          year: _anchor.year,
          month: _anchor.month,
          kmByDay: view.kmByDay,
          today: view.isCurrent ? DateTime.now() : null,
          onDayTap: (day) => ScaffoldMessenger.of(context).showWalkSnack(
            '${_anchor.month}月$day日 · ${(view.kmByDay[day] ?? 0).toStringAsFixed(1)} km',
          ),
        ),
        const SizedBox(height: 18),
      ],
      Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(child: Text(view.heading, style: text.titleSmall)),
            Text(
              view.caption,
              style: text.labelMedium?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
      if (isYear)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 4),
          child: Text(
            '柱：距离 km · 线：卡路里 kcal（估算）',
            style: text.labelSmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ),
      WalkBarChart(
        values: view.values,
        labels: view.labels,
        labelStep: view.labelStep,
        highlight: view.highlight,
        annotate: view.annotate,
        inProgress: view.inProgress,
        line: view.line,
        height: isMonth ? 160 : 180,
      ),
      const SizedBox(height: 12),
      WalkStatGrid(cells: _cells(view)),
    ];
  }
}
