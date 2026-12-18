/// 崩溃恢复（7.3、8.3）：App 被系统杀掉后，已落库的轨迹不能丢，下次启动能找回。
/// 风险最高，放最前。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';

import 'test_support.dart';
import 'fixture_factory.dart';

void main() {
  late DbFixture db;

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  group('未结束的记录', () {
    test('开始后没有结束，findUnfinished 能找到，状态为 recording', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 30));

      final list = await db.sessions.findUnfinished();

      expect(list, hasLength(1));
      expect(list.single.id, id);
      expect(list.single.status, SessionStatus.recording);
    });

    test('暂停中被杀，状态为 paused，也能找到', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 10));
      await db.sessions.pauseSession(id);

      final list = await db.sessions.findUnfinished();

      expect(list.single.status, SessionStatus.paused);
    });

    test('已结束的记录不会出现在未结束列表里', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 8, 0));

      expect(await db.sessions.findUnfinished(), isEmpty);
    });

    test('多条未结束记录都能找到', () async {
      final a = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 14, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      final b = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );

      final ids = (await db.sessions.findUnfinished()).map((s) => s.id).toSet();

      expect(ids, {a, b});
    });
  });

  group('崩溃前已写入的数据不丢', () {
    test('已 append 的轨迹点和样本在「重启」后仍然存在', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        id,
        makePoints(start, count: 120),
        samples: makeSamples(start, count: 120),
      );

      final reopened = await db.reopen(); // 模拟 App 被杀后重新启动，同一份数据

      expect(await reopened.sessions.getTrackPoints(id), hasLength(120));
      expect(await reopened.sessions.getSamples(id), hasLength(120));
      expect((await reopened.sessions.findUnfinished()).single.id, id);
      await reopened.close();
    });

    test('分批 append 的点顺序正确（按时间戳升序）', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 30));
      await db.sessions.appendPoints(
        id,
        makePoints(start.add(const Duration(seconds: 30)), count: 30),
      );

      final pts = await db.sessions.getTrackPoints(id);

      expect(pts, hasLength(60));
      for (var i = 1; i < pts.length; i++) {
        expect(
          pts[i].timestamp.isAfter(pts[i - 1].timestamp),
          isTrue,
          reason: '第 $i 个点应晚于前一个',
        );
      }
    });
  });

  group('recoverSession', () {
    test('恢复后状态为 recovered，汇总写入，并计入当天统计', () async {
      final start = tokyoTime(2026, 12, 11, 19, 2);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 60));

      await db.sessions.recoverSession(
        id,
        summary: summary(
          distanceM: 3100,
          totalS: 2400,
          movingS: 2300,
          kcal: 150,
        ),
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.status, SessionStatus.recovered);
      expect(s.distanceM, 3100);
      expect(s.endTime, isNotNull, reason: '恢复时应补上结束时间，否则历史列表无法显示时长');
      expect((await db.stats.daily(day(2026, 12, 11)))!.distanceM, 3100);
      expect(await db.sessions.findUnfinished(), isEmpty);
    });

    test('对已经结束的记录恢复应抛出 StateError', () async {
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
      );

      await expectLater(
        db.sessions.recoverSession(id, summary: summary()),
        throwsA(isA<StateError>()),
      );
    });

    test('恢复后在历史列表里排在正确位置（按开始时间）', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 8));
      final start = tokyoTime(2026, 12, 11, 19);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 60));
      await db.sessions.recoverSession(id, summary: summary(distanceM: 3100));

      final list = await db.sessions.listSessions();

      expect(list.map((s) => s.startTime).toList(), [
        tokyoTime(2026, 12, 15, 8),
        start,
      ]);
    });
  });

  group('写入的事务性', () {
    test('appendPoints 中途出错，整批回滚，不留下半批数据', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 10));

      // 第 5 个点的纬度是 NaN，视为非法数据，实现应拒绝整批
      final bad = [
        ...makePoints(start.add(const Duration(seconds: 10)), count: 4),
        TrackPointData(
          timestamp: start.add(const Duration(seconds: 14)),
          latitude: double.nan,
          longitude: 139.7,
        ),
        ...makePoints(start.add(const Duration(seconds: 15)), count: 4),
      ];

      await expectLater(db.sessions.appendPoints(id, bad), throwsA(anything));
      expect(
        await db.sessions.getTrackPoints(id),
        hasLength(10),
        reason: '失败的一批不应有任何点落库',
      );
    });

    test('对不存在的记录写入应抛出 StateError', () async {
      await expectLater(
        db.sessions.appendPoints(
          9999,
          makePoints(tokyoTime(2026, 12, 15), count: 3),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('对已结束的记录写入应抛出 StateError', () async {
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
      );

      await expectLater(
        db.sessions.appendPoints(
          id,
          makePoints(tokyoTime(2026, 12, 15, 9), count: 3),
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
