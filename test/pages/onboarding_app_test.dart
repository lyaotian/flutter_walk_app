import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/battery_optimization.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/onboarding/onboarding_settings.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';

import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpApp(
  WidgetTester tester,
  WalkData data,
  OnboardingSettings onboarding,
) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    WalkApp(
      data: data,
      notifications: FakeNotifications(status: WalkNotificationStatus.granted),
      locations: FakeLocations(status: WalkLocationStatus.whileInUse),
      battery: FakeBattery(status: WalkBatteryStatus.unrestricted),
      widgetBridge: FakeWidgetBridge(),
      onboarding: onboarding,
    ),
  );
  await settle(tester);
}

Future<void> closeApp(WidgetTester tester, WalkData data) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  await tester.runAsync(() => data.close());
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('第一次打开：先走引导，填的体重存进数据库，完成后进入记录页并记住', (tester) async {
    final data = newData();
    final storage = MemoryOnboardingStorage();
    try {
      await pumpApp(tester, data, OnboardingSettings(storage));

      expect(find.text('开始之前，先说明要用到哪些权限'), findsOneWidget);
      expect(find.text('点击定位获取位置'), findsNothing);

      await tester.tap(find.text('下一步'));
      await settle(tester);
      await tester.tap(find.text('下一步'));
      await settle(tester);
      await tester.tap(find.text('完成'));
      await settle(tester);

      expect(find.text('点击定位获取位置'), findsOneWidget);
      expect(storage.value, kOnboardingVersion);
      final profile = await tester.runAsync(() => data.profile.get());
      expect(profile!.weightKg, 60);
    } finally {
      await closeApp(tester, data);
    }
  });

  testWidgets('已经看过引导：直接进入记录页', (tester) async {
    final data = newData();
    final settings = OnboardingSettings(
      MemoryOnboardingStorage(kOnboardingVersion),
    );
    try {
      await settings.load();
      await pumpApp(tester, data, settings);

      expect(find.text('开始之前，先说明要用到哪些权限'), findsNothing);
      expect(find.text('点击定位获取位置'), findsOneWidget);
    } finally {
      await closeApp(tester, data);
    }
  });
}
