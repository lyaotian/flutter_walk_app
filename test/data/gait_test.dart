/// 步态分段与手动改标（4.7、7.3）。
/// 数据库不含 MET 公式：卡路里由处理层算好传入，这里只验证存取、汇总重算和统计联动。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';

import 'test_support.dart';
import 'fixture_factory.dart';

List<GaitSegmentData> demoSegments(int id, DateTime start) {
  DateTime t(int m) => start.add(Duration(minutes: m));
  return [
    GaitSegmentData(
      sessionId: id,
      start: t(0),
      end: t(15),
      gait: Gait.walk,
      distanceM: 1300,
      caloriesKcal: 60,
    ),
    GaitSegmentData(sessionId: id, start: t(15), end: t(17), gait: Gait.idle),
    GaitSegmentData(
      sessionId: id,
      start: t(17),
      end: t(33),
      gait: Gait.walk,
      distanceM: 1620,
      caloriesKcal: 70,
    ),
    GaitSegmentData(
      sessionId: id,
      start: t(33),
      end: t(37),
      gait: Gait.run,
      distanceM: 410,
      caloriesKcal: 38,
    ),
    GaitSegmentData(
      sessionId: id,
      start: t(37),
      end: t(48),
      gait: Gait.walk,
      distanceM: 1100,
      caloriesKcal: 46,
    ),
  ];
}

