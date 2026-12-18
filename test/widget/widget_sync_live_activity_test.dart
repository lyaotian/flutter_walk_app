import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/live_activity/live_activity_bridge.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';
import 'package:flutter_walk_app/widget/widget_push_policy.dart';
import 'package:flutter_walk_app/widget/widget_sync.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';
import '../support/ui_test_helpers.dart';

class FakeLiveActivity implements WalkLiveActivityBridge {
  final List<WalkWidgetSnapshot> updates = <WalkWidgetSnapshot>[];
  bool fail = false;

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {
    if (fail) throw StateError('实时活动失败');
    updates.add(snapshot);
  }
}

void main() {
  late DbFixture db;
  late FakeWidgetBridge widgetBridge;
  late FakeLiveActivity live;
  late DateTime now;
  late WalkWidgetSync sync;

  setUp(() async {
    db = await createFixture();
    widgetBridge = FakeWidgetBridge();
    live = FakeLiveActivity();
    now = DateTime(2026, 12, 15, 20);
    sync = WalkWidgetSync(
      bridge: widgetBridge,
      stats: db.stats,
      sessions: db.sessions,
      liveActivity: live,
      clock: () => now,
      policy: WalkWidgetPushPolicy(clock: () => now),
    );
  });

  tearDown(() async => db.close());

  WalkWidgetLive rec(double m) => WalkWidgetLive(
    phase: WalkWidgetPhase.recording,
    distanceM: m,
    elapsed: const Duration(minutes: 5),
    speedKmh: 5.2,
  );

  test('开始、暂停、结束：实时活动收到和小组件一样的快照', () async {
    sync.updateLive(rec(0));
    sync.updateLive(
      const WalkWidgetLive(phase: WalkWidgetPhase.paused, distanceM: 0),
    );
    sync.updateLive(WalkWidgetLive.idle);
    await Future<void>.delayed(Duration.zero);

    expect(live.updates.map((u) => u.phase), [
      WalkWidgetPhase.recording,
      WalkWidgetPhase.paused,
      WalkWidgetPhase.idle,
    ]);
    expect(
      live.updates.map((u) => u.toMap()).toList(),
      widgetBridge.updates.map((u) => u.toMap()).toList(),
    );
  });

  test('节流规则相同：走了不到 10 米不推', () async {
    sync.updateLive(rec(100));
    sync.updateLive(rec(105));
    await Future<void>.delayed(Duration.zero);

    expect(live.updates, hasLength(1));
  });

  test('App 启动时的概览推送也会发给实时活动（原生据此清掉残留的「记录中」）', () async {
    await sync.refreshIdle();

    expect(live.updates.single.phase, WalkWidgetPhase.idle);
  });

  test('实时活动失败不影响小组件，小组件失败也不影响实时活动', () async {
    live.fail = true;
    await sync.refreshIdle();
    expect(widgetBridge.updates, hasLength(1));

    live.fail = false;
    widgetBridge.failUpdates = true;
    sync.updateLive(rec(0));
    await Future<void>.delayed(Duration.zero);
    expect(live.updates.single.phase, WalkWidgetPhase.recording);
  });

  test('不传实时活动：照常推小组件', () async {
    final plain = WalkWidgetSync(
      bridge: widgetBridge,
      stats: db.stats,
      sessions: db.sessions,
      clock: () => now,
    );
    await plain.refreshIdle();

    expect(widgetBridge.updates, hasLength(1));
  });
}
