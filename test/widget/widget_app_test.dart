import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/domain/time_zone_utils.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';

import '../data/test_support.dart';
import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpApp(
  WidgetTester tester,
  WalkData data,
  FakeWidgetBridge bridge, {
  FakeNotifications? notifications,
}) async {
  await tester.pumpWidget(
    WalkApp(
      data: data,
      notifications:
          notifications ??
          FakeNotifications(status: WalkNotificationStatus.granted),
      locations: FakeLocations(status: WalkLocationStatus.whileInUse),
      widgetBridge: bridge,
    ),
  );
  await settle(tester);
}

Future<void> pumpRoutes(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('启动后把今日概览推给小组件', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await tester.runAsync(() async {
        // 用手机当前时区的「现在」，这样不管测试在哪个时区跑，都算在今天
        final id = await data.sessions.startSession(
          startTime: DateTime.now().toUtc(),
          timezone: deviceTimezoneName(),
          userWeightKg: 68,
        );
        await data.sessions.finishSession(
          id,
          endTime: DateTime.now().toUtc(),
          summary: summary(
            distanceM: 3600,
            movingS: 2520,
            totalS: 2600,
            walkM: 3600,
            walkS: 2520,
          ),
        );
      });

      await pumpApp(tester, data, bridge);

      expect(bridge.updates, isNotEmpty);
      final map = bridge.updates.last.toMap();
      expect(map['phase'], 'idle');
      expect(map['date'], widgetDateKey(DateTime.now()));
      expect(map['todayKm'], '3.60');
      expect(map['todayCount'], 1);
      expect(map['todayDuration'], '42 分');
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('小组件推送失败：App 照常使用', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge()..failUpdates = true;
    try {
      await pumpApp(tester, data, bridge);

      expect(find.text('点击定位获取位置'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('冷启动时带着「开始」指令：直接去检查通知权限并尝试开始', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge(pending: [WalkWidgetAction.start]);
    final notifications = FakeNotifications(
      status: WalkNotificationStatus.granted,
    );
    try {
      await pumpApp(tester, data, bridge, notifications: notifications);
      await settle(tester);

      expect(bridge.pending, isEmpty, reason: '指令被取走了');
      expect(notifications.checks, 1);
      expect(
        await tester.runAsync(() => data.sessions.findUnfinished()),
        isEmpty,
        reason: '测试环境没有定位插件，开始失败后不留下空记录',
      );
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('App 已在运行时点小组件的「开始」：同样去尝试开始', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    final notifications = FakeNotifications(
      status: WalkNotificationStatus.granted,
    );
    try {
      await pumpApp(tester, data, bridge, notifications: notifications);
      expect(notifications.checks, 0);

      bridge.pending.add(WalkWidgetAction.start);
      bridge.fireAvailable();
      await settle(tester);

      expect(notifications.checks, 1);
      expect(bridge.pending, isEmpty);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('没有在记录时收到「暂停」「结束」：什么都不做，也不弹窗', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await pumpApp(tester, data, bridge);

      for (final action in [WalkWidgetAction.pause, WalkWidgetAction.stop]) {
        bridge.pending.add(action);
        bridge.fireAvailable();
        await settle(tester);
      }

      expect(find.text('结束这次步行？'), findsNothing);
      expect(find.text('点击定位获取位置'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('没有指令时通知也不会出错', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await pumpApp(tester, data, bridge);

      bridge.fireAvailable();
      await settle(tester);

      expect(tester.takeException(), isNull);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('在历史页时点小组件：切回记录页', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await pumpApp(tester, data, bridge);
      await tester.tap(find.text('历史'));
      await settle(tester);
      expect(find.text('点击定位获取位置'), findsNothing, reason: '记录页被切走了');

      bridge.pending.add(WalkWidgetAction.pause);
      bridge.fireAvailable();
      await settle(tester);

      expect(find.text('点击定位获取位置'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('正在设置页时点小组件：关掉设置页，回到记录页', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await pumpApp(tester, data, bridge);
      await tester.tap(find.byTooltip('设置').first);
      await pumpRoutes(tester);
      await settle(tester);
      expect(find.text('更多设置（后续版本）'), findsOneWidget);

      bridge.pending.add(WalkWidgetAction.pause);
      bridge.fireAvailable();
      await settle(tester);
      await pumpRoutes(tester);

      expect(find.text('更多设置（后续版本）'), findsNothing);
      expect(find.text('点击定位获取位置'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('传入的小组件通道由调用方管理，App 退出时不替它释放', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final bridge = FakeWidgetBridge();
    try {
      await pumpApp(tester, data, bridge);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();

      expect(bridge.disposed, 0);
      expect(bridge.onActionAvailable, isNull, reason: '记录页退出时摘掉了回调');
    } finally {
      await tester.runAsync(() => data.close());
    }
  });
}
