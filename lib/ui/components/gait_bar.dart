import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'chips.dart';

/// 一段步态。
@immutable
class WalkGaitSegment {
  const WalkGaitSegment({
    required this.gait,
    required this.duration,
    this.distanceKm = 0,
    this.manual = false,
  });

  final WalkGait gait;
  final Duration duration;
  final double distanceKm;

  /// true = 用户手动改标（gait_source = manual），不再被自动判断覆盖
  final bool manual;

  WalkGaitSegment copyWith({WalkGait? gait, bool? manual}) => WalkGaitSegment(
    gait: gait ?? this.gait,
    duration: duration,
    distanceKm: distanceKm,
    manual: manual ?? this.manual,
  );
}

/// 步态分段条：按时长比例排列，点选一段回调 [onSelected]。
/// 自绘，无第三方依赖。
class WalkGaitBar extends StatelessWidget {
  const WalkGaitBar({
    super.key,
    required this.segments,
    required this.selected,
    required this.onSelected,
    this.height = WalkSize.gaitBar,
  });

  final List<WalkGaitSegment> segments;
  final int? selected;
  final ValueChanged<int> onSelected;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final total = segments.fold<int>(
      0,
      (a, s) => a + s.duration.inMilliseconds,
    );
    if (total == 0) return SizedBox(height: height);
    return LayoutBuilder(
      builder: (context, c) {
        const gap = 2.0;
        final usable = c.maxWidth - gap * (segments.length - 1);
        return SizedBox(
          height: height,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(WalkRadius.sm),
            child: Row(
              children: [
                for (var i = 0; i < segments.length; i++) ...[
                  if (i > 0) const SizedBox(width: gap),
                  Semantics(
                    button: true,
                    selected: i == selected,
                    label:
                        '第${i + 1}段，${segments[i].gait.label}，${_fmt(segments[i].duration)}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(i),
                      child: Container(
                        width:
                            (usable *
                                    segments[i].duration.inMilliseconds /
                                    total)
                                .clamp(4.0, double.infinity),
                        height: height,
                        decoration: BoxDecoration(
                          color: segments[i].gait.color(p),
                          border: i == selected
                              ? Border.all(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurface,
                                  width: 3,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static String _fmt(Duration d) => '${d.inMinutes}分${d.inSeconds % 60}秒';
}

/// 分段条下方的图例：步行 / 跑步 / 静止各自累计时长与距离。
class WalkGaitLegend extends StatelessWidget {
  const WalkGaitLegend({super.key, required this.segments});

  final List<WalkGaitSegment> segments;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final cs = Theme.of(context).colorScheme;
    final style = Theme.of(context).textTheme.labelSmall
        ?.copyWith(color: cs.onSurfaceVariant, fontWeight: FontWeight.w400);
    Widget item(WalkGait g) {
      final list = segments.where((s) => s.gait == g);
      final d = list.fold<Duration>(Duration.zero, (a, s) => a + s.duration);
      final km = list.fold<double>(0, (a, s) => a + s.distanceKm);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: g.color(p),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 5),
          Text.rich(
            TextSpan(
              style: style,
              children: [
                TextSpan(text: '${g.label} '),
                TextSpan(
                  text: _mmss(d),
                  style: TextStyle(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                if (g != WalkGait.idle)
                  TextSpan(text: ' · ${km.toStringAsFixed(2)} km'),
              ],
            ),
          ),
        ],
      );
    }

    return Wrap(
      spacing: 14,
      runSpacing: 4,
      children: [item(WalkGait.walk), item(WalkGait.run), item(WalkGait.idle)],
    );
  }

  static String _mmss(Duration d) =>
      '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
}

/// 选中一段后的改标卡片：显示该段信息，并用分段按钮改标为步行 / 跑步。
/// 静止段不可改。
class WalkSegmentEditor extends StatelessWidget {
  const WalkSegmentEditor({
    super.key,
    required this.index,
    required this.segment,
    required this.timeRange,
    this.cadenceSpm,
    required this.onRelabel,
  });

  final int index;
  final WalkGaitSegment segment;

  /// 例如 "19:10–19:14"
  final String timeRange;
  final int? cadenceSpm;
  final ValueChanged<WalkGait> onRelabel;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final idle = segment.gait == WalkGait.idle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(WalkRadius.lg),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '第 ${index + 1} 段 · ${segment.gait.label}',
                      style: text.titleSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        timeRange,
                        '${segment.distanceKm.toStringAsFixed(2)} km',
                        if (cadenceSpm != null && !idle) '步频 $cadenceSpm spm',
                      ].join(' · '),
                      style: text.bodySmall?.copyWith(
                        color: cs.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              if (!idle)
                SegmentedButton<WalkGait>(
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                    visualDensity: VisualDensity(horizontal: -2, vertical: -2),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(value: WalkGait.walk, label: Text('步行')),
                    ButtonSegment(value: WalkGait.run, label: Text('跑步')),
                  ],
                  selected: {segment.gait},
                  onSelectionChanged: (s) => onRelabel(s.first),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Text(
            idle
                ? '静止段不计入移动时间，不计算卡路里。'
                : (segment.manual
                      ? '已手动改标，该段不再被自动判断覆盖；卡路里与统计已重算。'
                      : '自动判断。手动改标后该段不再被自动覆盖，卡路里与统计随之重算。'),
            style: text.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w400,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
