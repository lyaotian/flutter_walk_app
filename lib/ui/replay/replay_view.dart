import 'package:material_ui/material_ui.dart';

import '../components/gait_bar.dart';
import '../theme/walk_theme.dart';
import 'map_adapter.dart';
import 'metric_curve.dart';
import 'replay_bar.dart';
import 'replay_controller.dart';
import 'track_data.dart';

/// 记录详情页的「地图 + 回放条 + 曲线」联动区块。
///
/// 连接方式：
///   曲线拖动 ──▶ controller ──▶ 地图高亮点 / 回放条读数
///   回放播放 ──▶ controller ──▶ 曲线竖线 / 地图高亮点
///
/// 地图由 [adapter] 提供，本组件不依赖任何具体地图库。
/// 控制器由外部创建并传入，所以详情页其他部分（例如步态分段）也可以监听同一个控制器。
class WalkReplayView extends StatefulWidget {
  const WalkReplayView({
    super.key,
    required this.controller,
    required this.adapter,
    this.mapHeight = 300,
    this.startClock,
    this.initialKind = WalkMetricKind.speed,
    this.initialColoring = WalkTrackColoring.speed,
    this.curveTitles = const {},
    this.palette,
    this.middle,
  });

  final WalkReplayController controller;
  final WalkMapAdapter adapter;
  final double mapHeight;
  final DateTime? startClock;
  final WalkMetricKind initialKind;
  final WalkTrackColoring initialColoring;

  /// 每个指标的结论式标题，如 {speed: '后半程更快，最高 6.2 km/h'}
  final Map<WalkMetricKind, String> curveTitles;

  /// 用于着色图例；缺省取主题里的 WalkPalette
  final WalkPalette? palette;

  /// 放在回放条和指标切换之间，比如日期和距离、时长汇总
  final Widget? middle;

  @override
  State<WalkReplayView> createState() => _WalkReplayViewState();
}

