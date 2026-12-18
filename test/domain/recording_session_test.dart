import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/calories.dart';
import 'package:flutter_walk_app/domain/recording_session.dart';
import 'package:geolocator/geolocator.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

Position pos(
  double lat,
  double lng,
  DateTime t, {
  double accuracy = 5,
  double altitude = 30,
}) => Position(
  latitude: lat,
  longitude: lng,
  timestamp: t,
  accuracy: accuracy,
  altitude: altitude,
  altitudeAccuracy: 1,
  heading: 90,
  headingAccuracy: 2,
  speed: 1.4,
  speedAccuracy: 1,
);

void main() {
  late DbFixture db;
  late RecordingSession rec;
  final t0 = tokyoTime(2026, 12, 15, 18, 12);

  /// 沿纬度方向每秒前进 1.4 米
  Position step(int i, {double altitude = 30, double accuracy = 5}) => pos(
    35.670 + i * 1.4 / 111195,
    139.704,
    t0.add(Duration(seconds: i)),
    altitude: altitude,
    accuracy: accuracy,
  );

  setUp(() async {
    db = await createFixture();
    // 刷新间隔设很长，测试里只在需要时手动 flush
    rec = RecordingSession(
      sessions: db.sessions,
      profile: db.profile,
      flushInterval: const Duration(hours: 1),
      clock: () => t0,
    );
  });

  tearDown(() async {
    rec.dispose();
    await db.close();
  });

  group('开始', () {
    test('使用用户资料里的体重', () async {
      await db.profile.save(const UserProfileData(weightKg: 72));

      final id = await rec.start(timezone: tokyo);

      expect(rec.usedDefaultWeight, isFalse);
      expect((await db.sessions.getSession(id))!.userWeightKg, 72);
      expect(
        (await db.sessions.getSession(id))!.status,
        SessionStatus.recording,
      );
    });

    test('没有资料时用默认体重，并标记出来', () async {
      final id = await rec.start(timezone: tokyo);

      expect(rec.usedDefaultWeight, isTrue);
      expect(
        (await db.sessions.getSession(id))!.userWeightKg,
        kDefaultWeightKg,
      );
    });

    test('记录的时区与开始时间被保存', () async {
      final id = await rec.start(timezone: tokyo);

      final s = (await db.sessions.getSession(id))!;
      expect(s.timezone, tokyo);
      expect(s.startTime, t0);
    });

    test('已经在记录时再 start 抛出 StateError', () async {
      await rec.start(timezone: tokyo);

      await expectLater(rec.start(timezone: tokyo), throwsA(isA<StateError>()));
    });
  });

  group('定位点缓冲与写库', () {
    test('没开始记录时收到的点被忽略', () async {
      rec.onPosition(step(0), true);

      expect(rec.pendingPoints, 0);
    });

    test('点先进缓冲，flush 后才落库', () async {
      final id = await rec.start(timezone: tokyo);
      for (var i = 0; i < 10; i++) {
        rec.onPosition(step(i), true);
      }

      expect(rec.pendingPoints, 10);
      expect(await db.sessions.getTrackPoints(id), isEmpty);

      await rec.flush();

      expect(rec.pendingPoints, 0);
      expect(await db.sessions.getTrackPoints(id), hasLength(10));
    });

    test('被过滤的点也保存，但标记为已过滤', () async {
      final id = await rec.start(timezone: tokyo);
      rec.onPosition(step(0), true);
      rec.onPosition(step(1, accuracy: 40), false);
      rec.onPosition(step(2), true);
      await rec.flush();

      expect(await db.sessions.getTrackPoints(id), hasLength(2));
      expect(
        await db.sessions.getTrackPoints(id, includeFiltered: true),
        hasLength(3),
      );
    });

    test('非法坐标被丢弃，不会让整批写入失败', () async {
      final id = await rec.start(timezone: tokyo);
      rec.onPosition(step(0), true);
      rec.onPosition(
        pos(double.nan, 139.7, t0.add(const Duration(seconds: 1))),
        true,
      );
      rec.onPosition(pos(95, 139.7, t0.add(const Duration(seconds: 2))), true);
      rec.onPosition(step(3), true);

      expect(rec.pendingPoints, 2);
      await rec.flush();
      expect(rec.flushError, isNull);
      expect(await db.sessions.getTrackPoints(id), hasLength(2));
    });

    test('多次 flush 的点按时间顺序保存', () async {
      final id = await rec.start(timezone: tokyo);
      for (var i = 0; i < 5; i++) {
        rec.onPosition(step(i), true);
      }
      await rec.flush();
      for (var i = 5; i < 10; i++) {
        rec.onPosition(step(i), true);
      }
      await rec.flush();

      final pts = await db.sessions.getTrackPoints(id);
      expect(pts, hasLength(10));
      for (var i = 1; i < pts.length; i++) {
        expect(pts[i].timestamp.isAfter(pts[i - 1].timestamp), isTrue);
      }
    });

    test('周期定时器会自动写库', () async {
      final auto = RecordingSession(
        sessions: db.sessions,
        profile: db.profile,
        flushInterval: const Duration(milliseconds: 30),
        clock: () => t0,
      );
      final id = await auto.start(timezone: tokyo);
      for (var i = 0; i < 5; i++) {
        auto.onPosition(step(i), true);
      }

      await Future<void>.delayed(const Duration(milliseconds: 200));
      await auto.flush();

      expect(await db.sessions.getTrackPoints(id), hasLength(5));
      auto.dispose();
    });
  });

  group('暂停与继续', () {
    test('暂停前先写完缓冲，并在最后一个点打断点', () async {
      final id = await rec.start(timezone: tokyo);
      for (var i = 0; i < 10; i++) {
        rec.onPosition(step(i), true);
      }

      await rec.pause();

      expect((await db.sessions.getSession(id))!.status, SessionStatus.paused);
      final pts = await db.sessions.getTrackPoints(id);
      expect(pts, hasLength(10));
      expect(pts.last.segmentBreak, isTrue);
    });

    test('继续后状态回到 recording', () async {
      final id = await rec.start(timezone: tokyo);
      await rec.pause();

      await rec.resume();

      expect(
        (await db.sessions.getSession(id))!.status,
        SessionStatus.recording,
      );
    });
  });

  group('结束', () {
    test('写入汇总、轨迹点，并计入当天统计', () async {
      final id = await rec.start(timezone: tokyo);
      for (var i = 0; i < 120; i++) {
        rec.onPosition(step(i), true);
      }

      await rec.finish(
        distanceM: 168,
        movingSeconds: 120,
        totalSeconds: 120,
        maxSpeedKmh: 5.4,
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.status, SessionStatus.finished);
      expect(s.distanceM, 168);
      expect(s.movingDurationS, 120);
      expect(s.totalDurationS, 120);
      expect(s.walkDistanceM, 168);
      expect(s.runDurationS, 0);
      expect(s.maxSpeedMps, closeTo(1.5, 0.01));
      // 168 m / 120 s = 5.04 km/h → MET 3.5；默认体重 60 kg
      expect(s.caloriesKcal, closeTo(3.5 * 60 * 120 / 3600, 0.01));
      expect(await db.sessions.getTrackPoints(id), hasLength(120));
      expect((await db.stats.daily(day(2026, 12, 15)))!.distanceM, 168);
      expect(rec.isActive, isFalse);
    });

    test('移动时长不会超过总时长', () async {
      final id = await rec.start(timezone: tokyo);

      await rec.finish(
        distanceM: 100,
        movingSeconds: 200,
        totalSeconds: 100,
        maxSpeedKmh: 5,
      );

      expect((await db.sessions.getSession(id))!.movingDurationS, 100);
    });

    test('累计爬升按 3 米阈值计算', () async {
      final id = await rec.start(timezone: tokyo);
      final altitudes = [30.0, 31.0, 34.0, 31.0, 27.0];
      for (var i = 0; i < altitudes.length; i++) {
        rec.onPosition(step(i, altitude: altitudes[i]), true);
      }

      await rec.finish(
        distanceM: 100,
        movingSeconds: 80,
        totalSeconds: 80,
        maxSpeedKmh: 5,
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.elevationGainM, closeTo(4, 0.01));
      expect(s.elevationLossM, closeTo(7, 0.01));
    });

    test('被过滤的点不参与爬升计算', () async {
      final id = await rec.start(timezone: tokyo);
      rec.onPosition(step(0, altitude: 30), true);
      rec.onPosition(step(1, altitude: 80), false); // 漂移点，海拔离谱
      rec.onPosition(step(2, altitude: 31), true);

      await rec.finish(
        distanceM: 100,
        movingSeconds: 80,
        totalSeconds: 80,
        maxSpeedKmh: 5,
      );

      expect((await db.sessions.getSession(id))!.elevationGainM, 0);
    });

    test('没有开始就结束抛出 StateError', () async {
      await expectLater(
        rec.finish(
          distanceM: 1,
          movingSeconds: 1,
          totalSeconds: 1,
          maxSpeedKmh: 1,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('结束后可以开始下一次记录', () async {
      await rec.start(timezone: tokyo);
      await rec.finish(
        distanceM: 100,
        movingSeconds: 80,
        totalSeconds: 80,
        maxSpeedKmh: 5,
      );

      final second = await rec.start(timezone: tokyo);

      expect(rec.isActive, isTrue);
      expect(second, isNotNull);
    });
  });

  group('丢弃', () {
    test('删除这次记录及其轨迹点，不留统计', () async {
      final id = await rec.start(timezone: tokyo);
      for (var i = 0; i < 10; i++) {
        rec.onPosition(step(i), true);
      }
      await rec.flush();

      await rec.discard();

      expect(await db.sessions.getSession(id), isNull);
      expect(
        await db.sessions.getTrackPoints(id, includeFiltered: true),
        isEmpty,
      );
      expect(await db.stats.daily(day(2026, 12, 15)), isNull);
      expect(rec.isActive, isFalse);
    });

    test('没有进行中的记录时丢弃不报错', () async {
      await rec.discard();
    });
  });

  group('过短判断（7.3）', () {
    test('距离不足 50 m 或时长不足 60 秒', () {
      expect(isTooShortSession(distanceM: 49.9, totalSeconds: 600), isTrue);
      expect(isTooShortSession(distanceM: 500, totalSeconds: 59), isTrue);
      expect(isTooShortSession(distanceM: 50, totalSeconds: 60), isFalse);
      expect(isTooShortSession(distanceM: 4820, totalSeconds: 3504), isFalse);
    });
  });
}
