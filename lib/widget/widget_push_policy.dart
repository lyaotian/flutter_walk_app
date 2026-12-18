import 'widget_models.dart';

/// 决定记录中的实时数据要不要推给小组件。
///
/// 定位大约一秒来一个点，每个点都推一次小组件会很浪费，而且系统也会限流。
/// 规则：
/// - 状态变了（开始、暂停、继续、结束）：马上推；
/// - 记录中距离变化达到 [minDistanceDeltaM]：推；
/// - 记录中距离没怎么变，但已经过了 [heartbeat]：推一次。
///   原生靠它判断 App 还活着；很久没有心跳就认为记录已经中断；
/// - 其余情况不推。时长靠小组件自己的计时控件走，不需要频繁推。
class WalkWidgetPushPolicy {
  WalkWidgetPushPolicy({
    this.minDistanceDeltaM = 10,
    this.heartbeat = const Duration(seconds: 15),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final double minDistanceDeltaM;
  final Duration heartbeat;
  final DateTime Function() _clock;

  WalkWidgetPhase? _phase;
  double _distanceM = 0;
  DateTime? _at;

  /// 该不该推。返回 true 时会同时记下这次推送。
  bool shouldPush(WalkWidgetPhase phase, double distanceM) {
    final last = _phase;
    final lastAt = _at;
    final bool push;
    if (last == null || lastAt == null || phase != last) {
      push = true;
    } else if (phase != WalkWidgetPhase.recording) {
      push = false;
    } else {
      push =
          (distanceM - _distanceM).abs() >= minDistanceDeltaM ||
          _clock().difference(lastAt) >= heartbeat;
    }
    if (push) recordPush(phase, distanceM);
    return push;
  }

  /// 强制推送（比如刚读完数据库）时，也要告诉策略，免得紧跟着又推一次。
  void recordPush(WalkWidgetPhase phase, double distanceM) {
    _phase = phase;
    _distanceM = distanceM;
    _at = _clock();
  }
}
