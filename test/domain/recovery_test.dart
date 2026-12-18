import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/recovery.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

void main() {
  late DbFixture db;

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  Future<int> unfinished({int points = 60, double weight = 68}) async {
    final start = tokyoTime(2026, 12, 11, 19, 2);
    final id = await db.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: weight,
    );
    if (points > 0) {
      await db.sessions.appendPoints(id, makePoints(start, count: points));
    }
    return id;
  }

  test('没有未结束的记录时返回空', () async {
    expect(await loadUnfinishedSessions(db.sessions), isEmpty);
  });

  test('按已落库的轨迹点算出汇总', () async {
    final id = await unfinished();

    final list = await loadUnfinishedSessions(db.sessions);

    expect(list, hasLength(1));
    expect(list.single.record.id, id);
    expect(list.single.pointCount, 60);
    expect(list.single.summary.distanceM, closeTo(82.7, 1.0));
    expect(list.single.summary.movingDurationS, 59);
  });

  test('用记录当时的体重估算卡路里，而不是现在的资料', () async {
    await db.profile.save(const UserProfileData(weightKg: 90));
    await unfinished(points: 600, weight: 50);

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    // 5.05 km/h → MET 3.5，体重 50 kg
    expect(u.summary.caloriesKcal, closeTo(3.5 * 50 * 599 / 3600, 0.5));
  });

  test('保存：状态变为 recovered，并计入统计', () async {
    final id = await unfinished();
    final u = (await loadUnfinishedSessions(db.sessions)).single;

    await saveUnfinishedSession(db.sessions, u);

    expect((await db.sessions.getSession(id))!.status, SessionStatus.recovered);
    expect(await db.sessions.findUnfinished(), isEmpty);
    expect(
      (await db.stats.daily(day(2026, 12, 11)))!.distanceM,
      closeTo(82.7, 1.0),
    );
  });

  test('丢弃：记录和轨迹点都被删除，不留统计', () async {
    final id = await unfinished();
    final u = (await loadUnfinishedSessions(db.sessions)).single;

    await discardUnfinishedSession(db.sessions, u);

    expect(await db.sessions.getSession(id), isNull);
    expect(
      await db.sessions.getTrackPoints(id, includeFiltered: true),
      isEmpty,
    );
    expect(await db.stats.daily(day(2026, 12, 11)), isNull);
  });

  test('一个点都没有的记录：汇总为 0，pointCount 为 0', () async {
    await unfinished(points: 0);

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.pointCount, 0);
    expect(u.summary.distanceM, 0);
  });

  test('多条未结束的记录都能找到', () async {
    await unfinished();
    final start = tokyoTime(2026, 12, 12, 8);
    final b = await db.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    await db.sessions.appendPoints(b, makePoints(start, count: 30));

    expect(await loadUnfinishedSessions(db.sessions), hasLength(2));
  });

  test('暂停时最后一个点正好被过滤：保存的汇总不把暂停前后连起来', () async {
    final start = tokyoTime(2026, 12, 11, 19, 2);
    final id = await db.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    // 前 29 个有效点 + 1 个被过滤的点，然后暂停：数据库把断点打在这个被过滤的点上
    final first = makePoints(start, count: 30);
    await db.sessions.appendPoints(id, [
      ...first.sublist(0, 29),
      TrackPointData(
        timestamp: first[29].timestamp,
        latitude: first[29].latitude,
        longitude: first[29].longitude,
        isFiltered: true,
      ),
    ]);
    await db.sessions.pauseSession(id);
    await db.sessions.resumeSession(id);
    // 10 分钟后在 300 米外继续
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
    await db.sessions.appendPoints(id, second);

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.pointCount, 59, reason: '被过滤的点不算');
    expect(u.summary.distanceM, closeTo((28 + 29) * 1.4, 1.0));
    expect(u.summary.movingDurationS, 57);
    // 和「继续记录」那条路径算出来的一致
    expect(u.summary.distanceM, closeTo(u.resume.distanceM, 0.01));
    expect(u.summary.movingDurationS, u.resume.movingSeconds);
  });
}
