import 'dart:math' as math;

import 'package:flutter/foundation.dart';

/// 一个轨迹采样点（对应 TrackPoint + SensorSample 合并后的展示用数据）。
/// 这是 UI 层的只读结构；从数据库读出后由调用方转换。
@immutable
class WalkTrackPoint {
  const WalkTrackPoint({
    required this.lat,
    required this.lng,
    required this.elapsed,
    required this.distanceKm,
    this.speedKmh,
    this.altitudeM,
    this.noiseDb,
    this.cadenceSpm,
    this.paused = false,
  });

  final double lat;
  final double lng;

  /// 从开始记录起的时长（不含暂停）
  final Duration elapsed;

  /// 累计距离
  final double distanceKm;
  final double? speedKmh;
  final double? altitudeM;
  final double? noiseDb;
  final double? cadenceSpm;

  /// true = 该点之后轨迹断开（暂停恢复处不连线）
  final bool paused;
}

/// 可在曲线上查看的指标。
enum WalkMetricKind { speed, elevation, noise, cadence }

extension WalkMetricKindX on WalkMetricKind {
  String get label => switch (this) {
    WalkMetricKind.speed => '速度',
    WalkMetricKind.elevation => '海拔',
    WalkMetricKind.noise => '噪音',
    WalkMetricKind.cadence => '步频',
  };

  String get unit => switch (this) {
    WalkMetricKind.speed => 'km/h',
    WalkMetricKind.elevation => 'm',
    WalkMetricKind.noise => 'dB',
    WalkMetricKind.cadence => 'spm',
  };

  int get decimals => this == WalkMetricKind.speed ? 1 : 0;

  /// 该指标的值，可能为空（例如没开噪音采集）
  double? of(WalkTrackPoint p) => switch (this) {
    WalkMetricKind.speed => p.speedKmh,
    WalkMetricKind.elevation => p.altitudeM,
    WalkMetricKind.noise => p.noiseDb,
    WalkMetricKind.cadence => p.cadenceSpm,
  };

  /// 曲线下方的口径说明
  String? get note => switch (this) {
    WalkMetricKind.noise => '手机麦克风未经专业校准，数值仅供参考；只存分贝值，不录音。',
    WalkMetricKind.elevation => 'GPS 海拔，误差比较大，仅供参考；接入气压计后会更准。',
    _ => null,
  };
}

/// 一次记录的轨迹数据。
///
/// 长记录（1 小时约 3600 点以上）建议先调用 [downsample]，再传给曲线。
@immutable
class WalkTrack {
  const WalkTrack(this.points);

  final List<WalkTrackPoint> points;

  bool get isEmpty => points.isEmpty;
  int get length => points.length;
  double get totalKm => points.isEmpty ? 0 : points.last.distanceKm;
  Duration get totalElapsed =>
      points.isEmpty ? Duration.zero : points.last.elapsed;

  bool hasMetric(WalkMetricKind k) => points.any((p) => k.of(p) != null);

  /// 距离（km）→ 最近点的下标（二分）
  int indexAtDistance(double km) {
    if (points.isEmpty) return 0;
    var lo = 0, hi = points.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (points[mid].distanceKm < km) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    if (lo > 0 &&
        (points[lo].distanceKm - km) > (km - points[lo - 1].distanceKm)) {
      lo--;
    }
    return lo;
  }

  /// 时间 → 最近点的下标（二分）
  int indexAtTime(Duration t) {
    if (points.isEmpty) return 0;
    var lo = 0, hi = points.length - 1;
    while (lo < hi) {
      final mid = (lo + hi) >> 1;
      if (points[mid].elapsed < t) {
        lo = mid + 1;
      } else {
        hi = mid;
      }
    }
    if (lo > 0 && (points[lo].elapsed - t) > (t - points[lo - 1].elapsed)) lo--;
    return lo;
  }

  /// 某指标的范围（忽略空值）。全空返回 null。
  ({double min, double max})? rangeOf(WalkMetricKind k) {
    double? mn, mx;
    for (final p in points) {
      final v = k.of(p);
      if (v == null) continue;
      mn = mn == null ? v : math.min(mn, v);
      mx = mx == null ? v : math.max(mx, v);
    }
    return mn == null ? null : (min: mn, max: mx!);
  }

  /// 等间隔抽稀到不超过 [maxPoints] 个点，保留首尾和暂停断点。
  /// 抽稀只用于曲线展示；导出、统计仍使用原始点。
  WalkTrack downsample(int maxPoints) {
    if (points.length <= maxPoints || maxPoints < 3) return this;
    final step = (points.length - 1) / (maxPoints - 1);
    final out = <WalkTrackPoint>[];
    var last = -1;
    for (var i = 0; i < maxPoints; i++) {
      final idx = (i * step).round().clamp(0, points.length - 1);
      if (idx == last) continue;
      // 区间内若有暂停断点，保留，避免断开的轨迹被抽稀后连起来
      if (last >= 0) {
        for (var j = last + 1; j < idx; j++) {
          if (points[j].paused) out.add(points[j]);
        }
      }
      out.add(points[idx]);
      last = idx;
    }
    return WalkTrack(out);
  }
}
