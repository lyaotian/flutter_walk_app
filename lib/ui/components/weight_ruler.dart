import 'package:material_ui/material_ui.dart';

/// 横向刻度尺（设计稿「首次引导 2 / 3」）：左右拖动选择数值，中间的竖线是当前值。
///
/// 每 1 个单位 60 像素：每 0.2 一条短刻度，整数处是长刻度并标数字，两端渐隐。
/// 数值由外面保存（拖动时连续变化，显示时再取一位小数）。
/// 读屏软件可以用「增加 / 减少」调整，每次 0.5。
class WalkWeightRuler extends StatelessWidget {
  const WalkWeightRuler({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 20,
    this.max = 300,
    this.pixelsPerUnit = 60,
    this.unit = 'kg',
    this.label = '体重',
  });

  final double value;
  final ValueChanged<double> onChanged;
  final double min;
  final double max;

  /// 每 1 个单位多少像素
  final double pixelsPerUnit;
  final String unit;
  final String label;

  double _clamp(double v) => v < min ? min : (v > max ? max : v);

  String _fmt(double v) => '${_clamp(v).toStringAsFixed(1)} $unit';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final v = _clamp(value);
    return Semantics(
      slider: true,
      label: label,
      value: _fmt(v),
      increasedValue: _fmt(v + 0.5),
      decreasedValue: _fmt(v - 0.5),
      onIncrease: () => onChanged(_clamp(v + 0.5)),
      onDecrease: () => onChanged(_clamp(v - 0.5)),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) =>
            onChanged(_clamp(v - d.delta.dx / pixelsPerUnit)),
        child: SizedBox(
          height: 64,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 两端渐隐：22% 以内从透明过渡到不透明
              Positioned.fill(
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (rect) => const LinearGradient(
                    colors: [
                      Color(0x00000000),
                      Color(0xFF000000),
                      Color(0xFF000000),
                      Color(0x00000000),
                    ],
                    stops: [0, 0.22, 0.78, 1],
                  ).createShader(rect),
                  child: CustomPaint(
                    painter: _RulerPainter(
                      value: v,
                      min: min,
                      max: max,
                      ppu: pixelsPerUnit,
                      minor: cs.outline,
                      major: cs.onSurfaceVariant,
                      labelColor: cs.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
              // 中间的指示线，不参与渐隐
              Positioned(
                top: -6,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 4,
                    height: 44,
                    decoration: BoxDecoration(
                      color: cs.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RulerPainter extends CustomPainter {
  _RulerPainter({
    required this.value,
    required this.min,
    required this.max,
    required this.ppu,
    required this.minor,
    required this.major,
    required this.labelColor,
  });

  final double value;
  final double min;
  final double max;
  final double ppu;
  final Color minor;
  final Color major;
  final Color labelColor;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final half = cx / ppu + 1;
    // 以 0.2 为一格，用整数下标避免浮点累加误差
    final first = ((value - half) * 5).floor();
    final last = ((value + half) * 5).ceil();
    final minorPaint = Paint()
      ..color = minor
      ..strokeWidth = 1;
    final majorPaint = Paint()
      ..color = major
      ..strokeWidth = 2;
    for (var i = first; i <= last; i++) {
      final k = i / 5;
      if (k < min - 1e-9 || k > max + 1e-9) continue;
      final x = cx + (k - value) * ppu;
      final isMajor = i % 5 == 0;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, isMajor ? 28 : 16),
        isMajor ? majorPaint : minorPaint,
      );
      if (isMajor) {
        final tp = TextPainter(
          text: TextSpan(
            text: k.round().toString(),
            style: TextStyle(color: labelColor, fontSize: 12),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, 34));
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RulerPainter old) =>
      old.value != value || old.minor != minor || old.major != major;
}
