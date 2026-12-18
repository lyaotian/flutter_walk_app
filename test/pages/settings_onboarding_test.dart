import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/battery_optimization.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/location/sampling_mode_settings.dart';
import 'package:flutter_walk_app/pages/settings_page.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/components/weight_ruler.dart';
import 'package:material_ui/material_ui.dart';

import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpSettings(
  WidgetTester tester,
  WalkData data, {
  FakeBattery? battery,
}) async {
  usePhoneScreen(tester);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildWalkTheme(),
      home: SettingsPage(
        data: data,
        notifications: FakeNotifications(status: WalkNotificationStatus.granted),
        locations: FakeLocations(status: WalkLocationStatus.whileInUse),
        samplingMode: SamplingModeSettings(MemorySamplingStorage()),
        onDataChanged: () {},
        battery: battery,
      ),
    ),
  );
  await settle(tester);
}

Future<void> pumpRoute(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  testWidgets('电池优化受限：权限状态里显示，点「允许」请求一次', (tester) async {
    final data = newData();
    final battery = FakeBattery(
      status: WalkBatteryStatus.restricted,
      afterRequest: WalkBatteryStatus.unrestricted,
    );
    try {
      await pumpSettings(tester, data, battery: battery);

      expect(find.text('电池优化'), findsOneWidget);
      expect(find.textContaining('受系统省电限制'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.ancestor(
            of: find.text('电池优化'),
            matching: find.byType(WalkSettingsTile),
          ),
          matching: find.text('允许'),
        ),
      );
      await settle(tester);

      expect(battery.requests, 1);
      expect(find.textContaining('不受限制'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('不支持电池优化（iOS 等）：不显示这一行', (tester) async {
    final data = newData();
    try {
      await pumpSettings(
        tester,
        data,
        battery: FakeBattery(status: WalkBatteryStatus.unsupported),
      );

      expect(find.text('电池优化'), findsNothing);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('重新查看使用引导：走完回到设置，体重已更新', (tester) async {
    final data = newData();
    try {
      await pumpSettings(
        tester,
        data,
        battery: FakeBattery(status: WalkBatteryStatus.unrestricted),
      );

      await tester.scrollUntilVisible(find.text('重新查看使用引导'), 200);
      await tester.tap(find.text('重新查看使用引导'));
      await pumpRoute(tester);
      await settle(tester);
      expect(find.text('开始之前，先说明要用到哪些权限'), findsOneWidget);

      await tester.tap(find.text('下一步'));
      await settle(tester);
      await tester.drag(find.byType(WalkWeightRuler), const Offset(-100, 0));
      await tester.pump();
      final shown = double.parse(
        tester.widget<Text>(find.byKey(const Key('onboardingWeight'))).data!,
      );
      expect(shown, greaterThan(60));
      await tester.tap(find.text('下一步'));
      await settle(tester);
      await tester.tap(find.text('完成'));
      await pumpRoute(tester);
      await settle(tester);

      expect(find.text('开始之前，先说明要用到哪些权限'), findsNothing);
      expect(find.text('设置'), findsWidgets);
      final profile = await tester.runAsync(() => data.profile.get());
      expect(profile!.weightKg, shown);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });
}
