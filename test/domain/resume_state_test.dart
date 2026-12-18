import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/recovery.dart';

import '../data/test_support.dart';

TrackPointData copyOf(TrackPointData p, {bool? filtered, bool? segmentBreak}) =>
    TrackPointData(
      timestamp: p.timestamp,
      latitude: p.latitude,
      longitude: p.longitude,
      altitudeM: p.altitudeM,
      horizontalAccuracyM: p.horizontalAccuracyM,
      speedMps: p.speedMps,
      isFiltered: filtered ?? p.isFiltered,
      segmentBreak: segmentBreak ?? p.segmentBreak,
    );

void main() {
  final t0 = tokyoTime(2026, 12, 15, 18, 12);

  test('没有点：全是 0，没有轨迹，最后一个点的时间是 null', () {
    final s = buildResumeState(const []);

    expect(s.distanceM, 0);
    expect(s.movingSeconds, 0);
    expect(s.totalSeconds, 0);
    expect(s.maxSpeedKmh, 0);
    expect(s.segments, isEmpty);
    expect(s.acceptedPoints, isEmpty);
    expect(s.lastPointTime, isNull);
  });

  test('一直走：距离、时长、最高速度，一整段轨迹', () {
    final s = buildResumeState(makePoints(t0, count: 60));

    expect(s.distanceM, closeTo(82.7, 1.0));
    expect(s.movingSeconds, 59);
    expect(s.totalSeconds, 59);
    expect(s.maxSpeedKmh, closeTo(5.04, 0.1));
    expect(s.segments, hasLength(1));
    expect(s.segments.single, hasLength(60));
    expect(s.lastPointTime, t0.add(const Duration(seconds: 59)));
  });

  test('只有一个点：有轨迹，没有距离和时长', () {
    final s = buildResumeState(makePoints(t0, count: 1));

    expect(s.segments.single, hasLength(1));
    expect(s.distanceM, 0);
    expect(s.totalSeconds, 0);
  });

  group('暂停断点', () {
    final first = makePoints(t0, count: 30);
    final second = makePoints(t0.add(const Duration(minutes: 10)), count: 30);

    test('断点之后另起一段：不连线、不累计，空白的 10 分钟不算时长', () {
      final points = [
        ...first.take(29),
        copyOf(first.last, segmentBreak: true),
        ...second,
      ];

      final s = buildResumeState(points);

      expect(s.segments, hasLength(2));
      expect(s.segments[0], hasLength(30));
      expect(s.segments[1], hasLength(30));
      expect(s.distanceM, closeTo(2 * 29 * 1.4, 1.0));
      expect(s.movingSeconds, 58);
      expect(s.totalSeconds, 58);
      expect(s.acceptedPoints, hasLength(60));
    });

    test('断点标在被过滤的点上也照样断开（暂停时最后一个点可能正好被过滤）', () {
      // 0..9 有效；10 被过滤并带断点；11..20 有效
      final line = makePoints(t0, count: 21);
      final points = [
        for (var i = 0; i < line.length; i++)
          i == 10
              ? copyOf(line[i], filtered: true, segmentBreak: true)
              : line[i],
      ];

      final s = buildResumeState(points);

      expect(s.segments, hasLength(2));
      expect(s.segments[0], hasLength(10));
      expect(s.segments[1], hasLength(10));
      // 9→11 之间不连线：两段各 9 个间隔
      expect(s.distanceM, closeTo(18 * 1.4, 0.6));
      expect(s.movingSeconds, 18);
      expect(s.totalSeconds, 19);
    });

    test('最后一个点就带断点（已暂停）：不会多出空的一段', () {
      final points = [
        ...first.take(29),
        copyOf(first.last, segmentBreak: true),
      ];

      final s = buildResumeState(points);

      expect(s.segments, hasLength(1));
      expect(s.segments.single, hasLength(30));
    });
  });

  group('被过滤的点', () {
    test('夹在中间：不进轨迹，但不影响距离，总时长照算', () {
      final s = buildResumeState(makePoints(t0, count: 60, filterEvery: true));

      expect(s.segments.single, hasLength(54));
      expect(s.distanceM, closeTo(82.7, 1.0));
      expect(s.totalSeconds, 59);
    });

    test('站着不动（后半段全被过滤）：总时长比移动时长长', () {
      final line = makePoints(t0, count: 60);
      final points = [
        for (var i = 0; i < line.length; i++)
          i >= 30 ? copyOf(line[i], filtered: true) : line[i],
      ];

      final s = buildResumeState(points);

      expect(s.movingSeconds, 29);
      expect(s.totalSeconds, 59);
      expect(s.distanceM, closeTo(29 * 1.4, 1.0));
      expect(s.lastPointTime, t0.add(const Duration(seconds: 59)));
    });
  });

  test('相邻有效点速度超过 25 km/h：当作漂移，不累计距离和时长', () {
    final points = [
      TrackPointData(timestamp: t0, latitude: 35.670, longitude: 139.704),
      TrackPointData(
        timestamp: t0.add(const Duration(seconds: 1)),
        latitude: 35.680,
        longitude: 139.704,
      ),
    ];

    final s = buildResumeState(points);

    expect(s.distanceM, 0);
    expect(s.movingSeconds, 0);
    expect(s.totalSeconds, 1);
    expect(s.maxSpeedKmh, 0);
  });

  test('总时长不会小于移动时长', () {
    // 时间戳相同的点：dt <= 0，不累计；这里只确认不出现负数或总时长 < 移动时长
    final s = buildResumeState(makePoints(t0, count: 5));

    expect(s.totalSeconds, greaterThanOrEqualTo(s.movingSeconds));
  });
}
