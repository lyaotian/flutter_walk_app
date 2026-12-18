import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';
import 'package:flutter_walk_app/widget/widget_push_policy.dart';
import 'package:flutter_walk_app/widget/widget_sync.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';
import '../support/ui_test_helpers.dart';

void main() {
  late DbFixture db;
  late FakeWidgetBridge bridge;
  late DateTime now;
  late WalkWidgetSync sync;

  setUp(() async {
    db = await createFixture();
    bridge = FakeWidgetBridge();
    now = DateTime(2026, 12, 15, 20);
    sync = WalkWidgetSync(
      bridge: bridge,
      stats: db.stats,
      sessions: db.sessions,
      clock: () => now,
      policy: WalkWidgetPushPolicy(clock: () => now),
    );
  });

  tearDown(() async => db.close());

  WalkWidgetLive recording(double m, {Duration? elapsed}) => WalkWidgetLive(
    phase: WalkWidgetPhase.recording,
    distanceM: m,
    elapsed: elapsed ?? const Duration(minutes: 5),
    speedKmh: 5.2,
    gpsLabel: '±5 m',
  );

  group('refreshIdle', () {
    test('读数据库并推送：今天一次 1.2 km', () async {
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

      await sync.refreshIdle();

      final map = bridge.updates.single.toMap();
      expect(map['phase'], 'idle');
      expect(map['date'], '2026-12-15');
      expect(map['todayKm'], '1.20');
      expect(map['todayCount'], 1);
      expect(map['todayDuration'], '14 分');
      expect(map['lastTime'], '08:12');
    });

    test('数据库变了再刷新，推的是新数字', () async {
      await sync.refreshIdle();
      expect(bridge.updates.last.toMap()['todayCount'], 0);

      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 9));
      await sync.refreshIdle();

      expect(bridge.updates, hasLength(2));
      expect(bridge.updates.last.toMap()['todayCount'], 1);
    });

    test('正在记录时刷新概览：推的仍是记录中，带上最新的今日数字', () async {
      sync.updateLive(recording(300));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 9));

      await sync.refreshIdle();

      final last = bridge.updates.last;
      expect(last.phase, WalkWidgetPhase.recording);
      expect(last.liveKm, '0.30');
      expect(last.idle.count, 1);
    });

    test('读数据库失败：不抛异常，沿用上一次的数据，仍然推送', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 9));
      await sync.refreshIdle();
      expect(bridge.updates.last.toMap()['todayCount'], 1);

      final broken = await createFixture();
      await broken.close();
      final sync2 = WalkWidgetSync(
        bridge: bridge,
        stats: broken.stats,
        sessions: broken.sessions,
        clock: () => now,
      );

      await sync2.refreshIdle();

      expect(bridge.updates.last.phase, WalkWidgetPhase.idle);
      expect(bridge.updates.last.toMap()['todayCount'], 0, reason: '没读到，是空的占位');
    });

    test('通道推送失败：不抛异常', () async {
      bridge.failUpdates = true;

      await sync.refreshIdle();

      expect(bridge.updates, isEmpty);
    });
  });

  group('updateLive', () {
    test('开始记录：立即推', () {
      sync.updateLive(recording(0));

      expect(bridge.updates, hasLength(1));
      expect(bridge.updates.single.phase, WalkWidgetPhase.recording);
    });

    test('走了不到 10 米不推；到了才推，推的是最新的距离', () {
      sync.updateLive(recording(100));
      sync.updateLive(recording(105));
      expect(bridge.updates, hasLength(1));

      sync.updateLive(recording(112));

      expect(bridge.updates, hasLength(2));
      expect(bridge.updates.last.liveKm, '0.11');
    });

    test('站着不动：15 秒后推一次心跳', () {
      sync.updateLive(recording(100));
      now = now.add(const Duration(seconds: 16));

      sync.updateLive(recording(100));

      expect(bridge.updates, hasLength(2));
    });

    test('暂停、继续、结束各推一次', () {
      sync.updateLive(recording(100));
      sync.updateLive(
        const WalkWidgetLive(phase: WalkWidgetPhase.paused, distanceM: 100),
      );
      sync.updateLive(recording(100));
      sync.updateLive(WalkWidgetLive.idle);

      expect(bridge.updates.map((u) => u.phase), [
        WalkWidgetPhase.recording,
        WalkWidgetPhase.paused,
        WalkWidgetPhase.recording,
        WalkWidgetPhase.idle,
      ]);
    });

    test('通道推送失败：不抛异常，下一次状态变化照常推', () async {
      bridge.failUpdates = true;
      sync.updateLive(recording(0));
      await Future<void>.delayed(Duration.zero);

      bridge.failUpdates = false;
      sync.updateLive(
        const WalkWidgetLive(phase: WalkWidgetPhase.paused, distanceM: 0),
      );

      expect(bridge.updates, hasLength(1));
      expect(bridge.updates.single.phase, WalkWidgetPhase.paused);
    });

    test('记在 live 里的状态能读出来', () {
      sync.updateLive(recording(250));

      expect(sync.live.phase, WalkWidgetPhase.recording);
      expect(sync.live.distanceM, 250);
    });
  });
}