class _WalkReplayViewState extends State<WalkReplayView> {
  late WalkMetricKind _kind = widget.initialKind;
  late WalkTrackColoring _coloring = widget.initialColoring;
  bool _follow = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_syncCursor);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _pushTrack();
      await widget.adapter.fitTrack(widget.controller.track);
      _syncCursor();
    });
  }

  @override
  void didUpdateWidget(covariant WalkReplayView old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_syncCursor);
      widget.controller.addListener(_syncCursor);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_syncCursor);
    super.dispose();
  }

  void _syncCursor() => widget.adapter.setCursor(widget.controller.current);

  Future<void> _pushTrack() =>
      widget.adapter.setTrack(widget.controller.track, coloring: _coloring);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final p = widget.palette ?? context.walk;
    final c = widget.controller;
    // 只显示有数据的指标：没有采集的噪音、步频不放一个点了没内容的标签
    final available = [
      for (final k in WalkMetricKind.values)
        if (c.track.hasMetric(k)) k,
    ];
    final shownKinds = available.isEmpty
        ? const [WalkMetricKind.speed]
        : available;
    final kind = shownKinds.contains(_kind) ? _kind : shownKinds.first;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: widget.mapHeight,
          child: Stack(
            children: [
              Positioned.fill(child: widget.adapter.buildMap(context)),
              Positioned(
                top: 12,
                left: 12,
                right: 12,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _Legend(coloring: _coloring, palette: p, track: c.track),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Material(
                          color: cs.surfaceContainerLowest,
                          elevation: WalkElevation.level1,
                          borderRadius: BorderRadius.circular(20),
                          child: SegmentedButton<WalkTrackColoring>(
                            showSelectedIcon: false,
                            style: const ButtonStyle(
                              visualDensity: VisualDensity(
                                horizontal: -3,
                                vertical: -3,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            segments: const [
                              ButtonSegment(
                                value: WalkTrackColoring.speed,
                                label: Text('速度'),
                              ),
                              ButtonSegment(
                                value: WalkTrackColoring.elevation,
                                label: Text('海拔'),
                              ),
                            ],
                            selected: {
                              _coloring == WalkTrackColoring.none
                                  ? WalkTrackColoring.speed
                                  : _coloring,
                            },
                            onSelectionChanged: (s) {
                              setState(() => _coloring = s.first);
                              _pushTrack();
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MapFab(
                          icon: _follow
                              ? Icons.my_location
                              : Icons.location_searching,
                          tooltip: _follow ? '停止跟随' : '回放时镜头跟随',
                          selected: _follow,
                          onTap: () {
                            setState(() => _follow = !_follow);
                            widget.adapter.followCursor(_follow);
                          },
                        ),
                        const SizedBox(height: 8),
                        _MapFab(
                          icon: Icons.fit_screen_outlined,
                          tooltip: '显示整条轨迹',
                          onTap: () => widget.adapter.fitTrack(c.track),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        WalkReplayBar(controller: c, startClock: widget.startClock),
        ?widget.middle,
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Wrap(
            spacing: 8,
            children: [
              for (final k in shownKinds)
                ChoiceChip(
                  label: Text(k.label),
                  selected: kind == k,
                  onSelected: (_) => setState(() => _kind = k),
                ),
            ],
          ),
        ),
        WalkMetricCurve(
          controller: c,
          kind: kind,
          title: widget.curveTitles[kind],
        ),
      ],
    );
  }
}

class _MapFab extends StatelessWidget {
  const _MapFab({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: selected ? cs.secondaryContainer : cs.surfaceContainerHigh,
        elevation: WalkElevation.level1,
        borderRadius: BorderRadius.circular(WalkRadius.lg),
        child: InkWell(
          borderRadius: BorderRadius.circular(WalkRadius.lg),
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(
              icon,
              color: selected ? cs.onSecondaryContainer : cs.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}

/// 着色图例：渐变条 + 本次记录的最小/最大值。
class _Legend extends StatelessWidget {
  const _Legend({
    required this.coloring,
    required this.palette,
    required this.track,
  });

  final WalkTrackColoring coloring;
  final WalkPalette palette;
  final WalkTrack track;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isSpeed = coloring != WalkTrackColoring.elevation;
    final kind = isSpeed ? WalkMetricKind.speed : WalkMetricKind.elevation;
    final r = track.rangeOf(kind);
    final ramp = isSpeed ? palette.speedRamp : palette.elevationRamp;
    String f(double v) => v.toStringAsFixed(kind.decimals);
    // 图例放在横向 Row 里，宽度不受限制；里面的 Column 用了 stretch（让渐变条撑满），
    // 必须先用 IntrinsicWidth 把宽度定成「文字需要的宽度」，否则会要求无限宽。
    return IntrinsicWidth(
      child: Container(
        constraints: const BoxConstraints(minWidth: 118),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(WalkRadius.md),
          boxShadow: const [
            BoxShadow(
              color: Color(0x26000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isSpeed ? '按速度着色' : '按海拔着色',
              style: text.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
            const SizedBox(height: 5),
            Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(colors: ramp),
              ),
            ),
            const SizedBox(height: 5),
            if (r != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    f(r.min),
                    style: text.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    '${f(r.max)} ${kind.unit}',
                    style: text.labelSmall?.copyWith(
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// 详情页里「步态分段条」与回放的联动：点击分段 → 回放跳到该段起点。
/// 把 [WalkGaitBar] 的 onSelected 接到这里即可。
extension WalkReplaySegments on WalkReplayController {
  /// [segments] 按顺序、时长之和约等于整条记录；返回该段起点对应的点下标并 seek。
  void seekToSegment(List<WalkGaitSegment> segments, int segmentIndex) {
    var ms = 0;
    for (var i = 0; i < segmentIndex && i < segments.length; i++) {
      ms += segments[i].duration.inMilliseconds;
    }
    seekToFraction(
      track.totalElapsed.inMilliseconds == 0
          ? 0
          : ms / track.totalElapsed.inMilliseconds,
    );
  }

  /// 当前点落在第几段（用于高亮分段条）；找不到返回 null。
  int? segmentAtCursor(List<WalkGaitSegment> segments) {
    final cur = current;
    if (cur == null || segments.isEmpty) return null;
    final total = segments.fold<int>(
      0,
      (a, s) => a + s.duration.inMilliseconds,
    );
    if (total == 0) return null;
    // 分段总长与轨迹总长可能有微小差异，按比例换算
    final t =
        cur.elapsed.inMilliseconds /
        (track.totalElapsed.inMilliseconds == 0
            ? 1
            : track.totalElapsed.inMilliseconds) *
        total;
    var acc = 0;
    for (var i = 0; i < segments.length; i++) {
      acc += segments[i].duration.inMilliseconds;
      if (t <= acc) return i;
    }
    return segments.length - 1;
  }
}
