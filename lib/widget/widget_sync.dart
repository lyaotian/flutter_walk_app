import 'dart:async';

import 'package:flutter/foundation.dart';

import '../data/repo/repositories.dart';
import '../live_activity/live_activity_bridge.dart';
import 'widget_bridge.dart';
import 'widget_models.dart';
import 'widget_push_policy.dart';

/// 把「今日概览」和「实时记录状态」同步给桌面小组件，以及 iOS 的灵动岛 / 锁屏实时活动
/// （[liveActivity]）。两边用同一份快照、同一套节流，互不影响：一边推送失败不耽误另一边。
///
/// - [refreshIdle]：读数据库里今天的概览，并立即推送。App 启动、记录结束、删除记录、
///   清除数据之后调用；
/// - [updateLive]：记录中 / 暂停 / 结束时调用，内部按 [WalkWidgetPushPolicy] 节流。
///
/// 所有推送失败都只打日志，不抛异常，不影响记录。
class WalkWidgetSync {
  WalkWidgetSync({
    required this.bridge,
    required this.stats,
    required this.sessions,
    this.liveActivity,
    DateTime Function()? clock,
    WalkWidgetPushPolicy? policy,
  }) : _clock = clock ?? DateTime.now,
       _policy = policy ?? WalkWidgetPushPolicy(clock: clock) {
    _idle = WalkWidgetIdleData.empty(_clock());
  }

  final WalkWidgetBridge bridge;
  final StatsRepository stats;
  final SessionRepository sessions;

  /// iOS 实时活动。为 null 时不推
  final WalkLiveActivityBridge? liveActivity;
  final DateTime Function() _clock;
  final WalkWidgetPushPolicy _policy;

  late WalkWidgetIdleData _idle;
  WalkWidgetLive _live = WalkWidgetLive.idle;
  int _token = 0;

  /// 当前的今日概览。
  WalkWidgetIdleData get idle => _idle;

  /// 当前的实时状态。
  WalkWidgetLive get live => _live;

  /// 读数据库刷新今日概览，然后推送。读库失败时沿用上一次的数据，仍然推送当前状态。
  Future<void> refreshIdle() async {
    final token = ++_token;
    try {
      final data = await loadWidgetIdleData(stats, sessions, _clock());
      // 又有新的刷新排在后面时，这一次的结果作废
      if (token != _token) return;
      _idle = data;
    } catch (error) {
      debugPrint('读取小组件的今日概览失败：$error');
    }
    await _push();
  }

  /// 更新实时状态；达到推送条件时才真正推。
  void updateLive(WalkWidgetLive live) {
    _live = live;
    if (!_policy.shouldPush(live.phase, live.distanceM)) return;
    unawaited(_pushNow());
  }

  Future<void> _push() async {
    _policy.recordPush(_live.phase, _live.distanceM);
    await _pushNow();
  }

  Future<void> _pushNow() async {
    final snapshot = buildWidgetSnapshot(_idle, _live);
    try {
      await bridge.update(snapshot);
    } catch (error) {
      debugPrint('推送桌面小组件失败：$error');
    }
    final live = liveActivity;
    if (live == null) return;
    try {
      await live.update(snapshot);
    } catch (error) {
      debugPrint('推送实时活动失败：$error');
    }
  }
}
