import 'dart:math' as math;

import '../data/models.dart';
import '../data/repo/repositories.dart';
import 'calories.dart';

/// 两点间的球面距离（米），Haversine 公式。
double haversineM(double lat1, double lng1, double lat2, double lng2) {
  const earthRadius = 6371000.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final sLat = math.sin(dLat / 2);
  final sLng = math.sin(dLng / 2);
  final a =
      sLat * sLat + math.cos(rad(lat1)) * math.cos(rad(lat2)) * sLng * sLng;
  return 2 * earthRadius * math.asin(math.min(1.0, math.sqrt(a)));
}

/// 累计爬升 / 下降。变化超过 [threshold] 米才计入，避免抖动被累加（设计文档 4.6，3 米）。
/// 这里用的是 GPS 海拔（气压计还没接入），GPS 海拔本身噪声较大。
class ElevationAccumulator {
  ElevationAccumulator({this.threshold = 3});

  final double threshold;
  double? _ref;
  double gain = 0;
  double loss = 0;

  void add(double altitude) {
    final ref = _ref;
    if (ref == null) {
      _ref = altitude;
      return;
    }
    final d = altitude - ref;
    if (d >= threshold) {
      gain += d;
      _ref = altitude;
    } else if (d <= -threshold) {
      loss += -d;
      _ref = altitude;
    }
  }

  void reset() {
    _ref = null;
    gain = 0;
    loss = 0;
  }
}

/// 由已落库的轨迹点重新算出一次记录的汇总，用于崩溃恢复。
///
/// [points] 应包含被过滤的点（按时间升序）：暂停时数据库把断点打在「最后一个点」上，
/// 那个点可能正好是被过滤的。只传有效点会把这个断点一起丢掉，暂停前后的轨迹就被连起来了。
///
/// 规则与实时记录一致：
/// - 被过滤的点（isFiltered）不参与距离、时长和爬升，但它身上的暂停断点照样生效；
/// - 暂停断点（segmentBreak）之后不连线，不累计；
/// - 两点间速度超过 25 km/h 视为漂移，跳过；
/// - 恢复的记录没有秒表，时长取点间时间差之和，移动时长与总时长相同。
SessionSummary summarizeStoredPoints(
  List<TrackPointData> points, {
  required double weightKg,
}) {
  const maxSpeedMps = 25 / 3.6;
  var distance = 0.0;
  var seconds = 0.0;
  var maxMps = 0.0;
  final elevation = ElevationAccumulator();

  // 当前这一段里上一个有效点；遇到断点就清空，下一个有效点不和它连线
  TrackPointData? prev;
  for (final p in points) {
    if (!p.isFiltered) {
      final alt = p.altitudeM;
      if (alt != null && alt.isFinite) elevation.add(alt);
      final last = prev;
      if (last != null) {
        final dt =
            p.timestamp.difference(last.timestamp).inMilliseconds / 1000.0;
        if (dt > 0) {
          final d = haversineM(
            last.latitude,
            last.longitude,
            p.latitude,
            p.longitude,
          );
          final v = d / dt;
          if (v <= maxSpeedMps) {
            distance += d;
            seconds += dt;
            if (v > maxMps) maxMps = v;
          }
        }
      }
      prev = p;
    }
    if (p.segmentBreak) prev = null;
  }

  final secs = seconds.round();
  final avgMps = secs > 0 ? distance / secs : 0.0;
  return SessionSummary(
    movingDurationS: secs,
    totalDurationS: secs,
    distanceM: distance,
    avgSpeedMps: avgMps,
    maxSpeedMps: maxMps,
    elevationGainM: elevation.gain,
    elevationLossM: elevation.loss,
    caloriesKcal: estimateWalkingKcal(
      avgSpeedKmh: avgMps * 3.6,
      movingSeconds: secs,
      weightKg: weightKg,
    ),
    walkDurationS: secs,
    runDurationS: 0,
    walkDistanceM: distance,
    runDistanceM: 0,
    activityType: ActivityType.walking,
  );
}
