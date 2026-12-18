import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../data/walk_data.dart';
import '../domain/formatters.dart';
import '../domain/profile_form.dart';
import '../domain/replay_track.dart';
import '../domain/time_zone_utils.dart';
import '../ui/components/components.dart';
import '../ui/replay/map_adapter.dart';
import '../ui/replay/replay_controller.dart';
import '../ui/replay/replay_view.dart';
import '../ui/replay/track_data.dart';

/// 创建回放用的地图。正式环境是 MapLibre，测试里换成不依赖原生插件的画布地图。
typedef WalkMapAdapterFactory = WalkMapAdapter Function(WalkPalette palette);

/// 记录详情：地图回放 + 指标曲线 + 汇总（设计文档 7.2 第 3 项）。
///
/// 回放用的轨迹点来自数据库（已过滤掉精度差和漂移的点）。
/// 汇总数字取自记录本身，而不是用轨迹点重新算：
/// 记录时的距离、卡路里是实时算好的，两边会有微小差别，以记录为准。
///
/// 目前没有的：噪音和步频曲线（没有采集）、步行/跑步分段条（没有分段数据）、
/// 导出。没有数据的曲线标签不显示。
class SessionDetailPage extends StatefulWidget {
  const SessionDetailPage({
    super.key,
    required this.data,
    required this.sessionId,
    required this.mapAdapterFactory,
    required this.onDeleted,
  });

  final WalkData data;
  final int sessionId;
  final WalkMapAdapterFactory mapAdapterFactory;

  /// 删除这条记录之后通知其他页面刷新
  final VoidCallback onDeleted;

  @override
  State<SessionDetailPage> createState() => _SessionDetailPageState();
}

