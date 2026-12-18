/// 界面测试共用的工具：手机尺寸、等待数据库、假的权限实现。
library;

import 'dart:ui' show Size, VoidCallback;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/battery_optimization.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/widget/widget_bridge.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';

import '../data/test_support.dart';

/// 把测试屏幕设成手机大小（360×800 逻辑像素）。
void usePhoneScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(1080, 2400);
  addTearDown(tester.view.reset);
}

/// 数据库在真实的异步环境里读写，所以先让真实时间走一会儿，再让界面刷新。
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 把 WalkData 包成 DbFixture，复用 test_support 里的造数据函数。
DbFixture fixtureOf(WalkData data) => DbFixture(
  sessions: data.sessions,
  gait: data.gait,
  stats: data.stats,
  profile: data.profile,
  close: data.close,
);

/// 假的通知权限：记录调用次数，请求后变成 [afterRequest]。
class FakeNotifications implements WalkNotificationPermission {
  FakeNotifications({required this.status, this.afterRequest});

  WalkNotificationStatus status;
  final WalkNotificationStatus? afterRequest;
  int checks = 0;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<WalkNotificationStatus> check() async {
    checks++;
    return status;
  }

  @override
  Future<WalkNotificationStatus> request() async {
    requests++;
    status = afterRequest ?? status;
    return status;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// 假的位置权限。
class FakeLocations implements WalkLocationPermission {
  FakeLocations({required this.status, this.afterRequest});

  WalkLocationStatus status;
  final WalkLocationStatus? afterRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<WalkLocationStatus> check() async => status;

  @override
  Future<WalkLocationStatus> request() async {
    requests++;
    status = afterRequest ?? status;
    return status;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

/// 假的小组件通道：记录推送的快照，并可以预置「小组件按钮留下的指令」。
class FakeWidgetBridge implements WalkWidgetBridge {
  FakeWidgetBridge({List<WalkWidgetAction> pending = const []})
    : pending = List<WalkWidgetAction>.of(pending);

  final List<WalkWidgetSnapshot> updates = <WalkWidgetSnapshot>[];
  final List<WalkWidgetAction> pending;

  /// 为 true 时，update 抛异常，用来验证推送失败不影响记录
  bool failUpdates = false;
  int disposed = 0;

  @override
  VoidCallback? onActionAvailable;

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {
    if (failUpdates) throw StateError('推送失败');
    updates.add(snapshot);
  }

  @override
  Future<WalkWidgetAction?> takePendingAction() async =>
      pending.isEmpty ? null : pending.removeAt(0);

  /// 模拟原生通知「有新指令」。
  void fireAvailable() => onActionAvailable?.call();

  @override
  void dispose() => disposed++;
}

/// 假的电池优化：记录调用次数，请求后变成 [afterRequest]。
class FakeBattery implements WalkBatteryOptimization {
  FakeBattery({required this.status, this.afterRequest});

  WalkBatteryStatus status;
  final WalkBatteryStatus? afterRequest;
  int checks = 0;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<WalkBatteryStatus> check() async {
    checks++;
    return status;
  }

  @override
  Future<WalkBatteryStatus> request() async {
    requests++;
    status = afterRequest ?? status;
    return status;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}
