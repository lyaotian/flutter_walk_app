import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_walk_app/location/walk_gps_tracker.dart';

void main() {
  group('WalkGpsTracker', () {
    late WalkGpsTracker tracker;

    setUp(() => tracker = WalkGpsTracker());
    tearDown(() => tracker.dispose());

    test('accumulates distance from accurate GPS fixes', () {
      final start = DateTime.utc(2026, 12, 17, 10);
      tracker.processPosition(_position(35, 139, start));
      tracker.processPosition(
        _position(35, 139.0001, start.add(const Duration(seconds: 5))),
      );

      expect(tracker.routeSegments, hasLength(1));
      expect(tracker.routeSegments.single, hasLength(2));
      expect(tracker.distanceMeters, inInclusiveRange(8, 10));
      expect(tracker.movingDurationSeconds, 5);
      expect(tracker.maxSpeedKmh, inInclusiveRange(5.7, 7.3));
    });

    test('filters inaccurate fixes without adding them to the route', () {
      final start = DateTime.utc(2026, 12, 17, 10);
      tracker.processPosition(_position(35, 139, start, accuracy: 31));
      tracker.processPosition(
        _position(35, 139.0001, start.add(const Duration(seconds: 5))),
      );

      expect(tracker.accuracyMeters, 5);
      expect(tracker.routeSegments.single, hasLength(1));
      expect(tracker.distanceMeters, 0);
    });

    test('starts a disconnected segment after pausing', () {
      final start = DateTime.utc(2026, 12, 17, 10);
      tracker.processPosition(_position(35, 139, start));
      tracker.beginSegment();
      tracker.processPosition(
        _position(35.001, 139, start.add(const Duration(minutes: 2))),
      );

      expect(tracker.routeSegments, hasLength(2));
      expect(tracker.routeSegments[0], hasLength(1));
      expect(tracker.routeSegments[1], hasLength(1));
      expect(tracker.distanceMeters, 0);
    });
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
