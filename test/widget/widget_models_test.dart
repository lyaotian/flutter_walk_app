import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

void main() {
  group('指令', () {
    test('按名字还原', () {
      expect(WalkWidgetAction.fromName('start'), WalkWidgetAction.start);
      expect(WalkWidgetAction.fromName('pause'), WalkWidgetAction.pause);
      expect(WalkWidgetAction.fromName('resume'), WalkWidgetAction.resume);
      expect(WalkWidgetAction.fromName('stop'), WalkWidgetAction.stop);
    });

    test('不认识的、空的都是 null，不抛异常', () {
      expect(WalkWidgetAction.fromName(null), isNull);
      expect(WalkWidgetAction.fromName(''), isNull);
      expect(WalkWidgetAction.fromName('delete'), isNull);
    });
  });

  test('日期键：补零，和 Kotlin 的 yyyy-MM-dd 一致', () {
    expect(widgetDateKey(DateTime(2026, 12, 18)), '2026-12-18');
    expect(widgetDateKey(DateTime(2026, 1, 5)), '2026-01-05');
  });

  group('buildWidgetSnapshot', () {
    final idle = WalkWidgetIdleData(
      dateKey: '2026-12-18',
      km: '3.60',
      count: 2,
      duration: '42 分',
      lastTime: '18:26',
    );

    test('待开始：实时那几项一律是空值，不带上一次的残留', () {
      final s = buildWidgetSnapshot(
        idle,
        const WalkWidgetLive(
          phase: WalkWidgetPhase.idle,
          distanceM: 500,
          elapsed: Duration(minutes: 3),
          speedKmh: 5,
          gpsLabel: '±5 m',
        ),
      );

      expect(s.phase, WalkWidgetPhase.idle);
      expect(s.liveKm, '0.00');
      expect(s.liveElapsedMs, 0);
      expect(s.liveSpeed, '—');
      expect(s.gps, '');
    });

    test('记录中：距离、时长、速度、GPS', () {
      final s = buildWidgetSnapshot(
        idle,
        const WalkWidgetLive(
          phase: WalkWidgetPhase.recording,
          distanceM: 2360,
          elapsed: Duration(minutes: 27, seconds: 48),
          speedKmh: 5.4,
          gpsLabel: '±5 m',
        ),
      );

      expect(s.phase, WalkWidgetPhase.recording);
      expect(s.liveKm, '2.36');
      expect(s.liveElapsedMs, 1668000);
      expect(s.liveSpeed, '5.4');
      expect(s.gps, '±5 m');
    });

    test('已暂停：速度是「—」，时长保留', () {
      final s = buildWidgetSnapshot(
        idle,
        const WalkWidgetLive(
          phase: WalkWidgetPhase.paused,
          distanceM: 2360,
          elapsed: Duration(minutes: 27),
          speedKmh: 5.4,
        ),
      );

      expect(s.liveSpeed, '—');
      expect(s.liveElapsedMs, const Duration(minutes: 27).inMilliseconds);
      expect(s.gps, '');
    });

    test('速度为 0 或不是数字：显示「—」', () {
      WalkWidgetSnapshot at(double v) => buildWidgetSnapshot(
        idle,
        WalkWidgetLive(phase: WalkWidgetPhase.recording, speedKmh: v),
      );

      expect(at(0).liveSpeed, '—');
      expect(at(double.nan).liveSpeed, '—');
      expect(at(double.infinity).liveSpeed, '—');
      expect(at(-1).liveSpeed, '—');
    });

    test('距离不是数字或为负：按 0 显示；时长不会是负数', () {
      final bad = buildWidgetSnapshot(
        idle,
        const WalkWidgetLive(
          phase: WalkWidgetPhase.recording,
          distanceM: double.nan,
          elapsed: Duration(seconds: -5),
        ),
      );

      expect(bad.liveKm, '0.00');
      expect(bad.liveElapsedMs, 0);
      expect(
        buildWidgetSnapshot(
          idle,
          const WalkWidgetLive(
            phase: WalkWidgetPhase.recording,
            distanceM: -30,
          ),
        ).liveKm,
        '0.00',
      );
    });

    test('今日概览原样带上', () {
      final s = buildWidgetSnapshot(idle, WalkWidgetLive.idle);

      expect(s.idle.km, '3.60');
      expect(s.idle.count, 2);
    });

    test('toMap 的键和类型：Kotlin 那边按这些键读取', () {
      final map = buildWidgetSnapshot(
        idle,
        const WalkWidgetLive(
          phase: WalkWidgetPhase.recording,
          distanceM: 1000,
          elapsed: Duration(seconds: 90),
          speedKmh: 4.2,
          gpsLabel: '±8 m',
        ),
      ).toMap();

      expect(map, {
        'phase': 'recording',
        'date': '2026-12-18',
        'todayKm': '3.60',
        'todayCount': 2,
        'todayDuration': '42 分',
        'lastTime': '18:26',
        'liveKm': '1.00',
        'liveElapsedMs': 90000,
        'liveSpeed': '4.2',
        'gps': '±8 m',
      });
    });
  });

  group('loadWidgetIdleData', () {
    late DbFixture db;

    setUp(() async => db = await createFixture());
    tearDown(() async => db.close());

    // 这一天的本地时间由记录自带的时区决定，和测试机器所在时区无关
    final now = DateTime(2026, 12, 15, 20);

    test('没有记录：全是 0，最近一次是「—」', () async {
      final d = await loadWidgetIdleData(db.stats, db.sessions, now);

      expect(d.dateKey, '2026-12-15');
      expect(d.km, '0.00');
      expect(d.count, 0);
      expect(d.duration, '0 分');
      expect(d.lastTime, '—');
    });

    test('今天两次：合计距离、次数、累计时长，最近一次取开始时间最晚的', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8, 12),
        sum: summary(
          distanceM: 1200,
          movingS: 876,
          totalS: 900,
          walkM: 1200,
          walkS: 876,
        ),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 18, 26),
        sum: summary(
          distanceM: 2400,
          movingS: 1644,
          totalS: 1700,
          walkM: 2400,
          walkS: 1644,
        ),
      );

      final d = await loadWidgetIdleData(db.stats, db.sessions, now);

      expect(d.km, '3.60');
      expect(d.count, 2);
      expect(d.duration, '42 分');
      expect(d.lastTime, '18:26');
    });

    test('别的日子的记录不算', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 14, 9));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 16, 9));

      final d = await loadWidgetIdleData(db.stats, db.sessions, now);

      expect(d.count, 0);
      expect(d.lastTime, '—');
    });

    test('超过一小时写成「X 时 Y 分」', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 9),
        sum: summary(
          distanceM: 9600,
          movingS: 6750,
          totalS: 6900,
          walkM: 9600,
          walkS: 6750,
        ),
      );

      final d = await loadWidgetIdleData(db.stats, db.sessions, now);

      expect(d.duration, '1 时 52 分');
      expect(d.km, '9.60');
    });

    test('开始时间按记录自带的时区显示，不是 UTC', () async {
      // 东京 00:10 = UTC 前一天 15:10。显示 00:10，并且算在东京的这一天
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 0, 10));

      final d = await loadWidgetIdleData(db.stats, db.sessions, now);

      expect(d.count, 1);
      expect(d.lastTime, '00:10');
    });
  });
}
