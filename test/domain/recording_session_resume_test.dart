import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/calories.dart';
import 'package:flutter_walk_app/domain/recording_session.dart';
import 'package:geolocator/geolocator.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

Position _pos(int i, DateTime t0, {double altitude = 30}) => Position(
  latitude: 35.670 + i * 1.4 / 111195,
  longitude: 139.704,
  timestamp: t0.add(Duration(seconds: i)),
  accuracy: 5,
  altitude: altitude,
  altitudeAccuracy: 1,
  heading: 90,
  headingAccuracy: 2,
  speed: 1.4,
  speedAccuracy: 1,
);

TrackPointData _pt(DateTime t, double alt) => TrackPointData(
  timestamp: t,
  latitude: 35.67,
  longitude: 139.704,
  altitudeM: alt,
);

void main() {
  late DbFixture db;
  late RecordingSession rec;
  final t0 = tokyoTime(2026, 12, 15, 18, 12);

  setUp(() async {
    db = await createFixture();
    rec = RecordingSession(
      sessions: db.sessions,
      profile: db.profile,
      flushInterval: const Duration(hours: 1),
      clock: () => t0.add(const Duration(minutes: 30)),
    );
  });

  tearDown(() async {
    rec.dispose();
    await db.close();
  });

  Future<SessionRecord> unfinished({
    double weight = 55,
    List<TrackPointData>? points,
  }) async {
    final id = await db.sessions.startSession(
      startTime: t0,
      timezone: tokyo,
      userWeightKg: weight,
    );
    await db.sessions.appendPoints(id, points ?? makePoints(t0, count: 60));
    return (await db.sessions.getSession(id))!;
  }

  test('接上之后：处于记录状态，id 是原来那条', () async {
    final record = await unfinished();

    await rec.attach(record: record, acceptedPoints: makePoints(t0));

    expect(rec.isActive, isTrue);
    expect(rec.id, record.id);
    expect(rec.pendingPoints, 0);
  });

  test('体重用记录开始时的，不用现在的资料', () async {
    await db.profile.save(const UserProfileData(weightKg: 90));
    final record = await unfinished(weight: 55);

    await rec.attach(record: record, acceptedPoints: const []);

    expect(rec.weightKg, 55);
    expect(rec.usedDefaultWeight, isFalse, reason: '现在有资料');
  });

  test('没有个人资料：标记为用了默认体重（结束时的提示据此显示）', () async {
    final record = await unfinished(weight: kDefaultWeightKg);

    await rec.attach(record: record, acceptedPoints: const []);

    expect(rec.usedDefaultWeight, isTrue);
  });

  test('已经在记录时再 attach：抛 StateError', () async {
    final record = await unfinished();
    await rec.attach(record: record, acceptedPoints: const []);

    await expectLater(
      rec.attach(record: record, acceptedPoints: const []),
      throwsA(isA<StateError>()),
    );
  });

  test('接上之后新来的点写进同一条记录，和原来的点放在一起', () async {
    final record = await unfinished();
    await rec.attach(record: record, acceptedPoints: makePoints(t0));
    final later = t0.add(const Duration(minutes: 20));

    for (var i = 0; i < 10; i++) {
      rec.onPosition(_pos(i, later), true);
    }
    await rec.flush();

    final stored = await db.sessions.getTrackPoints(record.id);
    expect(stored, hasLength(70));
  });

  test('累计爬升在原来的基础上累加，不从头算', () async {
    final record = await unfinished(
      points: [_pt(t0, 30), _pt(t0.add(const Duration(seconds: 1)), 36)],
    );
    await rec.attach(
      record: record,
      acceptedPoints: [
        _pt(t0, 30),
        _pt(t0.add(const Duration(seconds: 1)), 36),
      ],
    );

    // 36 → 40：再爬 4 米（超过 3 米阈值）
    rec.onPosition(
      _pos(0, t0.add(const Duration(minutes: 20)), altitude: 40),
      true,
    );
    await rec.finish(
      distanceM: 100,
      movingSeconds: 60,
      totalSeconds: 70,
      maxSpeedKmh: 5,
    );

    final saved = (await db.sessions.getSession(record.id))!;
    expect(saved.elevationGainM, closeTo(10, 0.01));
    expect(saved.status, SessionStatus.finished);
  });

  test('接上之后可以暂停再结束，汇总写进原来那条记录', () async {
    final record = await unfinished();
    await rec.attach(record: record, acceptedPoints: makePoints(t0));

    await rec.pause();
    expect(
      (await db.sessions.getSession(record.id))!.status,
      SessionStatus.paused,
    );
    await rec.finish(
      distanceM: 500,
      movingSeconds: 400,
      totalSeconds: 420,
      maxSpeedKmh: 6,
    );

    final saved = (await db.sessions.getSession(record.id))!;
    expect(saved.status, SessionStatus.finished);
    expect(saved.distanceM, 500);
    expect(saved.totalDurationS, 420);
    expect(rec.isActive, isFalse);
    expect(await db.sessions.findUnfinished(), isEmpty);
  });

  test('接上之后丢弃：整条记录删除', () async {
    final record = await unfinished();
    await rec.attach(record: record, acceptedPoints: const []);

    await rec.discard();

    expect(await db.sessions.getSession(record.id), isNull);
  });
}
