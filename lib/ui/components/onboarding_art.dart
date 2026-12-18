import 'package:material_ui/material_ui.dart';

/// 首次引导顶部的插画，照设计稿的 SVG 用 Canvas 画出来（不依赖图片资源）。
///
/// 设计稿画布是 312 × 150，圆角 24，底色 surfaceContainer。
enum OnboardingArt { route, battery }

class WalkOnboardingArt extends StatelessWidget {
  const WalkOnboardingArt(this.art, {super.key});

  final OnboardingArt art;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: AspectRatio(
          aspectRatio: 312 / 150,
          child: ColoredBox(
            color: cs.surfaceContainer,
            child: CustomPaint(
              painter: switch (art) {
                OnboardingArt.route => _RoutePainter(cs),
                OnboardingArt.battery => _BatteryPainter(cs),
              },
            ),
          ),
        ),
      ),
    );
  }
}

abstract class _ArtPainter extends CustomPainter {
  _ArtPainter(this.cs);

  final ColorScheme cs;

  /// 按设计稿 312 × 150 的坐标画
  void draw(Canvas canvas);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 312, size.height / 150);
    draw(canvas);
    canvas.restore();
  }

  Paint fill(Color c) => Paint()..color = c;

  Paint stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  bool shouldRepaint(covariant _ArtPainter old) => old.cs != cs;
}

/// 第 1 步：一条弯曲的轨迹，起点白圈，终点是当前位置
class _RoutePainter extends _ArtPainter {
  _RoutePainter(super.cs);

  @override
  void draw(Canvas canvas) {
    canvas.drawCircle(const Offset(70, 128), 90, fill(const Color(0xFFDDE8D6)));
    canvas.drawCircle(const Offset(270, 20), 70, fill(const Color(0xFFD3E6E8)));
    // M40 118 C80 120 90 70 130 72 S170 110 200 96 S240 40 272 46
    final path = Path()
      ..moveTo(40, 118)
      ..cubicTo(80, 120, 90, 70, 130, 72)
      ..cubicTo(170, 74, 170, 110, 200, 96)
      ..cubicTo(230, 82, 240, 40, 272, 46);
    canvas.drawPath(path, stroke(cs.surfaceContainerLowest, 11));
    canvas.drawPath(path, stroke(cs.primary, 6));
    canvas.drawCircle(const Offset(40, 118), 8, fill(cs.surfaceContainerLowest));
    canvas.drawCircle(const Offset(40, 118), 8, stroke(cs.primary, 4));
    canvas.drawCircle(
      const Offset(272, 46),
      16,
      fill(cs.primary.withValues(alpha: 0.15)),
    );
    canvas.drawCircle(const Offset(272, 46), 8, fill(cs.primary));
    canvas.drawCircle(const Offset(272, 46), 8, stroke(cs.surfaceContainerLowest, 3));
  }
}

/// 第 3 步：电池加闪电，右上角一个红色的叉（被系统关掉）
class _BatteryPainter extends _ArtPainter {
  _BatteryPainter(super.cs);

  @override
  void draw(Canvas canvas) {
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(116, 26, 80, 100),
      const Radius.circular(14),
    );
    canvas.drawRRect(body, fill(cs.surfaceContainerLowest));
    canvas.drawRRect(body, stroke(cs.outline, 3));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(136, 18, 40, 10),
        const Radius.circular(4),
      ),
      fill(cs.outline),
    );
    final bolt = Path()
      ..moveTo(158, 54)
      ..lineTo(142, 86)
      ..lineTo(156, 86)
      ..lineTo(152, 112)
      ..lineTo(172, 76)
      ..lineTo(158, 76)
      ..close();
    canvas.drawPath(bolt, fill(cs.primary));
    canvas.drawCircle(const Offset(224, 44), 14, fill(cs.errorContainer));
    final x = stroke(cs.error, 3);
    canvas.drawLine(const Offset(218, 38), const Offset(230, 50), x);
    canvas.drawLine(const Offset(230, 38), const Offset(218, 50), x);
  }
}
