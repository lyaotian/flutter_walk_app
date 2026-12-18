import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';

import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

/// 在指定平台上打开 App，点「开始」，然后收尾。
/// debugDefaultTargetPlatformOverride 必须在测试结束前改回 null，否则测试框架会报错。
Future<void> startOn(
  WidgetTester tester,
  TargetPlatform platform,
  FakeNotifications notifications,
  Future<void> Function(WalkData data) verify,
) async {
  usePhoneScreen(tester);
  debugDefaultTargetPlatformOverride = platform;
  final data = newData();
  try {
    await tester.pumpWidget(
      WalkApp(
        data: data,
        notifications: notifications,
        locations: FakeLocations(status: WalkLocationStatus.whileInUse),
        widgetBridge: FakeWidgetBridge(),
      ),
    );
    await settle(tester);
    await verify(data);
  } finally {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    await tester.runAsync(() => data.close());
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('iPhone 上记录页底部写的是 iPhone GPS', (tester) async {
    await startOn(
      tester,
      TargetPlatform.iOS,
      FakeNotifications(status: WalkNotificationStatus.granted),
      (_) async {
        expect(find.text('iPhone GPS · 地图数据通过网络加载'), findsOneWidget);
      },
    );
  });

  testWidgets('iPhone 上点开始：不检查通知权限，直接去开始定位', (tester) async {
    final notifications = FakeNotifications(
      status: WalkNotificationStatus.denied,
    );
    await startOn(tester, TargetPlatform.iOS, notifications, (data) async {
      await tester.tap(find.byType(WalkRecordFab));
      await settle(tester);

      expect(notifications.checks, 0);
      expect(notifications.requests, 0);
      expect(find.text('通知已关闭'), findsNothing);
      expect(find.textContaining('仅支持'), findsNothing);
      expect(
        await tester.runAsync(() => data.sessions.findUnfinished()),
        isEmpty,
        reason: '测试环境没有定位插件，开始失败后不留下空记录',
      );
    });
  });

  testWidgets('Android 上点开始：照旧先检查通知权限', (tester) async {
    final notifications = FakeNotifications(
      status: WalkNotificationStatus.granted,
    );
    await startOn(tester, TargetPlatform.android, notifications, (_) async {
      await tester.tap(find.byType(WalkRecordFab));
      await settle(tester);

      expect(notifications.checks, 1);
    });
  });

  testWidgets('其他平台（如 macOS）：提示只支持 Android 和 iPhone', (tester) async {
    final notifications = FakeNotifications(
      status: WalkNotificationStatus.granted,
    );
    await startOn(tester, TargetPlatform.macOS, notifications, (_) async {
      await tester.tap(find.byType(WalkRecordFab));
      await settle(tester);

      expect(find.text('GPS 实时记录目前仅支持 Android 和 iPhone'), findsOneWidget);
      expect(notifications.checks, 0);
    });
  });
}
