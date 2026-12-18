import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/walk_data.dart';
import '../domain/formatters.dart';
import '../domain/time_zone_utils.dart';
import '../ui/components/components.dart';

enum _Filter { all, walking, running, thisMonth, over5km }

/// 历史页：从数据库读取已结束的记录，按月分组，支持筛选和左滑删除。
class HistoryPage extends StatefulWidget {
  const HistoryPage({
    super.key,
    required this.data,
    required this.refresh,
    required this.onChanged,
    required this.onOpenSettings,
    required this.onOpenSession,
  });

  final WalkData data;

  /// 数据变化（记录结束、删除）时通知刷新
  final Listenable refresh;

  /// 本页改了数据（删除）后通知其他页面刷新
  final VoidCallback onChanged;

  /// 打开设置页
  final VoidCallback onOpenSettings;

  /// 点记录卡片，打开这条记录的详情
  final ValueChanged<SessionRecord> onOpenSession;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  _Filter _filter = _Filter.all;
  List<SessionRecord> _sessions = const [];
  final Map<String, StatSummary> _monthTotals = {};
  bool _loading = true;
  Object? _error;
  int _token = 0;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_reload);
    _reload();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_reload);
    super.dispose();
  }

  DateTime _localStart(SessionRecord s) => localTimeIn(s.startTime, s.timezone);

  String _monthKey(SessionRecord s) {
    final t = _localStart(s);
    return '${t.year}-${two(t.month)}';
  }

  Future<void> _reload() async {
    final token = ++_token;
    try {
      final list = await widget.data.sessions.listSessions(limit: 500);
      final totals = <String, StatSummary>{};
      for (final key in {for (final s in list) _monthKey(s)}) {
        final y = int.parse(key.substring(0, 4));
        final m = int.parse(key.substring(5));
        totals[key] = await widget.data.stats.summaryForMonth(y, m);
      }
      if (!mounted || token != _token) return;
      setState(() {
        _sessions = list;
        _monthTotals
          ..clear()
          ..addAll(totals);
        _loading = false;
        _error = null;
      });
    } catch (e, st) {
      debugPrint('历史记录加载失败：$e\n$st');
      if (!mounted || token != _token) return;
      setState(() {
        _loading = false;
        _error = e;
      });
    }
  }

  /// 「步行」「跑步」按包含关系筛选：混合记录两边都会出现。
  List<SessionRecord> get _visible {
    final now = DateTime.now();
    return _sessions.where((s) {
      switch (_filter) {
        case _Filter.all:
          return true;
        case _Filter.walking:
          return s.activityType == ActivityType.walking ||
              s.activityType == ActivityType.mixed;
        case _Filter.running:
          return s.activityType == ActivityType.running ||
              s.activityType == ActivityType.mixed;
        case _Filter.thisMonth:
          final t = _localStart(s);
          return t.year == now.year && t.month == now.month;
        case _Filter.over5km:
          return s.distanceM >= 5000;
      }
    }).toList();
  }

  WalkActivityType _type(ActivityType t) => switch (t) {
    ActivityType.walking => WalkActivityType.walking,
    ActivityType.running => WalkActivityType.running,
    ActivityType.mixed => WalkActivityType.mixed,
  };

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showWalkSnack(message);

  Future<bool> _confirmDelete(SessionRecord s) async {
    final confirmed = await showWalkDialog(
      context,
      icon: Icons.delete_outline,
      title: '删除这条记录？',
      message: '轨迹和统计数据会一起删除，无法恢复。',
      confirmLabel: '删除',
      cancelLabel: '取消',
      destructiveCancel: false,
    );
    if (confirmed != true || !mounted) return false;
    try {
      await widget.data.sessions.deleteSession(s.id);
    } catch (e) {
      if (mounted) _snack('删除失败：$e');
      return false;
    }
    if (!mounted) return false;
    // 先从列表移除，Dismissible 才能正常消失；再通知各页面重新读取
    setState(() => _sessions = _sessions.where((x) => x.id != s.id).toList());
    widget.onChanged();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const filters = <(_Filter, String)>[
      (_Filter.all, '全部'),
      (_Filter.walking, '步行'),
      (_Filter.running, '跑步'),
      (_Filter.thisMonth, '本月'),
      (_Filter.over5km, '5 km 以上'),
    ];
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
            child: Row(
              children: [
                Expanded(child: Text('历史', style: text.headlineSmall)),
                IconButton(
                  onPressed: () => _snack('搜索功能尚未接入'),
                  icon: const Icon(Icons.search),
                  tooltip: '搜索',
                ),
                IconButton(
                  onPressed: widget.onOpenSettings,
                  icon: const Icon(Icons.settings_outlined),
                  tooltip: '设置',
                ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              children: [
                for (final (filter, label) in filters)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 20),
              children: _children(context),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _children(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget message(IconData icon, String title, [String? hint]) => Padding(
      padding: const EdgeInsets.only(top: 48),
      child: Column(
        children: [
          Icon(icon, size: 40, color: cs.outline),
          const SizedBox(height: 12),
          Text(title, style: text.bodyMedium),
          if (hint != null) ...[
            const SizedBox(height: 4),
            Text(
              hint,
              style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );

    if (_loading) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 48),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (_error != null) {
      return [message(Icons.error_outline, '历史记录加载失败', '$_error')];
    }
    if (_sessions.isEmpty) {
      return [message(Icons.directions_walk, '还没有记录', '回到「记录」页开始第一次步行')];
    }
    final items = _visible;
    if (items.isEmpty) {
      return [message(Icons.filter_alt_off_outlined, '没有符合条件的记录')];
    }

    final groups = <String, List<SessionRecord>>{};
    for (final s in items) {
      groups.putIfAbsent(_monthKey(s), () => <SessionRecord>[]).add(s);
    }
    final children = <Widget>[];
    groups.forEach((key, list) {
      final total = _monthTotals[key];
      children.add(
        WalkGroupHeader(
          title: '${key.substring(0, 4)}年${int.parse(key.substring(5))}月',
          trailing: total == null
              ? null
              : '${fmtKm(total.distanceM, digits: 1)} km · ${total.sessionCount} 次',
        ),
      );
      for (final s in list) {
        final t = _localStart(s);
        children.add(
          WalkHistoryCard(
            dateLabel: dateLabel(t),
            title: sessionTitle(t),
            type: _type(s.activityType),
            distanceKm: s.distanceM / 1000,
            duration: Duration(seconds: s.totalDurationS),
            kcal: s.caloriesKcal.round(),
            recovered: s.status == SessionStatus.recovered,
            thumbnail: ColoredBox(
              color: cs.surfaceContainerHighest,
              child: Icon(Icons.route, color: cs.primary),
            ),
            onTap: () => widget.onOpenSession(s),
            onMore: () => _snack('更多记录操作尚未接入'),
            onDelete: () => _confirmDelete(s),
          ),
        );
        children.add(const SizedBox(height: 8));
      }
    });
    return children;
  }
}
