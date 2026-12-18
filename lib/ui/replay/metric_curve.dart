import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'replay_controller.dart';
import 'track_data.dart';

/// 指标曲线（速度 / 海拔 / 噪音 / 步频），自绘，可拖动。
///
/// - 横轴为距离（km），纵轴为 [kind] 的值；
/// - 竖线表示 [controller] 当前位置；
/// - 手指按下或拖动 → 控制器 seek，地图上的点同步移动；
/// - 松手后若之前在播放，则继续播放；
/// - 数据缺失（例如没开噪音）时显示空状态，不画线。
class WalkMetricCurve extends StatelessWidget {
  const WalkMetricCurve({
    super.key,
    required this.controller,
    required this.kind,
    this.height = 170,
    this.title,
  });

  final WalkReplayController controller;
  final WalkMetricKind kind;
  final double height;

  /// 曲线上方的结论式标题，如「后半程更快，最高 6.2 km/h」
  final String? title;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final track = controller.track;
    final has = track.hasMetric(kind);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(title ?? kind.label, style: text.titleSmall),
              ),
              Text(
                kind.unit,
                style: text.labelSmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: height,
          child: has
              ? _Scrubbable(controller: controller, kind: kind)
              : Center(
                  child: Text(
                    '这次没有${kind.label}数据',
                    style: text.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ),
        ),
        if (kind.note != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 2, 20, 0),
            child: Text(
              kind.note!,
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

class _Scrubbable extends StatelessWidget {
  const _Scrubbable({required this.controller, required this.kind});

  final WalkReplayController controller;
  final WalkMetricKind kind;

  static const double _left = 36, _right = 16;

  void _seek(Offset local, double width) {
    final track = controller.track;
    if (track.isEmpty) return;
    final plotW = width - _left - _right;
    if (plotW <= 0) return;
    final f = ((local.dx - _left) / plotW).clamp(0.0, 1.0);
    controller.seekToDistance(track.totalKm * f);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.walk;
    final cs = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, c) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => _seek(d.localPosition, c.maxWidth),
          onHorizontalDragStart: (d) {
            controller.beginScrub();
            _seek(d.localPosition, c.maxWidth);
          },
          onHorizontalDragUpdate: (d) => _seek(d.localPosition, c.maxWidth),
          onHorizontalDragEnd: (_) => controller.endScrub(),
          onHorizontalDragCancel: controller.endScrub,
          child: Semantics(
            label: '${kind.label}曲线，可左右拖动查看',
            child: AnimatedBuilder(
              animation: controller,
              builder: (context, _) => CustomPaint(
                size: Size.infinite,
                painter: _CurvePainter(
                  track: controller.track,
                  kind: kind,
                  cursor: controller.index,
                  line: p.chartHighlight,
                  grid: p.chartGrid,
                  text: cs.onSurfaceVariant,
                  strong: cs.onSurface,
                  bubbleBg: cs.inverseSurface,
                  bubbleFg: cs.onInverseSurface,
                  fontFamily: WalkType.latin,
                  left: _left,
                  right: _right,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CurvePainter extends CustomPainter {
  _CurvePainter({
    required this.track,
    required this.kind,
    required this.cursor,
    required this.line,
    required this.grid,
    required this.text,
    required this.strong,
    required this.bubbleBg,
    required this.bubbleFg,
    required this.fontFamily,
    required this.left,
    required this.right,
  });

  final WalkTrack track;
  final WalkMetricKind kind;
  final int cursor;
  final Color line, grid, text, strong, bubbleBg, bubbleFg;
  final String fontFamily;
  final double left, right;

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
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();

  @override
  void paint(Canvas canvas, Size size) {
    const top = 22.0, bottom = 18.0;
    final plotW = size.width - left - right;
    final plotH = size.height - top - bottom;
    final r = track.rangeOf(kind);
    if (r == null || track.isEmpty || plotW <= 0) return;

    // 纵轴：留 10% 余量，取整到好看的刻度
    var lo = r.min, hi = r.max;
    final pad = (hi - lo).abs() < 1e-6 ? 1.0 : (hi - lo) * 0.12;
    lo -= pad;
    hi += pad;
    if (kind != WalkMetricKind.elevation && lo < 0) lo = 0;

    final totalKm = track.totalKm <= 0 ? 1.0 : track.totalKm;
    double xOf(double km) => left + plotW * km / totalKm;
    double yOf(double v) => top + plotH * (1 - (v - lo) / (hi - lo));

    // 网格 + 纵轴标签
    final gp = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 3; i++) {
      final y = top + plotH * i / 3;
      canvas.drawLine(Offset(left, y), Offset(left + plotW, y), gp);
      final v = hi - (hi - lo) * i / 3;
      final t = _tp(v.toStringAsFixed(kind.decimals), text);
      t.paint(canvas, Offset(left - 6 - t.width, y - t.height / 2));
    }
    // 横轴标签（km）
    final step = totalKm > 8 ? 2.0 : 1.0;
    for (var k = 0.0; k <= totalKm + 1e-6; k += step) {
      final t = _tp('${k.toStringAsFixed(0)} km', text, size: 9.5);
      t.paint(canvas, Offset(xOf(k) - t.width / 2, size.height - t.height));
    }

    // 面积 + 折线，遇到空值或暂停断点就断开
    final linePaint = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final fillPaint = Paint()
      ..color = line.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    Path? seg;
    double? segStartX, lastX;
    void flush() {
      if (seg == null || lastX == null || segStartX == null) return;
      final area = Path.from(seg!)
        ..lineTo(lastX, top + plotH)
        ..lineTo(segStartX, top + plotH)
        ..close();
      canvas.drawPath(area, fillPaint);
      canvas.drawPath(seg!, linePaint);
      seg = null;
    }

    for (final pt in track.points) {
      final v = kind.of(pt);
      if (v == null) {
        flush();
        continue;
      }
      final x = xOf(pt.distanceKm), y = yOf(v);
      if (seg == null) {
        seg = Path()..moveTo(x, y);
        segStartX = x;
      } else {
        seg!.lineTo(x, y);
      }
      lastX = x;
      if (pt.paused) flush();
    }
    flush();

    // 当前位置：竖线 + 点 + 气泡
    final cp = track.points[cursor.clamp(0, track.length - 1)];
    final cv = kind.of(cp);
    final cx = xOf(cp.distanceKm);
    canvas.drawLine(
      Offset(cx, top),
      Offset(cx, top + plotH),
      Paint()
        ..color = strong.withValues(alpha: 0.5)
        ..strokeWidth = 1.5,
    );
    if (cv != null) {
      final cy = yOf(cv);
      canvas.drawCircle(Offset(cx, cy), 6, Paint()..color = Colors.white);
      canvas.drawCircle(Offset(cx, cy), 4.5, Paint()..color = line);
      final label =
          '${cp.distanceKm.toStringAsFixed(2)} km · ${cv.toStringAsFixed(kind.decimals)} ${kind.unit}';
      final t = _tp(label, bubbleFg, size: 11, w: FontWeight.w500);
      final w = t.width + 16, h = t.height + 8;
      final bx = (cx - w / 2).clamp(left - 8, size.width - right - w + 8);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(bx, 0, w, h),
        const Radius.circular(8),
      );
      canvas.drawRRect(rect, Paint()..color = bubbleBg);
      t.paint(canvas, Offset(bx + 8, 4));
    }
  }

  @override
  bool shouldRepaint(covariant _CurvePainter o) =>
      o.cursor != cursor ||
      o.kind != kind ||
      o.track != track ||
      o.line != line;
}
