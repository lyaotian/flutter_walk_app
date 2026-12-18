import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';

/// 统计页柱状图：每根柱子一个值，只强调一根（[highlight]），其余为浅色。
/// 可选叠加折线（第二指标，如卡路里）。自绘，无依赖。
///
/// 规则（对应设计规范）：
/// - 每张图只强调一个值：当前小时 / 今天 / 最多的月份；
/// - 未结束的周期（如本月）用 [inProgress] 标出，用更浅的灰色；
/// - 图表标题写结论而不是主题，由调用方放在图表上方。
class WalkBarChart extends StatelessWidget {
  const WalkBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.highlight,
    this.inProgress = const {},
    this.line,
    this.height = 150,
    this.labelStep = 1,
    this.annotate = const {},
    this.average,
    this.unit = 'km',
    this.onTap,
  });

  /// 允许 null：该位置没有数据（如未来日期）
  final List<double?> values;
  final List<String> labels;
  final int? highlight;
  final Set<int> inProgress;

  /// 折线（与柱子一一对应，同长度），用第三色
  final List<double>? line;
  final double height;

  /// X 轴每隔几个显示一个标签
  final int labelStep;

  /// 在某根柱子上方标注文字，如 {12: '9.6'}
  final Map<int, String> annotate;

  /// 平均线（虚线）
  final double? average;
  final String unit;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final cs = Theme.of(context).colorScheme;
    return Semantics(
      container: true,
      label: '柱状图，共 ${values.length} 项',
      child: SizedBox(
        height: height,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: onTap == null
              ? null
              : (d) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null) return;
                  final w = box.size.width - 32; // 与 painter 的左右留白一致
                  final i = ((d.localPosition.dx - 16) / (w / values.length))
                      .floor();
                  if (i >= 0 && i < values.length) onTap!(i);
                },
          child: CustomPaint(
            size: Size.infinite,
            painter: _BarPainter(
              values: values,
              labels: labels,
              highlight: highlight,
              inProgress: inProgress,
              line: line,
              labelStep: labelStep,
              annotate: annotate,
              average: average,
              barColor: p.chartMuted,
              hiColor: p.chartHighlight,
              progressColor: p.chartInProgress,
              lineColor: p.chartSecondary,
              gridColor: p.chartGrid,
              textColor: cs.onSurfaceVariant,
              strongText: cs.onSurface,
              fontFamily: WalkType.latin,
            ),
          ),
        ),
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.values,
    required this.labels,
    required this.highlight,
    required this.inProgress,
    required this.line,
    required this.labelStep,
    required this.annotate,
    required this.average,
    required this.barColor,
    required this.hiColor,
    required this.progressColor,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
    required this.strongText,
    required this.fontFamily,
  });

  final List<double?> values;
  final List<String> labels;
  final int? highlight;
  final Set<int> inProgress;
  final List<double>? line;
  final int labelStep;
  final Map<int, String> annotate;
  final double? average;
  final Color barColor,
      hiColor,
      progressColor,
      lineColor,
      gridColor,
      textColor,
      strongText;
  final String fontFamily;

  TextPainter _tp(
    String s,
    Color c, {
    double size = 10,
    FontWeight w = FontWeight.w400,
  }) => TextPainter(
    text: TextSpan(
      text: s,
      style: TextStyle(
        color: c,
        fontSize: size,
        fontWeight: w,
        fontFamily: fontFamily,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const left = 16.0, right = 16.0, bottom = 18.0, top = 14.0;
    final w = size.width - left - right;
    final h = size.height - bottom - top;
    final maxV = [
      for (final v in values) v ?? 0,
      ?average,
    ].fold<double>(0, (a, b) => b > a ? b : a);
    final yMax = maxV <= 0 ? 1.0 : maxV * 1.15;
    final slot = w / values.length;
    final barW = (slot * 0.72).clamp(2.0, 22.0);

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + h * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + w, y), grid);
    }

    for (var i = 0; i < values.length; i++) {
      final v = values[i];
      if (v == null || v <= 0) continue;
      final bh = h * v / yMax;
      final x = left + slot * i + (slot - barW) / 2;
      final c = i == highlight
          ? hiColor
          : (inProgress.contains(i) ? progressColor : barColor);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, top + h - bh, barW, bh),
          topLeft: const Radius.circular(3),
          topRight: const Radius.circular(3),
        ),
        Paint()..color = c,
      );
      final note = annotate[i];
      if (note != null) {
        final t = _tp(note, strongText, w: FontWeight.w500);
        t.paint(
          canvas,
          Offset(x + barW / 2 - t.width / 2, top + h - bh - t.height - 2),
        );
      }
    }

    if (average != null) {
      final y = top + h - h * average! / yMax;
      final dash = Paint()
        ..color = textColor
        ..strokeWidth = 1;
      for (double x = left; x < left + w; x += 6) {
        canvas.drawLine(
          Offset(x, y),
          Offset((x + 3).clamp(0, left + w), y),
          dash,
        );
      }
      final t = _tp('日均 ${average!.toStringAsFixed(1)}', textColor);
      t.paint(canvas, Offset(left + w - t.width, y - t.height - 1));
    }

    if (line != null && line!.length == values.length) {
      final lMax = line!.fold<double>(0, (a, b) => b > a ? b : a) * 1.15;
      final path = Path();
      final dot = Paint()..color = lineColor;
      for (var i = 0; i < line!.length; i++) {
        final x = left + slot * i + slot / 2;
        final y = top + h - h * line![i] / (lMax <= 0 ? 1 : lMax);
        i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = lineColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round,
      );
      for (var i = 0; i < line!.length; i++) {
        canvas.drawCircle(
          Offset(
            left + slot * i + slot / 2,
            top + h - h * line![i] / (lMax <= 0 ? 1 : lMax),
          ),
          2.5,
          dot,
        );
      }
    }

    for (var i = 0; i < labels.length; i += labelStep) {
      final t = _tp(labels[i], textColor, size: 9.5);
      t.paint(
        canvas,
        Offset(
          left + slot * i + slot / 2 - t.width / 2,
          size.height - t.height,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarPainter o) =>
      o.values != values ||
      o.highlight != highlight ||
      o.line != line ||
      o.average != average ||
      o.barColor != barColor ||
      o.hiColor != hiColor;
}
