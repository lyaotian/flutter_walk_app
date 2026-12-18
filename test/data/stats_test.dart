/// 统计（6.1、6.2）：日 / 月 / 年；跨午夜归属；编辑与删除后重算；步行与跑步分别汇总。
library;

import 'package:flutter_test/flutter_test.dart';

import 'test_support.dart';
import 'fixture_factory.dart';

void main() {
  late DbFixture db;

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  group('结束记录时更新 DailyStat', () {
    test('一次记录后，当天距离、时长、卡路里、次数都正确', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18, 12),
        sum: summary(
          distanceM: 4820,
          movingS: 3310,
          totalS: 3504,
          kcal: 264,
          walkM: 4820,
          walkS: 3310,
        ),
      );

      final d = (await db.stats.daily(day(2026, 12, 15)))!;

      expect(d.distanceM, 4820);
      expect(d.durationS, 3310, reason: '统计用移动时长，不含暂停和静止');
      expect(d.caloriesKcal, 264);
      expect(d.sessionCount, 1);
    });

    test('同一天两次记录会累加', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8, 12),
        sum: summary(distanceM: 1200, kcal: 58, walkM: 1200),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18, 12),
        sum: summary(distanceM: 4820, kcal: 264, walkM: 4820),
      );

      final d = (await db.stats.daily(day(2026, 12, 15)))!;

      expect(d.distanceM, 6020);
      expect(d.caloriesKcal, 322);
      expect(d.sessionCount, 2);
    });

    test('没有记录的日子返回 null', () async {
      expect(await db.stats.daily(day(2026, 12, 20)), isNull);
    });

    test('maxSessionDistanceM 记录当天最长的一次', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(distanceM: 1200, walkM: 1200),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18),
        sum: summary(distanceM: 4820, walkM: 4820),
      );

      expect(
        (await db.stats.daily(day(2026, 12, 15)))!.maxSessionDistanceM,
        4820,
      );
    });
  });

  group('步行与跑步分别汇总（6.1）', () {
    test('一次记录含跑步时，walk_* 和 run_* 分别累计', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18),
        sum: summary(
          distanceM: 4820,
          movingS: 3300,
          walkM: 4410,
          runM: 410,
          walkS: 3072,
          runS: 228,
          kcal: 264,
        ),
      );

      final d = (await db.stats.daily(day(2026, 12, 15)))!;

      expect(d.walkDistanceM, 4410);
      expect(d.runDistanceM, 410);
      expect(d.walkDurationS, 3072);
      expect(d.runDurationS, 228);
      expect(d.walkDistanceM + d.runDistanceM, d.distanceM);
    });

    test('月汇总里也能分别看到步行和跑步', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 1, 8),
        sum: summary(distanceM: 3000, walkM: 3000),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 2, 8),
        sum: summary(
          distanceM: 5000,
          walkM: 4500,
          runM: 500,
          walkS: 3000,
          runS: 200,
        ),
      );

      final m = await db.stats.summaryForMonth(2026, 12);

      expect(m.walkDistanceM, 7500);
      expect(m.runDistanceM, 500);
    });
  });

  group('时区与跨午夜（6.2）', () {
    test('东京 23:40 开始、跨过午夜，默认归属开始日 12/15', () async {
      final start = tokyoTime(2026, 12, 15, 23, 40);
      await addFinishedSession(
        db,
        start: start,
        sum: summary(
          distanceM: 3000,
          totalS: 3600,
          movingS: 3500,
          walkM: 3000,
          walkS: 3500,
        ),
      );

      // 记录从 23:40 走到次日 00:40，整条记录的距离和时长都算在开始日
      final d15 = (await db.stats.daily(day(2026, 12, 15)))!;
      expect(d15.distanceM, 3000);
      expect(d15.durationS, 3500);
      expect(await db.stats.daily(day(2026, 12, 16)), isNull);
    });

    test('东京 00:10 开始的记录归属 12/16，而不是 UTC 的 12/15', () async {
      // 东京 12/16 00:10 = UTC 12/15 15:10。若误用 UTC 日期会归到 12/15
      final start = tokyoTime(2026, 12, 16, 0, 10);
      await addFinishedSession(
        db,
        start: start,
        sum: summary(distanceM: 2000, walkM: 2000),
      );

      expect((await db.stats.daily(day(2026, 12, 16)))!.distanceM, 2000);
      expect(await db.stats.daily(day(2026, 12, 15)), isNull);
    });

    test('在洛杉矶旅行时开始的记录，按洛杉矶本地日期归属', () async {
      // 洛杉矶 2026-12-15 20:00 (UTC-8) = UTC 12/16 04:00 = 东京 12/16 13:00
      final start = DateTime.utc(2026, 12, 16, 4, 0);
      await addFinishedSession(
        db,
        start: start,
        timezone: losAngeles,
        sum: summary(distanceM: 2500, walkM: 2500),
      );

      expect((await db.stats.daily(day(2026, 12, 15)))!.distanceM, 2500);
      expect(
        await db.stats.daily(day(2026, 12, 16)),
        isNull,
        reason: '不应按手机当前所在时区（东京）换算',
      );
    });

    test('夏令时期间的时区也正确（洛杉矶 7 月 UTC-7）', () async {
      // 洛杉矶 2026-07-15 23:30 (UTC-7) = UTC 07-16 06:30
      final start = DateTime.utc(2026, 7, 16, 6, 30);
      await addFinishedSession(
        db,
        start: start,
        timezone: losAngeles,
        sum: summary(distanceM: 1000, walkM: 1000),
      );

      expect((await db.stats.daily(day(2026, 7, 15)))!.distanceM, 1000);
    });

    test('记录里保存的时区字段与传入一致', () async {
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        timezone: losAngeles,
      );

      expect((await db.sessions.getSession(id))!.timezone, losAngeles);
    });
  });

  group('编辑与删除后重算（6.2）', () {
    test('删除一次记录后，当天统计扣回', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(distanceM: 1200, kcal: 58, walkM: 1200),
      );
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18),
        sum: summary(distanceM: 4820, kcal: 264, walkM: 4820),
      );

      await db.sessions.deleteSession(id);

      final d = (await db.stats.daily(day(2026, 12, 15)))!;
      expect(d.distanceM, 1200);
      expect(d.caloriesKcal, 58);
      expect(d.sessionCount, 1);
    });

    test('删除当天唯一一次记录后，当天统计消失', () async {
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
      );

      await db.sessions.deleteSession(id);

      expect(await db.stats.daily(day(2026, 12, 15)), isNull);
    });

    test('删除后，最长一次会跟着变', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(distanceM: 1200, walkM: 1200),
      );
      final big = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18),
        sum: summary(distanceM: 4820, walkM: 4820),
      );

      await db.sessions.deleteSession(big);

      expect(
        (await db.stats.daily(day(2026, 12, 15)))!.maxSessionDistanceM,
        1200,
      );
    });

    test('recomputeDay 能修复被篡改的预聚合值', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(distanceM: 1200, walkM: 1200),
      );
      await db.corruptDailyStat(
        day(2026, 12, 15),
        distanceM: 999999,
      ); // 测试夹具提供的后门

      await db.stats.recomputeDay(day(2026, 12, 15));

      expect((await db.stats.daily(day(2026, 12, 15)))!.distanceM, 1200);
    });

    test('删除不存在的记录不报错也不影响统计', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(distanceM: 1200, walkM: 1200),
      );

      await db.sessions.deleteSession(9999);

      expect((await db.stats.daily(day(2026, 12, 15)))!.distanceM, 1200);
    });
  });

  group('月 / 年汇总', () {
    setUp(() async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 11, 30, 8),
        sum: summary(
          distanceM: 2000,
          walkM: 2000,
          kcal: 100,
          movingS: 1200,
          walkS: 1200,
        ),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 1, 8),
        sum: summary(
          distanceM: 3000,
          walkM: 3000,
          kcal: 150,
          gain: 10,
          movingS: 600,
          walkS: 600,
        ),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        sum: summary(
          distanceM: 9600,
          walkM: 9600,
          kcal: 468,
          gain: 40,
          movingS: 6750,
          totalS: 6900,
          walkS: 6750,
        ),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2027, 1, 1, 8),
        sum: summary(
          distanceM: 1000,
          walkM: 1000,
          kcal: 50,
          movingS: 600,
          walkS: 600,
        ),
      );
    });

    test('summaryForMonth 只含该月', () async {
      final m = await db.stats.summaryForMonth(2026, 12);

      expect(m.distanceM, 12600);
      expect(m.caloriesKcal, 618);
      expect(m.sessionCount, 2);
      expect(m.elevationGainM, 50);
      expect(m.longestSessionM, 9600);
    });

    test('月边界：11/30 属于 11 月，不会算进 12 月', () async {
      expect((await db.stats.summaryForMonth(2026, 11)).distanceM, 2000);
    });

    test('summaryForYear 不含跨年的记录', () async {
      final y = await db.stats.summaryForYear(2026);

      expect(y.distanceM, 14600);
      expect(y.sessionCount, 3);
    });

    test('monthlyInYear 固定返回 12 项，没有数据的月份为 0', () async {
      final months = await db.stats.monthlyInYear(2026);

      expect(months, hasLength(12));
      expect(months[10].distanceM, 2000); // 11 月
      expect(months[11].distanceM, 12600); // 12 月
      expect(months[0].distanceM, 0);
      expect(months[5].sessionCount, 0);
    });

    test('dailyInMonth 只返回有记录的日子，按日期升序', () async {
      final days = await db.stats.dailyInMonth(2026, 12);

      expect(days.map((d) => d.date.day), [1, 15]);
    });

    test('平均速度 = 总距离 / 总时长', () async {
      final m = await db.stats.summaryForMonth(2026, 12);

      // 12 月两次：移动时长 600 + 6750 = 7350 秒；12.6 km / (7350 / 3600 h) = 6.17 km/h
      expect(m.durationS, 7350);
      expect(m.avgSpeedKmh, closeTo(6.17, 0.01));
    });

    test('空月份的汇总全是 0，平均速度不会除零', () async {
      final m = await db.stats.summaryForMonth(2026, 5);

      expect(m.distanceM, 0);
      expect(m.sessionCount, 0);
      expect(m.avgSpeedKmh, 0);
    });
  });
}
