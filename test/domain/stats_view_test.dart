import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/domain/stats_view.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

void main() {
  late DbFixture db;
  final today = DateTime(2026, 12, 15);

  setUp(() async {
    db = await createFixture();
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
        movingS: 1800,
        walkS: 1800,
      ),
    );
    await addFinishedSession(
      db,
      start: tokyoTime(2026, 12, 13, 9, 5),
      sum: summary(
        distanceM: 9600,
        walkM: 9600,
        kcal: 468,
        movingS: 6750,
        totalS: 6900,
        walkS: 6750,
        gain: 40,
      ),
    );
    await addFinishedSession(
      db,
      start: tokyoTime(2026, 12, 15, 8, 12),
      sum: summary(
        distanceM: 1200,
        walkM: 1200,
        kcal: 58,
        movingS: 876,
        walkS: 876,
      ),
    );
    await addFinishedSession(
      db,
      start: tokyoTime(2026, 12, 15, 18, 12),
      sum: summary(
        distanceM: 4820,
        walkM: 4820,
        kcal: 264,
        movingS: 3310,
        totalS: 3504,
        walkS: 3310,
      ),
    );
  });

  tearDown(() async => db.close());

  Future<StatsView> view(StatsPeriod p, DateTime anchor, {DateTime? now}) =>
      buildStatsView(
        stats: db.stats,
        sessions: db.sessions,
        period: p,
        anchor: anchor,
        today: now ?? today,
      );

  group('周期切换', () {
    test('日：前后翻一天，跨月', () {
      expect(
        shiftAnchor(StatsPeriod.day, DateTime(2026, 12, 1), -1),
        DateTime(2026, 11, 30),
      );
      expect(
        shiftAnchor(StatsPeriod.day, DateTime(2026, 12, 31), 1),
        DateTime(2027, 1, 1),
      );
    });

    test('月：31 日翻月不会跳到下下个月', () {
      expect(
        shiftAnchor(StatsPeriod.month, DateTime(2026, 12, 31), -1),
        DateTime(2026, 11, 1),
      );
      expect(
        shiftAnchor(StatsPeriod.month, DateTime(2026, 1, 31), -1),
        DateTime(2025, 12, 1),
      );
      expect(
        shiftAnchor(StatsPeriod.month, DateTime(2026, 12, 1), 1),
        DateTime(2027, 1, 1),
      );
    });

    test('年', () {
      expect(
        shiftAnchor(StatsPeriod.year, DateTime(2026, 12, 15), -1),
        DateTime(2025, 1, 1),
      );
    });

    test('isCurrentPeriod', () {
      expect(
        isCurrentPeriod(StatsPeriod.day, DateTime(2026, 12, 15), today),
        isTrue,
      );
      expect(
        isCurrentPeriod(StatsPeriod.day, DateTime(2026, 12, 14), today),
        isFalse,
      );
      expect(
        isCurrentPeriod(StatsPeriod.month, DateTime(2026, 12, 1), today),
        isTrue,
      );
      expect(
        isCurrentPeriod(StatsPeriod.month, DateTime(2026, 11, 1), today),
        isFalse,
      );
      expect(
        isCurrentPeriod(StatsPeriod.year, DateTime(2026, 1, 1), today),
        isTrue,
      );
      expect(
        isCurrentPeriod(StatsPeriod.year, DateTime(2025, 1, 1), today),
        isFalse,
      );
    });

    test('daysInMonth 含闰年', () {
      expect(daysInMonth(2026, 12), 31);
      expect(daysInMonth(2026, 2), 28);
      expect(daysInMonth(2028, 2), 29);
    });
  });

  group('月视图', () {
    test('每日距离、最高那天高亮并标注', () async {
      final v = await view(StatsPeriod.month, DateTime(2026, 12, 1));

      expect(v.periodLabel, '2026年12月');
      expect(v.isCurrent, isTrue);
      expect(v.values, hasLength(31));
      expect(v.values[0], closeTo(3.0, 1e-9)); // 12/1
      expect(v.values[1], 0.0); // 12/2 没走
      expect(v.values[12], closeTo(9.6, 1e-9)); // 12/13
      expect(v.values[14], closeTo(6.02, 1e-9)); // 12/15 两次合计
      expect(v.highlight, 12);
      expect(v.annotate, {12: '9.6'});
      expect(v.heading, '13 日走得最远，9.6 km');
      expect(v.kmByDay[13], closeTo(9.6, 1e-9));
    });

    test('当月还没到的日期为 null，不画柱子', () async {
      final v = await view(StatsPeriod.month, DateTime(2026, 12, 1));

      expect(v.values[15], isNull); // 12/16
      expect(v.values[30], isNull); // 12/31
    });

    test('过去的月份整月都有值，且不是「当前」', () async {
      final v = await view(StatsPeriod.month, DateTime(2026, 11, 1));

      expect(v.isCurrent, isFalse);
      expect(v.values, hasLength(30));
      expect(v.values.every((x) => x != null), isTrue);
      expect(v.values[29], closeTo(2.0, 1e-9)); // 11/30
    });

    test('汇总来自 DailyStat', () async {
      final v = await view(StatsPeriod.month, DateTime(2026, 12, 1));

      expect(v.summary.distanceM, 3000 + 9600 + 1200 + 4820);
      expect(v.summary.sessionCount, 4);
      expect(v.summary.longestSessionM, 9600);
      expect(v.summary.caloriesKcal, 150 + 468 + 58 + 264);
    });

    test('没有记录的月份：标题说明没有，不高亮', () async {
      final v = await view(StatsPeriod.month, DateTime(2026, 5, 1));

      expect(v.isEmpty, isTrue);
      expect(v.highlight, isNull);
      expect(v.annotate, isEmpty);
      expect(v.heading, '这个月没有记录');
    });
  });

  group('日视图', () {
    test('按开始小时归属距离，最多的那一小时高亮', () async {
      final v = await view(StatsPeriod.day, DateTime(2026, 12, 15));

      expect(v.periodLabel, '12月15日 周二 · 今天');
      expect(v.values, hasLength(24));
      expect(v.values[8], closeTo(1.2, 1e-9));
      expect(v.values[18], closeTo(4.82, 1e-9));
      expect(v.highlight, 18);
      expect(v.heading, '18 点这一小时走得最多');
      expect(v.summary.sessionCount, 2);
    });

    test('不是今天时标题不带「今天」', () async {
      final v = await view(StatsPeriod.day, DateTime(2026, 12, 13));

      expect(v.periodLabel, '12月13日 周日');
      expect(v.isCurrent, isFalse);
      expect(v.highlight, 9);
    });

    test('没有记录的一天', () async {
      final v = await view(StatsPeriod.day, DateTime(2026, 12, 14));

      expect(v.isEmpty, isTrue);
      expect(v.highlight, isNull);
      expect(v.heading, '这一天没有记录');
    });
  });

  group('年视图', () {
    test('每月距离与卡路里折线，今年只画到当前月', () async {
      final v = await view(StatsPeriod.year, DateTime(2026, 1, 1));

      expect(v.periodLabel, '2026年');
      expect(v.values, hasLength(12));
      expect(v.labels.first, '1月');
      expect(v.labels.last, '12月');
      expect(v.values[10], closeTo(2.0, 1e-9)); // 11 月
      expect(v.values[11], closeTo(18.62, 1e-9)); // 12 月
      expect(v.line, hasLength(12));
      expect(v.line![11], 150 + 468 + 58 + 264);
      expect(v.highlight, 11);
      expect(v.heading, '12 月最多，19 km');
    });

    test('年中查看今年：不含还没到的月份，折线与柱子等长', () async {
      final v = await view(
        StatsPeriod.year,
        DateTime(2026, 1, 1),
        now: DateTime(2026, 6, 10),
      );

      expect(v.values, hasLength(6));
      expect(v.labels, hasLength(6));
      expect(v.line, hasLength(6));
      expect(v.highlight, isNull);
      expect(v.heading, '这一年没有记录');
    });

    test('当前月不是最高月时标为「进行中」', () async {
      final v = await view(
        StatsPeriod.year,
        DateTime(2026, 1, 1),
        now: DateTime(2026, 12, 15),
      );
      // 12 月是最高月，所以进行中为空
      expect(v.inProgress, isEmpty);

      await addFinishedSession(
        db,
        start: tokyoTime(2026, 8, 1, 8),
        sum: summary(
          distanceM: 80000,
          walkM: 80000,
          movingS: 40000,
          walkS: 40000,
          totalS: 40000,
        ),
      );
      final v2 = await view(
        StatsPeriod.year,
        DateTime(2026, 1, 1),
        now: DateTime(2026, 12, 15),
      );
      expect(v2.highlight, 7);
      expect(v2.inProgress, {11});
    });

    test('过去的年份不再翻到后面，也没有进行中的月份', () async {
      final v = await view(
        StatsPeriod.year,
        DateTime(2026, 1, 1),
        now: DateTime(2027, 1, 10),
      );

      expect(v.isCurrent, isFalse);
      expect(v.values, hasLength(12));
      expect(v.inProgress, isEmpty);
    });
  });
}
