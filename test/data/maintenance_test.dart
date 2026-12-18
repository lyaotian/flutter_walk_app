import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/repo/drift_repositories.dart';

import 'test_support.dart';

void main() {
  late AppDatabase db;
  late DriftRepositories repos;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repos = DriftRepositories(db);
  });

  tearDown(() => db.close());

  /// 一条带轨迹点、样本和分段的已结束记录。
  Future<int> finishedWithEverything(DateTime start) async {
    final id = await repos.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    await repos.sessions.appendPoints(
      id,
      makePoints(start, count: 30),
      samples: makeSamples(start, count: 30),
    );
    await repos.sessions.finishSession(
      id,
      endTime: start.add(const Duration(minutes: 10)),
      summary: summary(),
      segments: [
        GaitSegmentData(
          sessionId: id,
          start: start,
          end: start.add(const Duration(minutes: 10)),
          gait: Gait.walk,
          distanceM: 1000,
          caloriesKcal: 50,
        ),
      ],
    );
    return id;
  }

  group('finishedSessionCount', () {
    test('空库是 0', () async {
      expect(await repos.maintenance.finishedSessionCount(), 0);
    });

    test('只数已结束和已恢复的，不数进行中或暂停中的', () async {
      await finishedWithEverything(tokyoTime(2026, 12, 14, 8));

      final start = tokyoTime(2026, 12, 11, 19);
      final recovered = await repos.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await repos.sessions.appendPoints(
        recovered,
        makePoints(start, count: 30),
      );
      await repos.sessions.recoverSession(recovered, summary: summary());

      await repos.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      final paused = await repos.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 9),
        timezone: tokyo,
        userWeightKg: 68,
      );
      await repos.sessions.pauseSession(paused);

      expect(await repos.maintenance.finishedSessionCount(), 2);
    });
  });

  group('clearAllRecords', () {
    test('删除记录、轨迹点、样本、分段和日统计，个人资料保留', () async {
      await repos.profile.save(const UserProfileData(weightKg: 68));
      final a = await finishedWithEverything(tokyoTime(2026, 12, 14, 8));
      final b = await finishedWithEverything(tokyoTime(2026, 12, 15, 8));

      await repos.maintenance.clearAllRecords();

      expect(await repos.maintenance.finishedSessionCount(), 0);
      expect(await repos.sessions.listSessions(), isEmpty);
      for (final id in [a, b]) {
        expect(
          await repos.sessions.getTrackPoints(id, includeFiltered: true),
          isEmpty,
        );
        expect(await repos.sessions.getSamples(id), isEmpty);
        expect(await repos.gait.segmentsOf(id), isEmpty);
      }
      expect(await repos.stats.daily(day(2026, 12, 14)), isNull);
      expect(await repos.stats.daily(day(2026, 12, 15)), isNull);
      expect((await repos.stats.summaryForMonth(2026, 12)).sessionCount, 0);
      expect((await repos.profile.get())!.weightKg, 68);
    });

    test('空库也能清除，不报错', () async {
      await repos.maintenance.clearAllRecords();

      expect(await repos.maintenance.finishedSessionCount(), 0);
    });

    test('有正在记录的记录：抛 StateError，且不删除任何数据', () async {
      final a = await finishedWithEverything(tokyoTime(2026, 12, 14, 8));
      await repos.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );

      await expectLater(
        repos.maintenance.clearAllRecords(),
        throwsA(isA<StateError>()),
      );

      expect(await repos.maintenance.finishedSessionCount(), 1);
      expect(await repos.sessions.getTrackPoints(a), hasLength(30));
      expect(await repos.gait.segmentsOf(a), hasLength(1));
      expect(await repos.stats.daily(day(2026, 12, 14)), isNotNull);
    });

    test('暂停中的记录同样挡住清除', () async {
      final id = await repos.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      await repos.sessions.pauseSession(id);

      await expectLater(
        repos.maintenance.clearAllRecords(),
        throwsA(isA<StateError>()),
      );
    });

    test('清除之后可以继续开始新记录，统计从零开始', () async {
      await finishedWithEverything(tokyoTime(2026, 12, 14, 8));
      await repos.maintenance.clearAllRecords();

      await finishedWithEverything(tokyoTime(2026, 12, 15, 8));

      expect(await repos.maintenance.finishedSessionCount(), 1);
      expect((await repos.stats.summaryForMonth(2026, 12)).sessionCount, 1);
    });
  });
}
