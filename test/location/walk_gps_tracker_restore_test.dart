import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/walk_gps_tracker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

Position _position(double lat, double lng, DateTime t, {double accuracy = 5}) =>
    Position(
      latitude: lat,
      longitude: lng,
      timestamp: t,
      accuracy: accuracy,
      altitude: 12,
      altitudeAccuracy: 1,
      heading: 90,
      headingAccuracy: 2,
      speed: 1,
      speedAccuracy: 1,
    );

void main() {
  late WalkGpsTracker tracker;
  final t0 = DateTime.utc(2026, 12, 18, 1);

  setUp(() => tracker = WalkGpsTracker());
  tearDown(() => tracker.dispose());

  void restoreSample() => tracker.restore(
    distanceMeters: 1234.5,
    movingSeconds: 900,
    maxSpeedKmh: 7.5,
    segments: [
      [const LatLng(35, 139), const LatLng(35.001, 139)],
      [const LatLng(35.002, 139)],
    ],
  );

  test('把距离、时长、最高速度和轨迹灌回去', () {
    restoreSample();

    expect(tracker.distanceMeters, 1234.5);
    expect(tracker.movingDurationSeconds, 900);
    expect(tracker.maxSpeedKmh, 7.5);
    expect(tracker.routeSegments, hasLength(2));
    expect(tracker.routeSegments[0], hasLength(2));
    expect(tracker.routeSegments[1], hasLength(1));
  });

  test('空的轨迹段被丢掉', () {
    tracker.restore(
      distanceMeters: 0,
      movingSeconds: 0,
      maxSpeedKmh: 0,
      segments: [
        [],
        [const LatLng(35, 139)],
        [],
      ],
    );

    expect(tracker.routeSegments, hasLength(1));
  });

  test('不是数字、负数的数值按 0 处理', () {
    tracker.restore(
      distanceMeters: double.nan,
      movingSeconds: -5,
      maxSpeedKmh: double.infinity,
      segments: const [],
    );

    expect(tracker.distanceMeters, 0);
    expect(tracker.movingDurationSeconds, 0);
    expect(tracker.maxSpeedKmh, 0);
  });

  test('传进去的列表之后再改，不影响跟踪器里的轨迹', () {
    final segment = [const LatLng(35, 139)];
    tracker.restore(
      distanceMeters: 0,
      movingSeconds: 0,
      maxSpeedKmh: 0,
      segments: [segment],
    );

    segment.add(const LatLng(36, 139));

    expect(tracker.routeSegments.single, hasLength(1));
  });

  test('覆盖之前的状态：当前位置、速度、精度都清掉', () {
    tracker.processPosition(_position(35, 139, t0));
    tracker.processPosition(
      _position(35, 139.0001, t0.add(const Duration(seconds: 5))),
    );
    expect(tracker.currentPosition, isNotNull);

    restoreSample();

    expect(tracker.currentPosition, isNull);
    expect(tracker.speedKmh, 0);
    expect(tracker.accuracyMeters, 0);
    expect(tracker.headingDegrees, isNull);
  });

  test('通知监听者，并让轨迹版本号变化（地图据此重画）', () {
    var notified = 0;
    tracker.addListener(() => notified++);
    final before = tracker.revision;

    restoreSample();

    expect(notified, 1);
    expect(tracker.revision, greaterThan(before));
  });

  test('接着记：新的第一个有效点另起一段，不和恢复前的最后一个点连起来', () {
    restoreSample();
    tracker.beginSegment(); // 真实流程里 start() 会做这一步

    // 远在 1 公里以外的新位置：如果和旧点连起来，会被当作漂移或者多算距离
    tracker.processPosition(_position(35.01, 139, t0));

    expect(tracker.distanceMeters, 1234.5);
    expect(tracker.routeSegments, hasLength(3));
    expect(tracker.routeSegments.last, hasLength(1));
  });

  test('接着记之后，距离在恢复的基础上累加', () {
    restoreSample();
    tracker.beginSegment();
    tracker.processPosition(_position(35.01, 139, t0));
    tracker.processPosition(
      _position(35.01, 139.0001, t0.add(const Duration(seconds: 5))),
    );

    expect(tracker.distanceMeters, inInclusiveRange(1234.5 + 8, 1234.5 + 10));
    expect(tracker.movingDurationSeconds, 905);
  });

  test('clear 之后再 restore：不会残留旧的轨迹', () async {
    restoreSample();
    await tracker.clear();

    tracker.restore(
      distanceMeters: 10,
      movingSeconds: 5,
      maxSpeedKmh: 1,
      segments: [
        [const LatLng(35, 139)],
      ],
    );

    expect(tracker.routeSegments, hasLength(1));
    expect(tracker.distanceMeters, 10);
  });
}
