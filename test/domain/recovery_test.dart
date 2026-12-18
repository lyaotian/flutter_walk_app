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
}
