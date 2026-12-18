import 'package:flutter/widgets.dart';

import 'track_data.dart';

/// 轨迹着色方式。
enum WalkTrackColoring { none, speed, elevation }

/// 地图适配层：联动逻辑只依赖这个接口，不依赖任何地图库。
///
/// 以后选定 MapLibre / Google Maps / Apple Maps 时，实现一个
/// 子类即可（见文件末尾的说明），其余代码不用改。
abstract class WalkMapAdapter {
  /// 地图本体，放进布局里。
  Widget buildMap(BuildContext context);

  /// 画整条轨迹。
  /// [coloring] 为 speed / elevation 时，按 [colorStops] 给每一段着色；
  /// 暂停点（[WalkTrackPoint.paused]）之后不连线。
  Future<void> setTrack(
    WalkTrack track, {
    WalkTrackColoring coloring = WalkTrackColoring.none,
    List<double> stops = const [],
  });

  /// 移动「当前位置」高亮点。回放时每帧可能调用，实现里要保证开销小。
  Future<void> setCursor(WalkTrackPoint? point);

  /// 让镜头适配整条轨迹，[padding] 为四周留白（给浮层、面板让位）。
  Future<void> fitTrack(
    WalkTrack track, {
    EdgeInsets padding = const EdgeInsets.all(48),
  });

  /// 回放时镜头跟随当前位置。默认不跟随。
  Future<void> followCursor(bool follow);

  /// 释放资源。
  void dispose() {}
}

/// 把轨迹点转成着色用的 0~1 比例，供适配层给每一段取色。
/// 与设计规范一致：慢→快 / 低→高，范围取本次记录的最小/最大值。
List<double> walkColorFractions(WalkTrack track, WalkTrackColoring coloring) {
  if (coloring == WalkTrackColoring.none) return const [];
  final kind = coloring == WalkTrackColoring.speed
      ? WalkMetricKind.speed
      : WalkMetricKind.elevation;
  final r = track.rangeOf(kind);
  if (r == null || r.max - r.min < 1e-6) {
    return List<double>.filled(track.length, 0.5);
  }
  return [
    for (final p in track.points)
      ((kind.of(p) ?? r.min) - r.min) / (r.max - r.min),
  ];
}

/// 渐变取色：[stops] 为 2 个以上的颜色（见 WalkPalette.speedRamp / elevationRamp）。
Color walkSampleRamp(List<Color> stops, double t) {
  if (stops.isEmpty) return const Color(0xFF000000);
  if (stops.length == 1) return stops.first;
  final x = t.clamp(0.0, 1.0) * (stops.length - 1);
  final i = x.floor().clamp(0, stops.length - 2);
  return Color.lerp(stops[i], stops[i + 1], x - i)!;
}

/// ------------------------------------------------------------------
/// 接入某个地图库时，实现一个子类（示例骨架，不可直接编译，仅示意）：
///
/// class MapLibreAdapter extends WalkMapAdapter {
///   MaplibreMapController? _c;
///   @override Widget buildMap(BuildContext context) => MaplibreMap(
///     onMapCreated: (c) => _c = c,
///     styleString: '...自定义样式（见设计规范 map.* 颜色）...',
///     initialCameraPosition: ...,
///   );
///   @override Future<void> setTrack(track, {coloring, stops}) async {
///     // 1) 按暂停点切成多段 LineString
///     // 2) 每段一个 GeoJSON source，line-gradient 或逐段 addLine，颜色用 walkSampleRamp
///   }
///   @override Future<void> setCursor(point) async { /* 更新一个 circle 的位置 */ }
///   ...
/// }
/// ------------------------------------------------------------------
