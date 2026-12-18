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

    group('被过滤的点', () {
      TrackPointData mark(
        TrackPointData p, {
        bool filtered = false,
        bool segmentBreak = false,
      }) => TrackPointData(
        timestamp: p.timestamp,
        latitude: p.latitude,
        longitude: p.longitude,
        altitudeM: p.altitudeM,
        horizontalAccuracyM: p.horizontalAccuracyM,
        speedMps: p.speedMps,
        isFiltered: filtered,
        segmentBreak: segmentBreak,
      );

      test('暂停断点落在被过滤的点上：照样断开，不把暂停前后连起来', () {
        final start = tokyoTime(2026, 12, 15, 18);
        final first = makePoints(start, count: 30);
        // 暂停 10 分钟后，在 300 米外继续（慢慢走过去的，不会被当成漂移）
        final second = [
          for (final p in makePoints(
            start.add(const Duration(minutes: 10)),
            count: 30,
          ))
            TrackPointData(
              timestamp: p.timestamp,
              latitude: p.latitude + 300 / 111195,
              longitude: p.longitude,
              altitudeM: p.altitudeM,
            ),
        ];
        final points = [
          ...first.sublist(0, 29),
          mark(first[29], filtered: true, segmentBreak: true),
          ...second,
        ];

        final s = summarizeStoredPoints(points, weightKg: 68);

        // 第一段 0..28 共 28 步，第二段 29 步；暂停的 10 分钟和 300 米都不算
        expect(s.distanceM, closeTo((28 + 29) * 1.4, 1.0));
        expect(s.movingDurationS, 57);
      });

      test('对比：断点被丢掉（只传有效点）时，会把暂停前后连起来', () {
        // 这是修复前的行为，留作说明：恢复时一定要把被过滤的点一起传进来
        final start = tokyoTime(2026, 12, 15, 18);
        final first = makePoints(start, count: 30);
        final second = [
          for (final p in makePoints(
            start.add(const Duration(minutes: 10)),
            count: 30,
          ))
            TrackPointData(
              timestamp: p.timestamp,
              latitude: p.latitude + 300 / 111195,
              longitude: p.longitude,
            ),
        ];
        final withBreak = [
          ...first.sublist(0, 29),
          mark(first[29], filtered: true, segmentBreak: true),
          ...second,
        ];
        final acceptedOnly = withBreak.where((p) => !p.isFiltered).toList();

        final fixed = summarizeStoredPoints(withBreak, weightKg: 68);
        final joined = summarizeStoredPoints(acceptedOnly, weightKg: 68);

        // 暂停处相隔约 261 米
        expect(joined.distanceM, greaterThan(fixed.distanceM + 200));
        expect(
          joined.movingDurationS,
          greaterThan(fixed.movingDurationS + 500),
        );
      });

      test('夹在中间的被过滤点：跳过，前后的有效点照常相连', () {
        final start = tokyoTime(2026, 12, 15, 18);
        final all = makePoints(start, count: 60, filterEvery: true);

        final s = summarizeStoredPoints(all, weightKg: 68);

        // 和全是有效点时一样：被过滤的点在直线上，跳过它不影响距离
        expect(s.distanceM, closeTo(82.7, 1.0));
        expect(s.movingDurationS, 59);
      });

      test('被过滤点的海拔不算爬升', () {
        final start = tokyoTime(2026, 12, 15, 18);
        final line = makePoints(start, count: 3);
        final points = [
          line[0],
          TrackPointData(
            timestamp: line[1].timestamp,
            latitude: line[1].latitude,
            longitude: line[1].longitude,
            altitudeM: 80,
            isFiltered: true,
          ),
          line[2],
        ];

        final s = summarizeStoredPoints(points, weightKg: 68);

        expect(s.elevationGainM, 0);
        expect(s.elevationLossM, 0);
      });

      test('全都被过滤：距离和时长都是 0', () {
        final start = tokyoTime(2026, 12, 15, 18);
        final points = [
          for (final p in makePoints(start, count: 10)) mark(p, filtered: true),
        ];

        final s = summarizeStoredPoints(points, weightKg: 68);

        expect(s.distanceM, 0);
        expect(s.movingDurationS, 0);
      });
    });
  });
}
