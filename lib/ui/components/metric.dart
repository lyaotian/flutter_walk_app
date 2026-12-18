import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';

/// 大号读数：数值 + 单位，如「4.82 km」。
/// 数字用等宽数字，单位用次要色。
class WalkMetric extends StatelessWidget {
  const WalkMetric({
    super.key,
    required this.value,
    this.unit,
    this.style,
    this.unitStyle,
    this.color,
    this.crossAxisAlignment = CrossAxisAlignment.end,
  });

  final String value;
  final String? unit;

  /// 默认 [WalkType.metricXL]
  final TextStyle? style;
  final TextStyle? unitStyle;
  final Color? color;
  final CrossAxisAlignment crossAxisAlignment;

  /// 统计页大数字（60）
  const WalkMetric.large({
    super.key,
    required this.value,
    this.unit,
    this.color,
  }) : style = WalkType.metricL,
       unitStyle = null,
       crossAxisAlignment = CrossAxisAlignment.end;

  /// 汇总格数字（24）
  const WalkMetric.small({
    super.key,
    required this.value,
    this.unit,
    this.color,
  }) : style = WalkType.metricS,
       unitStyle = null,
       crossAxisAlignment = CrossAxisAlignment.end;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final s = (style ?? WalkType.metricXL).copyWith(
      color: color ?? cs.onSurface,
    );
    final u = (unitStyle ?? WalkType.metricUnit).copyWith(
      color: cs.onSurfaceVariant,
      fontSize: (s.fontSize ?? 24) * 0.3 < 12 ? 12 : (s.fontSize ?? 24) * 0.3,
    );
    return Semantics(
      label: '$value${unit ?? ''}',
      child: ExcludeSemantics(
        // 字号很大（记录页 68），窄屏或距离很长（如 123.45 km）时可能放不下，
        // 放不下就整体等比缩小，而不是溢出。宽度足够时和原来一样大。
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.bottomStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: crossAxisAlignment,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: s),
              if (unit != null) ...[
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(unit!, style: u),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 浮层里的三列读数：时长 / 当前速度 / 配速。每列上面一行标签。
class WalkMetricRow extends StatelessWidget {
  const WalkMetricRow({super.key, required this.items});

  final List<WalkMetricItem> items;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return IntrinsicHeight(
      child: Row(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              VerticalDivider(
                width: 28,
                thickness: 1,
                color: cs.outlineVariant,
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    items[i].label,
                    style: text.labelMedium?.copyWith(
                      color: cs.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Flexible(
                        child: Text(
                          items[i].value,
                          style: WalkType.metricS.copyWith(color: cs.onSurface),
                          maxLines: 1,
                          overflow: TextOverflow.fade,
                          softWrap: false,
                        ),
                      ),
                      if (items[i].unit != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 2),
                          child: Text(
                            items[i].unit!,
                            style: text.labelSmall?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class WalkMetricItem {
  const WalkMetricItem(this.label, this.value, {this.unit});
  final String label;
  final String value;
  final String? unit;
}

/// 指标卡：图标 + 标签 + 数值 + 一行口径说明。
/// 说明行是必填的，用来写「估算值」「区域天气，非现场实测」「仅供参考」等。
class WalkMetricTile extends StatelessWidget {
  const WalkMetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
    required this.note,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;

  /// 数据来源或口径
  final String note;

  /// 例如噪音的迷你柱状图
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 11, 14, 12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(WalkRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: cs.primary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: text.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: WalkType.metricS.copyWith(color: cs.onSurface),
              ),
              if (unit != null) ...[
                const SizedBox(width: 2),
                Text(
                  unit!,
                  style: text.labelSmall?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
          if (trailing != null) ...[const SizedBox(height: 6), trailing!],
          const SizedBox(height: 3),
          Text(
            note,
            style: text.labelSmall?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w400,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

/// 迷你柱状图（噪音等一小段时序），自绘，无依赖。
class WalkMiniBars extends StatelessWidget {
  const WalkMiniBars({
    super.key,
    required this.values,
    this.height = 16,
    this.color,
  });

  /// 0~1
  final List<double> values;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = (color ?? Theme.of(context).colorScheme.tertiary).withValues(
      alpha: 0.55,
    );
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < values.length; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Expanded(
                child: FractionallySizedBox(
                  heightFactor: values[i].clamp(0.05, 1.0),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(1),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 汇总格：标签 + 数值 + 可选小字，用于统计页底部 2 列网格。
class WalkStatCell extends StatelessWidget {
  const WalkStatCell({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.note,
  });

  final String label;
  final String value;
  final String? unit;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: WalkType.metricXS.copyWith(color: cs.onSurface),
              ),
              if (unit != null) ...[
                const SizedBox(width: 3),
                Text(
                  unit!,
                  style: text.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
          if (note != null)
            Text(
              note!,
              style: text.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
                fontWeight: FontWeight.w400,
              ),
            ),
        ],
      ),
    );
  }
}

/// 汇总网格：2 列，中间和行间有分隔线。
class WalkStatGrid extends StatelessWidget {
  const WalkStatGrid({super.key, required this.cells});

  final List<WalkStatCell> cells;

  @override
  Widget build(BuildContext context) {
    final line = BorderSide(
      color: Theme.of(context).colorScheme.outlineVariant,
    );
    final rows = <Widget>[];
    for (var i = 0; i < cells.length; i += 2) {
      rows.add(
        DecoratedBox(
          decoration: BoxDecoration(border: Border(bottom: line)),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: cells[i],
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: line.color),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: i + 1 < cells.length
                        ? cells[i + 1]
                        : const SizedBox.shrink(),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(border: Border(top: line)),
      child: Column(children: rows),
    );
  }
}
