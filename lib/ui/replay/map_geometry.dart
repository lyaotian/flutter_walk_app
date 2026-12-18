import 'dart:math' as math;

import 'package:flutter/widgets.dart' show EdgeInsets, Size;

import 'track_data.dart';

/// 不依赖任何地图库的经纬度点。
class WalkGeoPoint {
  const WalkGeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;
}

/// 一段颜色相同的连续折线。
class WalkTrackRun {
  const WalkTrackRun({required this.level, required this.points});

  /// 颜色档位，0 ~ levels-1
  final int level;
  final List<WalkGeoPoint> points;
}

/// 按暂停断点把轨迹切成连续的几段。只有一个点的段画不出线，直接丢掉。
List<List<WalkGeoPoint>> splitTrackSegments(WalkTrack track) {
  final segments = <List<WalkGeoPoint>>[];
  var current = <WalkGeoPoint>[];
  for (final p in track.points) {
    current.add(WalkGeoPoint(p.lat, p.lng));
    if (p.paused) {
      if (current.length >= 2) segments.add(current);
      current = <WalkGeoPoint>[];
    }
  }
  if (current.length >= 2) segments.add(current);
  return segments;
}

/// 把轨迹切成「同一颜色档位的连续折线」，用来按速度 / 海拔着色。
///
/// 地图库一般只能给整条线设一个颜色。逐个线段画会有上千条线，太慢，
/// 所以把颜色量化成 [levels] 档，相邻同档的线段合并成一条。
/// [fractions] 是每个点的 0~1 比例（见 walkColorFractions），为空则全部同色。
/// 一条线段的颜色取它终点的比例。暂停断点处不连线。
List<WalkTrackRun> buildTrackRuns(
  WalkTrack track, {
  List<double> fractions = const [],
  int levels = 12,
}) {
  final pts = track.points;
  final coloured = fractions.length == pts.length;
  int levelOf(int i) {
    if (!coloured) return 0;
    final f = fractions[i].isFinite ? fractions[i].clamp(0.0, 1.0) : 0.5;
    return (f * (levels - 1)).round();
  }

  final runs = <WalkTrackRun>[];
  int? runLevel;
  List<WalkGeoPoint>? runPoints;
  for (var i = 1; i < pts.length; i++) {
    if (pts[i - 1].paused) {
      runLevel = null;
      runPoints = null;
      continue;
    }
    final level = levelOf(i);
    if (runPoints == null || runLevel != level) {
      runLevel = level;
      runPoints = <WalkGeoPoint>[WalkGeoPoint(pts[i - 1].lat, pts[i - 1].lng)];
      runs.add(WalkTrackRun(level: level, points: runPoints));
    }
    runPoints.add(WalkGeoPoint(pts[i].lat, pts[i].lng));
  }
  return runs;
}

/// 镜头位置：中心和缩放级别。
class WalkCameraFit {
  const WalkCameraFit({
    required this.lat,
    required this.lng,
    required this.zoom,
  });

  final double lat;
  final double lng;
  final double zoom;
}

double _mercatorY(double latDeg) {
  final lat = latDeg * math.pi / 180;
  return math.log(math.tan(math.pi / 4 + lat / 2));
}

double _log2(double x) => math.log(x) / math.ln2;

/// 算出能把整条轨迹放进 [viewport]（扣掉 [padding]）的镜头位置。
///
/// 自己算而不是用地图库的「适配边界」接口：这样只依赖最基本的「移动到某个中心点和缩放」，
/// 换地图库时不用再核对那个接口。
/// 墨卡托投影下，缩放 z 时整个世界是 512 × 2^z 像素宽（MapLibre 的瓦片是 512 像素）。
/// 只有一个点，或所有点重合时用 [singlePointZoom]。
WalkCameraFit? fitCamera(
  WalkTrack track, {
  required Size viewport,
  EdgeInsets padding = const EdgeInsets.all(48),
  double minZoom = 3,
  double maxZoom = 18,
  double singlePointZoom = 16,
}) {
  if (track.isEmpty) return null;
  var minLat = 90.0, maxLat = -90.0, minLng = 180.0, maxLng = -180.0;
  for (final p in track.points) {
    if (p.lat < minLat) minLat = p.lat;
    if (p.lat > maxLat) maxLat = p.lat;
    if (p.lng < minLng) minLng = p.lng;
    if (p.lng > maxLng) maxLng = p.lng;
  }
  final yMin = _mercatorY(minLat);
  final yMax = _mercatorY(maxLat);
  final centerLng = (minLng + maxLng) / 2;
  final centerY = (yMin + yMax) / 2;
  final centerLat =
      (2 * math.atan(math.exp(centerY)) - math.pi / 2) * 180 / math.pi;

  final lngFraction = (maxLng - minLng) / 360;
  final latFraction = (yMax - yMin) / (2 * math.pi);
  if (lngFraction <= 1e-9 && latFraction <= 1e-9) {
    return WalkCameraFit(lat: centerLat, lng: centerLng, zoom: singlePointZoom);
  }

  var w = viewport.width - padding.horizontal;
  var h = viewport.height - padding.vertical;
  // 留白比地图还大时退回不留白，免得算出负数
  if (w <= 1) w = viewport.width;
  if (h <= 1) h = viewport.height;

  // 按范围算出的缩放再减 0.1 级，给取整误差留一点余量；
  // 某个方向几乎没有跨度时直接用上限（不减），否则会得到 17.9 这样的数
  double zoomFor(double pixels, double fraction) =>
      fraction <= 1e-9 ? maxZoom : _log2(pixels / (512 * fraction)) - 0.1;

  final zoom = math
      .min(zoomFor(w, lngFraction), zoomFor(h, latFraction))
      .clamp(minZoom, maxZoom);
  return WalkCameraFit(lat: centerLat, lng: centerLng, zoom: zoom.toDouble());
}