class _SessionDetailPageState extends State<SessionDetailPage>
    with SingleTickerProviderStateMixin {
  SessionRecord? _record;
  WalkTrack _track = const WalkTrack([]);
  WalkReplayController? _controller;
  WalkMapAdapter? _adapter;
  bool _loading = true;
  bool _deleting = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    // 控制器里有 Ticker，必须先于 State 自己释放
    _controller?.dispose();
    _adapter?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final record = await widget.data.sessions.getSession(widget.sessionId);
      if (record == null) {
        if (mounted) setState(() => _loading = false);
        return;
      }
      final points = await widget.data.sessions.getTrackPoints(
        widget.sessionId,
      );
      if (!mounted) return;
      final track = buildReplayTrack(points);
      WalkReplayController? controller;
      WalkMapAdapter? adapter;
      if (track.length >= 2) {
        controller = WalkReplayController(track: track, vsync: this);
        adapter = widget.mapAdapterFactory(context.walk);
      }
      setState(() {
        _record = record;
        _track = track;
        _controller = controller;
        _adapter = adapter;
        _loading = false;
      });
    } catch (error, stack) {
      debugPrint('记录详情加载失败：$error\n$stack');
      if (mounted) {
        setState(() {
          _error = error;
          _loading = false;
        });
      }
    }
  }

  void _snack(String message) =>
      ScaffoldMessenger.of(context).showWalkSnack(message);

  Future<void> _delete() async {
    if (_deleting) return;
    final confirmed = await showWalkDialog(
      context,
      icon: Icons.delete_outline,
      title: '删除这条记录？',
      message: '轨迹和统计数据会一起删除，无法恢复。',
      confirmLabel: '删除',
      cancelLabel: '取消',
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await widget.data.sessions.deleteSession(widget.sessionId);
    } catch (error) {
      if (mounted) {
        setState(() => _deleting = false);
        _snack('删除失败：$error');
      }
      return;
    }
    if (!mounted) return;
    widget.onDeleted();
    Navigator.of(context).pop();
  }

  // ---- 界面 ----

  @override
  Widget build(BuildContext context) {
    final record = _record;
    final localStart = record == null
        ? null
        : localTimeIn(record.startTime, record.timezone);
    return Scaffold(
      appBar: AppBar(
        title: Text(localStart == null ? '记录详情' : sessionTitle(localStart)),
        actions: [
          if (record != null)
            PopupMenuButton<String>(
              tooltip: '更多',
              onSelected: (_) => unawaited(_delete()),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'delete', child: Text('删除记录')),
              ],
            ),
        ],
      ),
      body: SafeArea(top: false, child: _body(record, localStart)),
    );
  }

  Widget _body(SessionRecord? record, DateTime? localStart) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '记录加载失败：$_error',
            style: text.bodyMedium?.copyWith(color: cs.error),
          ),
        ),
      );
    }
    if (record == null || localStart == null) {
      return Center(child: Text('这条记录已不存在', style: text.bodyMedium));
    }

    final summary = _summary(record, localStart);
    final controller = _controller;
    final adapter = _adapter;
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (controller != null && adapter != null)
          WalkReplayView(
            controller: controller,
            adapter: adapter,
            startClock: localStart,
            curveTitles: replayCurveTitles(_track),
            middle: summary,
          )
        else ...[
          summary,
          _NoTrackNotice(pointCount: _track.length),
        ],
        _statGrid(record),
        if (record.status == SessionStatus.recovered)
          _note(
            Icons.restore,
            '这条记录是 App 被系统关闭后恢复的，时长按轨迹点推算，可能和实际略有出入。',
          ),
        if (_track.length >= 2)
          _note(
            Icons.info_outline,
            '回放使用 ${_track.length} 个定位点，已过滤精度差和漂移的点。海拔来自 GPS，仅供参考。',
          ),
      ],
    );
  }

  /// 日期行 + 距离、时长、配速。放在回放条和曲线之间。
  Widget _summary(SessionRecord r, DateTime localStart) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final end = r.endTime == null
        ? null
        : localTimeIn(r.endTime!, r.timezone);
    final dateText = end == null
        ? dateLabel(localStart)
        : '${dateLabel(localStart)}–${two(end.hour)}:${two(end.minute)}';
    final avgKmh = r.movingDurationS > 0
        ? r.distanceM / 1000 / (r.movingDurationS / 3600)
        : 0.0;

    Widget cell(String label, String value, {required int flex, TextStyle? style}) =>
        Expanded(
          flex: flex,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: text.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: (style ?? WalkType.metricXS).copyWith(
                    color: cs.onSurface,
                  ),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Icon(Icons.calendar_today, size: 16, color: cs.onSurfaceVariant),
              Text(
                dateText,
                style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
              ),
              if (r.status == SessionStatus.recovered) const WalkBadge('已恢复'),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              cell('距离 km', fmtKm(r.distanceM), flex: 13, style: WalkType.metricM),
              cell('总时长', fmtMmSs(r.totalDurationS), flex: 10),
              cell('移动时长', fmtMmSs(r.movingDurationS), flex: 10),
              cell('配速 /km', fmtPace(avgKmh) ?? '—', flex: 10),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statGrid(SessionRecord r) {
    final avgKmh = r.movingDurationS > 0
        ? r.distanceM / 1000 / (r.movingDurationS / 3600)
        : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: WalkStatGrid(
        cells: [
          WalkStatCell(
            label: '平均速度',
            value: avgKmh.toStringAsFixed(1),
            unit: 'km/h',
            note: '按移动时长计算',
          ),
          WalkStatCell(
            label: '最高速度',
            value: (r.maxSpeedMps * 3.6).toStringAsFixed(1),
            unit: 'km/h',
            note: '定位点之间的最大值',
          ),
          WalkStatCell(
            label: '爬升 / 下降',
            value: '${r.elevationGainM.round()} / ${r.elevationLossM.round()}',
            unit: 'm',
            note: '3 米以下的起伏不计',
          ),
          WalkStatCell(
            label: '卡路里',
            value: r.caloriesKcal.round().toString(),
            unit: 'kcal',
            note: '估算 · 按 ${fmtNumber1(r.userWeightKg)} kg',
          ),
        ],
      ),
    );
  }

  Widget _note(IconData icon, String message) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 定位点不够，画不出轨迹时的说明。
class _NoTrackNotice extends StatelessWidget {
  const _NoTrackNotice({required this.pointCount});

  final int pointCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(WalkRadius.xl),
      ),
      child: Column(
        children: [
          Icon(Icons.route, size: 36, color: cs.outline),
          const SizedBox(height: 8),
          Text('这条记录无法回放轨迹', style: text.titleSmall),
          const SizedBox(height: 4),
          Text(
            pointCount == 0
                ? '没有可用的定位点。可能是定位信号一直很差，或者记录太短。'
                : '只有 $pointCount 个可用的定位点，至少需要 2 个。',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: cs.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
