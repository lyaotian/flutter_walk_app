import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'map_adapter.dart';
import 'track_data.dart';

/// 不依赖任何地图库的简易地图：用 CustomPainter 画轨迹和当前位置点。
///
/// 用途：
/// 1. 在没选定地图库之前，让「曲线 ↔ 地图 ↔ 回放」联动先跑起来；
/// 2. 单元测试 / Widget 测试时当作假地图；
/// 3. 作为实现 [WalkMapAdapter] 的参考。
///
/// 没有底图瓦片，只有一张简单的底色网格。
class CanvasMapAdapter extends WalkMapAdapter {
  CanvasMapAdapter({required this.palette});

  final WalkPalette palette;

  final _state = ValueNotifier<_MapState>(const _MapState());

  @override
  Widget buildMap(BuildContext context) => ValueListenableBuilder<_MapState>(
    valueListenable: _state,
    builder: (_, s, _) => ClipRect(
      child: CustomPaint(
        size: Size.infinite,
        painter: _MapPainter(s, palette, Theme.of(context).colorScheme),
      ),
    ),
  );

  @override
  Future<void> setTrack(
    WalkTrack track, {
    WalkTrackColoring coloring = WalkTrackColoring.none,
    List<double> stops = const [],
  }) async {
    _state.value = _state.value.copyWith(
      track: track,
      coloring: coloring,
      fractions: walkColorFractions(track, coloring),
    );
  }

  @override
  Future<void> setCursor(WalkTrackPoint? point) async {
    _state.value = _state.value.copyWith(
      cursor: point,
      clearCursor: point == null,
    );
  }

  @override
  Future<void> fitTrack(
    WalkTrack track, {
    EdgeInsets padding = const EdgeInsets.all(48),
  }) async {
    _state.value = _state.value.copyWith(padding: padding);
  }

  @override
  Future<void> followCursor(bool follow) async {
    _state.value = _state.value.copyWith(follow: follow);
  }

  @override
  void dispose() => _state.dispose();
}

@immutable
class _MapState {
  const _MapState({
    this.track,
    this.coloring = WalkTrackColoring.none,
    this.fractions = const [],
    this.cursor,
    this.padding = const EdgeInsets.all(48),
    this.follow = false,
  });

  final WalkTrack? track;
  final WalkTrackColoring coloring;
  final List<double> fractions;
  final WalkTrackPoint? cursor;
  final EdgeInsets padding;
  final bool follow;

  _MapState copyWith({
    WalkTrack? track,
    WalkTrackColoring? coloring,
    List<double>? fractions,
    WalkTrackPoint? cursor,
    bool clearCursor = false,
    EdgeInsets? padding,
    bool? follow,
  }) => _MapState(
    track: track ?? this.track,
    coloring: coloring ?? this.coloring,
    fractions: fractions ?? this.fractions,
    cursor: clearCursor ? null : (cursor ?? this.cursor),
    padding: padding ?? this.padding,
    follow: follow ?? this.follow,
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.s, this.p, this.cs);

  final _MapState s;
  final WalkPalette p;
  final ColorScheme cs;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = p.mapLand);
    final grid = Paint()
      ..color = p.mapBlock
      ..strokeWidth = 14;
    for (double x = -10; x < size.width + 40; x += 64) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x + 18, size.height),
        Paint()
          ..color = p.mapRoad
          ..strokeWidth = 5,
      );
    }
    for (double y = 20; y < size.height + 40; y += 56) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y - 10),
        Paint()
          ..color = p.mapRoad
          ..strokeWidth = 5,
      );
    }
    canvas.drawCircle(
      Offset(size.width * 0.18, size.height * 0.72),
      42,
      Paint()..color = p.mapPark,
    );
    canvas.drawLine(
      Offset(0, size.height * 0.9),
      Offset(size.width, size.height * 0.82),
      Paint()
        ..color = p.mapWater
        ..strokeWidth = 16,
    );
    if (grid.strokeWidth < 0) return; // 保持变量被使用

    final track = s.track;
    if (track == null || track.isEmpty) return;

    // 经纬度 → 画布：等比缩放并居中到留白区域
    var minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
    for (final q in track.points) {
      if (q.lat < minLat) minLat = q.lat;
      if (q.lat > maxLat) maxLat = q.lat;
      if (q.lng < minLng) minLng = q.lng;
      if (q.lng > maxLng) maxLng = q.lng;
    }
    final area = Rect.fromLTRB(
      s.padding.left,
      s.padding.top,
      size.width - s.padding.right,
      size.height - s.padding.bottom,
    );
    final dLat = (maxLat - minLat).abs() < 1e-9 ? 1e-6 : maxLat - minLat;
    final dLng = (maxLng - minLng).abs() < 1e-9 ? 1e-6 : maxLng - minLng;
    final scale = [
      area.width / dLng,
      area.height / dLat,
    ].reduce((a, b) => a < b ? a : b);
    final ox = area.left + (area.width - dLng * scale) / 2;
    final oy = area.top + (area.height - dLat * scale) / 2;
    Offset map(WalkTrackPoint q) =>
        Offset(ox + (q.lng - minLng) * scale, oy + (maxLat - q.lat) * scale);

    // 跟随模式：以当前点为中心平移
    var shift = Offset.zero;
    if (s.follow && s.cursor != null) {
      shift = Offset(size.width / 2, size.height / 2) - map(s.cursor!);
    }

    // 白色描边 + 着色线段
    final pts = track.points;
    final casing = Paint()
      ..color = p.trackCasing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final ramp = s.coloring == WalkTrackColoring.elevation
        ? p.elevationRamp
        : p.speedRamp;
    for (var i = 1; i < pts.length; i++) {
      if (pts[i - 1].paused) continue; // 暂停处不连线
      canvas.drawLine(map(pts[i - 1]) + shift, map(pts[i]) + shift, casing);
    }
    for (var i = 1; i < pts.length; i++) {
      if (pts[i - 1].paused) continue;
      final t = s.fractions.length == pts.length ? s.fractions[i] : 0.0;
      final c = s.coloring == WalkTrackColoring.none
          ? p.track
          : walkSampleRamp(ramp, t);
      canvas.drawLine(
        map(pts[i - 1]) + shift,
        map(pts[i]) + shift,
        Paint()
          ..color = c
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }

    // 起点
    final st = map(pts.first) + shift;
    canvas.drawCircle(st, 7, Paint()..color = Colors.white);
    canvas.drawCircle(st, 5, Paint()..color = p.track);
    canvas.drawCircle(st, 3, Paint()..color = Colors.white);

    // 当前位置
    final cur = s.cursor;
    if (cur != null) {
      final c = map(cur) + shift;
      canvas.drawCircle(c, 20, Paint()..color = p.accuracyFill);
      canvas.drawCircle(
        c,
        20,
        Paint()
          ..color = p.accuracyStroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
      canvas.drawCircle(c, 10, Paint()..color = Colors.white);
      canvas.drawCircle(c, 7.5, Paint()..color = cs.primary);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter o) => o.s != s;
}
