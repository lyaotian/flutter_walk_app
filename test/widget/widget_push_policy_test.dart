import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';
import 'package:flutter_walk_app/widget/widget_push_policy.dart';

void main() {
  late DateTime now;
  late WalkWidgetPushPolicy policy;

  setUp(() {
    now = DateTime(2026, 12, 18, 9);
    policy = WalkWidgetPushPolicy(clock: () => now);
  });

  void pass(Duration d) => now = now.add(d);

  test('第一次一定推', () {
    expect(policy.shouldPush(WalkWidgetPhase.recording, 0), isTrue);
  });

  test('状态变了马上推：开始、暂停、继续、结束', () {
    expect(policy.shouldPush(WalkWidgetPhase.recording, 0), isTrue);
    expect(policy.shouldPush(WalkWidgetPhase.paused, 50), isTrue);
    expect(policy.shouldPush(WalkWidgetPhase.recording, 50), isTrue);
    expect(policy.shouldPush(WalkWidgetPhase.idle, 50), isTrue);
  });

  test('记录中：距离变化不到 10 米不推，到了就推', () {
    policy.shouldPush(WalkWidgetPhase.recording, 100);
    pass(const Duration(seconds: 1));

    expect(policy.shouldPush(WalkWidgetPhase.recording, 105), isFalse);
    expect(policy.shouldPush(WalkWidgetPhase.recording, 109.9), isFalse);
    expect(policy.shouldPush(WalkWidgetPhase.recording, 110), isTrue);
  });

  test('距离变化以上一次「推送」时的值为准，不是上一次调用', () {
    policy.shouldPush(WalkWidgetPhase.recording, 100);

    // 每次只多 4 米，三次累计 12 米：第三次应该推
    expect(policy.shouldPush(WalkWidgetPhase.recording, 104), isFalse);
    expect(policy.shouldPush(WalkWidgetPhase.recording, 108), isFalse);
    expect(policy.shouldPush(WalkWidgetPhase.recording, 112), isTrue);
  });

  test('站着不动：每 15 秒推一次心跳', () {
    policy.shouldPush(WalkWidgetPhase.recording, 100);

    pass(const Duration(seconds: 14));
    expect(policy.shouldPush(WalkWidgetPhase.recording, 100), isFalse);

    pass(const Duration(seconds: 1));
    expect(policy.shouldPush(WalkWidgetPhase.recording, 100), isTrue);

    pass(const Duration(seconds: 5));
    expect(policy.shouldPush(WalkWidgetPhase.recording, 100), isFalse);
  });

  test('暂停和待开始：状态不变就一直不推，隔多久都一样', () {
    policy.shouldPush(WalkWidgetPhase.paused, 100);
    pass(const Duration(minutes: 30));
    expect(policy.shouldPush(WalkWidgetPhase.paused, 100), isFalse);

    policy.shouldPush(WalkWidgetPhase.idle, 0);
    pass(const Duration(hours: 1));
    expect(policy.shouldPush(WalkWidgetPhase.idle, 0), isFalse);
  });

  test('强制推送之后，紧跟着的同一状态不再重复推', () {
    policy.recordPush(WalkWidgetPhase.recording, 200);

    expect(policy.shouldPush(WalkWidgetPhase.recording, 203), isFalse);
  });

  test('距离反向变化（距离被清零）也算变化', () {
    policy.shouldPush(WalkWidgetPhase.recording, 500);

    expect(policy.shouldPush(WalkWidgetPhase.recording, 0), isTrue);
  });

  test('阈值可以调', () {
    final fine = WalkWidgetPushPolicy(
      minDistanceDeltaM: 2,
      heartbeat: const Duration(seconds: 3),
      clock: () => now,
    );
    fine.shouldPush(WalkWidgetPhase.recording, 0);

    expect(fine.shouldPush(WalkWidgetPhase.recording, 1.9), isFalse);
    expect(fine.shouldPush(WalkWidgetPhase.recording, 2), isTrue);
    pass(const Duration(seconds: 3));
    expect(fine.shouldPush(WalkWidgetPhase.recording, 2), isTrue);
  });
}
