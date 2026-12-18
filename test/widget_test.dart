import 'dart:ui' show Size;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/repo/repositories.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:material_ui/material_ui.dart' show AlertDialog;

/// 种一条已结束的记录：2025-03-10 东京 18:12 开始，4.82 km。
/// 日期固定在过去，避免和「今天」重合导致断言随日期变化。
Future<void> _seed(WalkData data) async {
  final start = DateTime.utc(2025, 3, 10, 9, 12);
  final id = await data.sessions.startSession(
    startTime: start,
    timezone: 'Asia/Tokyo',
    userWeightKg: 68,
  );
  await data.sessions.finishSession(
    id,
    endTime: start.add(const Duration(seconds: 3504)),
    summary: const SessionSummary(
      movingDurationS: 3310,
      totalDurationS: 3504,
      distanceM: 4820,
      avgSpeedMps: 1.456,
      maxSpeedMps: 1.8,
      elevationGainM: 20,
      elevationLossM: 18,
      caloriesKcal: 264,
      walkDurationS: 3310,
      runDurationS: 0,
      walkDistanceM: 4820,
      runDistanceM: 0,
    ),
  );
}

/// 数据库在真实的异步环境里读写，所以先让真实时间走一会儿，再让界面刷新。
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// 把测试屏幕设成手机大小（360×800 逻辑像素）。
/// 默认的 800×600 太宽：月历格子是正方形，会把后面的内容挤出屏幕，
/// 而 ListView 只构建屏幕附近的内容，find.text 就找不到。
void _usePhoneScreen(WidgetTester tester) {
  tester.view.devicePixelRatio = 3;
  tester.view.physicalSize = const Size(1080, 2400);
  addTearDown(tester.view.reset);
}

/// 假的通知权限：记录被调用的次数，并返回预设的结果。
class _FakeNotifications implements WalkNotificationPermission {
  _FakeNotifications({
    required this.current,
    WalkNotificationStatus? afterRequest,
  }) : afterRequest = afterRequest ?? current;

  final WalkNotificationStatus current;
  final WalkNotificationStatus afterRequest;
  int checks = 0;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<WalkNotificationStatus> check() async {
    checks++;
    return current;
  }

  @override
  Future<WalkNotificationStatus> request() async {
    requests++;
    return afterRequest;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('打开后在记录页；历史页显示数据库里的记录；统计页能打开', (tester) async {
    _usePhoneScreen(tester);
    final data = WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));
    try {
      await tester.runAsync(() => _seed(data));
      await tester.pumpWidget(WalkApp(data: data));
      await _settle(tester);

      expect(find.text('今天已走 0.00 km'), findsOneWidget);
      expect(find.text('今天还没有记录'), findsOneWidget);
      expect(find.text('点击定位获取位置'), findsOneWidget);
      expect(find.text('Android GPS · 地图数据通过网络加载'), findsOneWidget);

      await tester.tap(find.text('历史'));
      await _settle(tester);
      expect(find.text('傍晚步行'), findsOneWidget);
      expect(find.text('2025年3月'), findsOneWidget);
      expect(find.text('4.82'), findsOneWidget);

      await tester.tap(find.text('统计'));
      await _settle(tester);
      expect(find.text('统计'), findsWidgets);
      // 默认显示当前月，种的记录在 2025 年，所以这个月没有记录
      expect(find.text('这个月没有记录'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('数据库是空的：历史页提示还没有记录', (tester) async {
    _usePhoneScreen(tester);
    final data = WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));
    try {
      await tester.pumpWidget(WalkApp(data: data));
      await _settle(tester);

      await tester.tap(find.text('历史'));
      await _settle(tester);

      expect(find.text('还没有记录'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('点开始：不弹确认框，直接去检查通知权限并开始', (tester) async {
    _usePhoneScreen(tester);
    final data = WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));
    final notifications = _FakeNotifications(
      current: WalkNotificationStatus.granted,
    );
    try {
      await tester.pumpWidget(
        WalkApp(data: data, notifications: notifications),
      );
      await _settle(tester);

      await tester.tap(find.byType(WalkRecordFab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('开始记录位置？'), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);
      expect(notifications.checks, 1, reason: '点开始后直接走到了通知权限检查');
      expect(notifications.requests, 0, reason: '已授权，不需要再请求');

      // 测试环境没有真实的定位插件，开始会失败并提示，这里等它收尾
      await _settle(tester);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('通知权限被拒绝：说明后果，点「去设置」打开系统设置且不开始记录', (tester) async {
    _usePhoneScreen(tester);
    final data = WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));
    final notifications = _FakeNotifications(
      current: WalkNotificationStatus.denied,
    );
    try {
      await tester.pumpWidget(
        WalkApp(data: data, notifications: notifications),
      );
      await _settle(tester);

      await tester.tap(find.byType(WalkRecordFab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // 先弹系统授权（假的实现直接返回「仍被拒绝」），再弹我们的说明
      expect(notifications.requests, 1);
      expect(find.text('通知已关闭'), findsOneWidget);
      expect(find.textContaining('通知栏不会显示'), findsOneWidget);

      await tester.tap(find.text('去设置'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(notifications.settingsOpened, 1);
      expect(find.text('通知已关闭'), findsNothing);
      final unfinished = await tester.runAsync(
        () => data.sessions.findUnfinished(),
      );
      expect(unfinished, isEmpty, reason: '去设置时不应该已经开始记录');
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('通知权限被永久拒绝：不再弹系统授权，直接说明', (tester) async {
    _usePhoneScreen(tester);
    final data = WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));
    final notifications = _FakeNotifications(
      current: WalkNotificationStatus.permanentlyDenied,
    );
    try {
      await tester.pumpWidget(
        WalkApp(data: data, notifications: notifications),
      );
      await _settle(tester);

      await tester.tap(find.byType(WalkRecordFab));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(notifications.requests, 0, reason: '永久拒绝后系统不会再弹窗');
      expect(find.text('通知已关闭'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });
}
