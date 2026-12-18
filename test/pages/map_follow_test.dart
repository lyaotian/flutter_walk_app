import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:flutter_walk_app/ui/replay/map_follow_mode.dart';

import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpWith(
  WidgetTester tester,
  WalkData data,
  WalkLocationStatus status,
) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    WalkApp(
      data: data,
      notifications: FakeNotifications(status: WalkNotificationStatus.granted),
      locations: FakeLocations(status: status),
      widgetBridge: FakeWidgetBridge(),
    ),
  );
  await settle(tester);
}

Future<void> closeApp(WidgetTester tester, WalkData data) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  await tester.runAsync(() => data.close());
}

WalkLiveMap liveMap(WidgetTester tester) =>
    tester.widget<WalkLiveMap>(find.byType(WalkLiveMap));

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('已有定位权限：显示「我的位置」，定位按钮按谷歌地图的方式切换', (tester) async {
    final data = newData();
    try {
      await pumpWith(tester, data, WalkLocationStatus.whileInUse);

      expect(liveMap(tester).showUserLocation, isTrue);
      expect(liveMap(tester).followMode, WalkMapFollowMode.free);
      expect(find.byTooltip('回到我的位置'), findsOneWidget);

      await tester.tap(find.byTooltip('回到我的位置'));
      await tester.pump();
      expect(liveMap(tester).followMode, WalkMapFollowMode.follow);
      expect(find.byTooltip('按朝向旋转地图'), findsOneWidget);

      await tester.tap(find.byTooltip('按朝向旋转地图'));
      await tester.pump();
      expect(liveMap(tester).followMode, WalkMapFollowMode.followHeading);
      expect(find.byTooltip('恢复北朝上'), findsOneWidget);

      await tester.tap(find.byTooltip('恢复北朝上'));
      await tester.pump();
      expect(liveMap(tester).followMode, WalkMapFollowMode.follow);
    } finally {
      await closeApp(tester, data);
    }
  });

  testWidgets('地图报告跟随被取消（用户拖了地图）：按钮回到「回到我的位置」', (tester) async {
    final data = newData();
    try {
      await pumpWith(tester, data, WalkLocationStatus.whileInUse);
      await tester.tap(find.byTooltip('回到我的位置'));
      await tester.pump();

      liveMap(tester).onFollowModeChanged!(WalkMapFollowMode.free);
      await tester.pump();

      expect(liveMap(tester).followMode, WalkMapFollowMode.free);
      expect(find.byTooltip('回到我的位置'), findsOneWidget);
    } finally {
      await closeApp(tester, data);
    }
  });

  testWidgets('还没有定位权限：不显示「我的位置」，按钮仍是原来的「定位」', (tester) async {
    final data = newData();
    try {
      await pumpWith(tester, data, WalkLocationStatus.denied);

      expect(liveMap(tester).showUserLocation, isFalse);
      expect(find.byTooltip('定位'), findsOneWidget);
      expect(find.byTooltip('回到我的位置'), findsNothing);

      // 点了会去请求定位（测试环境没有定位插件，会失败并提示），跟随方式不变
      await tester.tap(find.byTooltip('定位'));
      await settle(tester);

      expect(liveMap(tester).followMode, WalkMapFollowMode.free);
    } finally {
      await closeApp(tester, data);
    }
  });
}
