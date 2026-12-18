import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/track_math.dart';

import '../data/test_support.dart';

TrackPointData breakAt(TrackPointData p) => TrackPointData(
  timestamp: p.timestamp,
  latitude: p.latitude,
  longitude: p.longitude,
  segmentBreak: true,
);

void main() {
  group('haversineM', () {
    test('同一点距离为 0', () {
      expect(haversineM(35.67, 139.704, 35.67, 139.704), 0);
    });

    test('纬度差 0.001 度约 111 米', () {
      expect(haversineM(35.670, 139.704, 35.671, 139.704), closeTo(111.2, 0.5));
    });

    test('对称', () {
      final a = haversineM(35.67, 139.70, 35.68, 139.71);
      final b = haversineM(35.68, 139.71, 35.67, 139.70);
      expect(a, closeTo(b, 1e-9));
    });
  });

  group('ElevationAccumulator', () {
    test('小于阈值的起伏不累计', () {
      final e = ElevationAccumulator();
      for (final a in [30.0, 31.0, 30.5, 31.5, 29.5]) {
        e.add(a);
      }
      expect(e.gain, 0);
      expect(e.loss, 0);
    });

    test('超过 3 米才计入，并以新高度为基准', () {
      final e = ElevationAccumulator();
      for (final a in [30.0, 31.0, 34.0, 31.0, 27.0]) {
        e.add(a);
      }
      expect(e.gain, 4);
      expect(e.loss, 7);
    });

    test('reset 清零', () {
      final e = ElevationAccumulator()
        ..add(0)
        ..add(10);
      e.reset();
      expect(e.gain, 0);
      e.add(100);
      e.add(50);
      expect(e.loss, 50);
    });
  });

  group('summarizeStoredPoints', () {
    test('没有点时全为 0', () {
      final s = summarizeStoredPoints(const [], weightKg: 68);
      expect(s.distanceM, 0);
      expect(s.totalDurationS, 0);
      expect(s.caloriesKcal, 0);
    });

    test('匀速直行：距离与时长', () {
      final start = tokyoTime(2026, 12, 15, 18);
      final s = summarizeStoredPoints(
        makePoints(start, count: 60),
        weightKg: 68,
      );
      expect(s.distanceM, closeTo(82.7, 1.0));
      expect(s.totalDurationS, 59);
      expect(s.movingDurationS, 59);
      expect(s.walkDistanceM, s.distanceM);
      expect(s.runDistanceM, 0);
      expect(s.activityType, ActivityType.walking);
    });

    test('暂停断点之后不连线，不累计断开的那一段', () {
      final start = tokyoTime(2026, 12, 15, 18);
      final first = makePoints(start, count: 30);
      final second = makePoints(
        start.add(const Duration(minutes: 10)),
        count: 30,
      );
      final points = [...first.sublist(0, 29), breakAt(first[29]), ...second];

      final s = summarizeStoredPoints(points, weightKg: 68);

      // 两段各 29 步，断开处不计
      expect(s.distanceM, closeTo(2 * 29 * 1.4025, 1.0));
      expect(s.totalDurationS, 58);
    });

    test('速度超过 25 km/h 的跳点视为漂移，跳过', () {
      final start = tokyoTime(2026, 12, 15, 18);
      final pts = [
        TrackPointData(timestamp: start, latitude: 35.670, longitude: 139.704),
        TrackPointData(
          timestamp: start.add(const Duration(seconds: 1)),
          latitude: 35.670 + 1.4 / 111195,
          longitude: 139.704,
        ),
        // 1 秒内跳了约 200 米
        TrackPointData(
          timestamp: start.add(const Duration(seconds: 2)),
          latitude: 35.670 + 200 / 111195,
          longitude: 139.704,
        ),
      ];

      final s = summarizeStoredPoints(pts, weightKg: 68);

      expect(s.distanceM, closeTo(1.4, 0.1));
    });

    test('时间戳相同或倒退的点不会除零', () {
      final start = tokyoTime(2026, 12, 15, 18);
      final pts = [
        TrackPointData(timestamp: start, latitude: 35.670, longitude: 139.704),
        TrackPointData(timestamp: start, latitude: 35.671, longitude: 139.704),
      ];
      final s = summarizeStoredPoints(pts, weightKg: 68);
      expect(s.distanceM, 0);
      expect(s.avgSpeedMps, 0);
    });

    test('卡路里按平均速度和体重估算', () {
      final start = tokyoTime(2026, 12, 15, 18);
      final s = summarizeStoredPoints(
        makePoints(start, count: 600),
        weightKg: 68,
      );
      // 5.05 km/h → MET 3.5；599 秒；68 kg
      expect(s.caloriesKcal, closeTo(3.5 * 68 * 599 / 3600, 0.5));
    });
  });
}