void main() {
  late DbFixture db;

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  Future<int> sessionWithSegments(DateTime start) => addFinishedSession(
    db,
    start: start,
    sum: summary(
      distanceM: 4430,
      movingS: 2760,
      totalS: 2880,
      kcal: 214,
      walkS: 2520,
      runS: 240,
      walkM: 4020,
      runM: 410,
      type: ActivityType.mixed,
    ),
    segments: (id) => demoSegments(id, start),
  );

  group('分段存取', () {
    test('结束记录时传入的分段能按时间顺序读出', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));

      final segs = await db.gait.segmentsOf(id);

      expect(segs, hasLength(5));
      expect(segs.map((s) => s.gait), [
        Gait.walk,
        Gait.idle,
        Gait.walk,
        Gait.run,
        Gait.walk,
      ]);
      for (var i = 1; i < segs.length; i++) {
        expect(!segs[i].start.isBefore(segs[i - 1].end), isTrue);
      }
    });

    test('分段读出来有自己的 id，可用于改标', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));

      final segs = await db.gait.segmentsOf(id);

      expect(segs.every((s) => s.id != null), isTrue);
      expect(segs.map((s) => s.id).toSet(), hasLength(5));
    });

    test('新分段默认来源为 auto', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));

      expect(
        (await db.gait.segmentsOf(id))
            .every((s) => s.source == GaitSource.auto),
        isTrue,
      );
    });

    test('删除记录时一并删除分段', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));

      await db.sessions.deleteSession(id);

      expect(await db.gait.segmentsOf(id), isEmpty);
    });
  });

  group('手动改标（4.7、7.3）', () {
    test('把跑步段改成步行：来源变 manual，数值被覆盖', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      final after = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.id == run.id);
      expect(after.gait, Gait.walk);
      expect(after.source, GaitSource.manual);
      expect(after.caloriesKcal, 14);
    });

    test('改标后 Session 的步行 / 跑步汇总同步重算', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.runDurationS, 0, reason: '唯一的跑步段改成步行后，跑步时长应为 0');
      expect(s.runDistanceM, 0);
      expect(s.walkDistanceM, closeTo(1300 + 1620 + 410 + 1100, 0.01));
      expect(s.walkDurationS, (15 + 16 + 4 + 11) * 60);
    });

    test('改标后卡路里 = 各段之和', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      // 60 + 0(idle) + 70 + 14 + 46
      expect(
        (await db.sessions.getSession(id))!.caloriesKcal,
        closeTo(190, 0.01),
      );
    });

    test('步行段全改成步行 / 含跑步段时，activity_type 随之变化', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      expect(
        (await db.sessions.getSession(id))!.activityType,
        ActivityType.mixed,
      );
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      expect(
        (await db.sessions.getSession(id))!.activityType,
        ActivityType.walking,
      );
    });

    test('改标会联动更新当天统计（卡路里与步行 / 跑步拆分）', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      final d = (await db.stats.daily(day(2026, 12, 15)))!;
      expect(d.caloriesKcal, closeTo(190, 0.01));
      expect(d.runDistanceM, 0);
      expect(d.walkDistanceM, closeTo(4430, 0.01));
    });

    test('改标会联动月汇总', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);
      expect((await db.stats.summaryForMonth(2026, 12)).runDistanceM, 410);

      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      expect((await db.stats.summaryForMonth(2026, 12)).runDistanceM, 0);
    });

    test('把步行段改成跑步，反方向同样成立', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final walk = (await db.gait.segmentsOf(id))
          .where((s) => s.gait == Gait.walk)
          .first;

      await db.gait.relabelSegment(
        walk.id!,
        gait: Gait.run,
        newCaloriesKcal: 140,
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.runDistanceM, closeTo(410 + 1300, 0.01));
      expect(s.activityType, ActivityType.mixed);
    });

    test('改标静止段应抛出 ArgumentError（静止不可改，不计入卡路里）', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final idle = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.idle);

      await expectLater(
        db.gait.relabelSegment(idle.id!, gait: Gait.walk, newCaloriesKcal: 10),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('改标成 idle 也应抛出 ArgumentError', () async {
      final id = await sessionWithSegments(tokyoTime(2026, 12, 15, 18));
      final walk = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.walk);

      await expectLater(
        db.gait.relabelSegment(walk.id!, gait: Gait.idle, newCaloriesKcal: 0),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('改标不存在的段应抛出 StateError', () async {
      await expectLater(
        db.gait.relabelSegment(99999, gait: Gait.walk, newCaloriesKcal: 1),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('自动判断重跑不覆盖手动改标', () {
    test('replaceAutoSegments 保留 manual 段，替换 auto 段', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await sessionWithSegments(start);
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);
      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      // 算法升级后重跑：全部判成跑步（包含刚才被手动改成步行的那一段）
      await db.gait.replaceAutoSegments(id, [
        GaitSegmentData(
          sessionId: id,
          start: start,
          end: start.add(const Duration(minutes: 48)),
          gait: Gait.run,
          distanceM: 4430,
          caloriesKcal: 300,
        ),
      ]);

      final segs = await db.gait.segmentsOf(id);
      final manual = segs.where((s) => s.source == GaitSource.manual).toList();
      expect(manual, hasLength(1));
      expect(manual.single.gait, Gait.walk, reason: '手动改标的段不能被自动结果覆盖');
      expect(manual.single.start, run.start);
    });

    test('重跑后 Session 汇总按「手动段 + 新的自动段」重算', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await sessionWithSegments(start);
      final run = (await db.gait.segmentsOf(id))
          .firstWhere((s) => s.gait == Gait.run);
      await db.gait.relabelSegment(
        run.id!,
        gait: Gait.walk,
        newCaloriesKcal: 14,
      );

      await db.gait.replaceAutoSegments(id, [
        GaitSegmentData(
          sessionId: id,
          start: start,
          end: start.add(const Duration(minutes: 33)),
          gait: Gait.walk,
          distanceM: 2920,
          caloriesKcal: 130,
        ),
        GaitSegmentData(
          sessionId: id,
          start: start.add(const Duration(minutes: 37)),
          end: start.add(const Duration(minutes: 48)),
          gait: Gait.walk,
          distanceM: 1100,
          caloriesKcal: 46,
        ),
      ]);

      final s = (await db.sessions.getSession(id))!;
      expect(s.caloriesKcal, closeTo(130 + 14 + 46, 0.01));
    });
  });
}
