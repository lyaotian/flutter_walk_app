import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/walk_gps_tracker.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  late WalkGpsTracker tracker;

  setUp(() => tracker = WalkGpsTracker());
  tearDown(() => tracker.dispose());

  test('onPosition 对被接受和被过滤的点分别回调', () {
    final calls = <bool>[];
    tracker.onPosition = (p, accepted) => calls.add(accepted);
    final start = DateTime.utc(2026, 12, 17, 10);

    tracker.processPosition(_position(35, 139, start)); // 第一个点
    tracker.processPosition(
      _position(35, 139.0001, start.add(const Duration(seconds: 5))),
    ); // 约 9 m
    tracker.processPosition(
      _position(
        35,
        139.0002,
        start.add(const Duration(seconds: 6)),
        accuracy: 40,
      ),
    ); // 精度太差
    tracker.processPosition(
      _position(35, 139.00010001, start.add(const Duration(seconds: 7))),
    ); // 原地抖动，不足 2 m

    expect(calls, [true, true, false, false]);
  });

  test('漂移（速度超过 25 km/h）的点回调 false，且不计入距离', () {
    final calls = <bool>[];
    tracker.onPosition = (p, accepted) => calls.add(accepted);
    final start = DateTime.utc(2026, 12, 17, 10);

    tracker.processPosition(_position(35, 139, start));
    tracker.processPosition(
      _position(35.01, 139, start.add(const Duration(seconds: 1))),
    ); // 1 秒跳 1 km

    expect(calls, [true, false]);
    expect(tracker.distanceMeters, 0);
  });

  test('每个点都回调一次，且回调的是原始 Position', () {
    final seen = <Position>[];
    tracker.onPosition = (p, accepted) => seen.add(p);
    final start = DateTime.utc(2026, 12, 17, 10);
    final p1 = _position(35, 139, start);
    final p2 = _position(35, 139.0001, start.add(const Duration(seconds: 5)));

    tracker
      ..processPosition(p1)
      ..processPosition(p2);

    expect(seen, [p1, p2]);
  });

  test('没有设置回调时不报错', () {
    tracker.processPosition(_position(35, 139, DateTime.utc(2026, 12, 17, 10)));
  });
}

Position _position(
  double latitude,
  double longitude,
  DateTime timestamp, {
  double accuracy = 5,
}) => Position(
  latitude: latitude,
  longitude: longitude,
  timestamp: timestamp,
  accuracy: accuracy,
  altitude: 12,
  altitudeAccuracy: 1,
  heading: 90,
  headingAccuracy: 2,
  speed: 1,
  speedAccuracy: 1,
);
