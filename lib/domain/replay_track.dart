/// 把数据库里存的轨迹点，整理成回放用的 [WalkTrack]。纯 Dart，方便测试。
library;

import '../data/models.dart';
import '../ui/replay/track_data.dart';
import 'track_math.dart';

/// 相邻两点速度超过 25 km/h 视为漂移（与实时记录、崩溃恢复的规则一致）。
const double _maxSpeedMps = 25 / 3.6;

/// 曲线和地图最多使用的点数。1 小时的记录约 3600 点，抽稀到这个数量足够平滑。
const int kReplayMaxPoints = 1500;

/// 对一列可空数值做居中滑动平均。空值不参与平均，本来就是空的位置仍然是空。
List<double?> movingAverage(List<double?> values, int window) {
  if (window <= 1) return List<double?>.of(values);
  final half = window ~/ 2;
  return [
    for (var i = 0; i < values.length; i++)
      if (values[i] == null)
        null
      else
        () {
          var sum = 0.0;
          var n = 0;
          final lo = i - half < 0 ? 0 : i - half;
          final hi = i + half >= values.length ? values.length - 1 : i + half;
          for (var j = lo; j <= hi; j++) {
            final v = values[j];
            if (v != null) {
              sum += v;
              n++;
            }
          }
          return sum / n;
        }(),
  ];
}

/// 由已落库的轨迹点生成回放轨迹。
///
/// - 被标记为已过滤的点、坐标非法的点、时间不前进的点都丢掉；
/// - 相邻两点速度超过 25 km/h 的点视为漂移，丢掉；
/// - 暂停断点之后的第一个点不连线：距离和时长都不累加，
///   所以暂停的这段时间不会出现在回放的进度条上；
/// - 速度优先用定位自带的速度，没有时用相邻点距离 / 时间；海拔来自 GPS；
///   两者都做 5 点滑动平均，去掉毛刺；
/// - 超过 [maxPoints] 个点时抽稀，保留首尾和暂停断点。
WalkTrack buildReplayTrack(
  List<TrackPointData> stored, {
  int maxPoints = kReplayMaxPoints,
  int smoothWindow = 5,
}) {
  final kept = <TrackPointData>[];
  final distanceM = <double>[];
  final elapsedMs = <int>[];
  final speedKmh = <double?>[];
  final altitude = <double?>[];

  var totalM = 0.0;
  var totalMs = 0;
  TrackPointData? prev;

  double? gpsSpeed(TrackPointData p) {
    final v = p.speedMps;
    return v != null && v.isFinite && v >= 0 ? v * 3.6 : null;
  }

  void add(TrackPointData p, double? speed) {
    kept.add(p);
    distanceM.add(totalM);
    elapsedMs.add(totalMs);
    speedKmh.add(speed);
    final a = p.altitudeM;
    altitude.add(a != null && a.isFinite ? a : null);
  }

  for (final p in stored) {
    if (p.isFiltered) continue;
    final lat = p.latitude;
    final lng = p.longitude;
    if (!lat.isFinite || !lng.isFinite || lat.abs() > 90 || lng.abs() > 180) {
      continue;
    }
    final last = prev;
    if (last == null) {
      add(p, gpsSpeed(p));
      prev = p;
      continue;
    }
    final dtMs = p.timestamp.difference(last.timestamp).inMilliseconds;
    if (dtMs <= 0) continue;
    if (last.segmentBreak) {
      // 暂停之后的新一段：不连线，距离和时长都不累加
      add(p, gpsSpeed(p));
      prev = p;
      continue;
    }
    final d = haversineM(last.latitude, last.longitude, lat, lng);
    final v = d / (dtMs / 1000);
    if (v > _maxSpeedMps) continue; // 漂移
    totalM += d;
    totalMs += dtMs;
    add(p, gpsSpeed(p) ?? v * 3.6);
    prev = p;
  }

  if (kept.isEmpty) return const WalkTrack([]);

  // 第一个点常常没有速度（定位刚起来），借用后面最近的一个
  final firstKnown = speedKmh.indexWhere((s) => s != null);
  if (firstKnown > 0) {
    for (var i = 0; i < firstKnown; i++) {
      speedKmh[i] = speedKmh[firstKnown];
    }
  }
  final smoothSpeed = movingAverage(speedKmh, smoothWindow);
  final smoothAltitude = movingAverage(altitude, smoothWindow);

  final points = <WalkTrackPoint>[
    for (var i = 0; i < kept.length; i++)
      WalkTrackPoint(
        lat: kept[i].latitude,
        lng: kept[i].longitude,
        elapsed: Duration(milliseconds: elapsedMs[i]),
        distanceKm: distanceM[i] / 1000,
        speedKmh: smoothSpeed[i],
        altitudeM: smoothAltitude[i],
        paused: kept[i].segmentBreak,
      ),
  ];
  return WalkTrack(points).downsample(maxPoints);
}

/// 每个指标曲线上方的标题。标题写结论，没有数据的指标不给标题。
Map<WalkMetricKind, String> replayCurveTitles(WalkTrack track) {
  final titles = <WalkMetricKind, String>{};
  final speed = track.rangeOf(WalkMetricKind.speed);
  if (speed != null && track.totalElapsed.inSeconds > 0) {
    final avg = track.totalKm / (track.totalElapsed.inMilliseconds / 3600000);
    titles[WalkMetricKind.speed] =
        '最高 ${speed.max.toStringAsFixed(1)} km/h，平均 ${avg.toStringAsFixed(1)} km/h';
  }
  final elevation = track.rangeOf(WalkMetricKind.elevation);
  if (elevation != null) {
    titles[WalkMetricKind.elevation] =
        '海拔 ${elevation.min.round()}–${elevation.max.round()} m，相差 ${(elevation.max - elevation.min).round()} m';
  }
  return titles;
}
