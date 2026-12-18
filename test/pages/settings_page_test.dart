import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/location/sampling_mode_settings.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/pages/settings_page.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:material_ui/material_ui.dart';

import '../data/test_support.dart';
import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpSettings(
  WidgetTester tester,
  WalkData data, {
  FakeNotifications? notifications,
  FakeLocations? locations,
  VoidCallback? onChanged,
  SamplingModeSettings? samplingMode,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildWalkTheme(),
      home: SettingsPage(
        data: data,
        notifications:
            notifications ??
            FakeNotifications(status: WalkNotificationStatus.granted),
        locations:
            locations ?? FakeLocations(status: WalkLocationStatus.whileInUse),
        samplingMode:
            samplingMode ?? SamplingModeSettings(MemorySamplingStorage()),
        onDataChanged: onChanged ?? () {},
      ),
    ),
  );
  await settle(tester);
}

/// 等对话框的动画走完。
Future<void> pumpDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  group('个人资料', () {
    testWidgets('还没有资料：提示设置体重，并说明按默认体重估算', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        expect(find.text('还没有设置体重'), findsOneWidget);
        expect(find.textContaining('60 kg'), findsOneWidget);
        expect(find.text('设置体重'), findsOneWidget);
        expect(find.textContaining('0 条记录'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('填写体重后保存到数据库，页面立刻显示', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        await tester.tap(find.text('设置体重'));
        await pumpDialog(tester);
        await tester.enterText(find.byKey(const Key('weightField')), '68.5');
        await tester.tap(find.text('保存'));
        await pumpDialog(tester);
        await settle(tester);

        expect(find.text('68.5 kg'), findsOneWidget);
        expect(find.text('还没有设置体重'), findsNothing);
        final saved = await tester.runAsync(() => data.profile.get());
        expect(saved!.weightKg, 68.5);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('体重超出范围：显示错误，对话框保持打开，不保存', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        await tester.tap(find.text('设置体重'));
        await pumpDialog(tester);
        await tester.enterText(find.byKey(const Key('weightField')), '5');
        await tester.tap(find.text('保存'));
        await tester.pump();

        expect(find.textContaining('体重应在'), findsOneWidget);
        expect(find.byKey(const Key('weightField')), findsOneWidget);
        expect(await tester.runAsync(() => data.profile.get()), isNull);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('体重留空：提示必填', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        await tester.tap(find.text('设置体重'));
        await pumpDialog(tester);
        await tester.tap(find.text('保存'));
        await tester.pump();

        expect(find.text('请填写体重'), findsOneWidget);
        expect(await tester.runAsync(() => data.profile.get()), isNull);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('取消不保存', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        await tester.tap(find.text('设置体重'));
        await pumpDialog(tester);
        await tester.enterText(find.byKey(const Key('weightField')), '70');
        await tester.tap(find.text('取消'));
        await pumpDialog(tester);

        expect(find.byKey(const Key('weightField')), findsNothing);
        expect(await tester.runAsync(() => data.profile.get()), isNull);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('已有资料：显示全部四项；清空身高保存后真的清掉，其他设置保留', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await tester.runAsync(
          () => data.profile.save(
            const UserProfileData(
              weightKg: 68,
              heightCm: 172,
              age: 34,
              sex: Sex.male,
              noiseEnabled: true,
            ),
          ),
        );
        await pumpSettings(tester, data);

        expect(find.text('68 kg'), findsOneWidget);
        expect(find.text('172 cm'), findsOneWidget);
        expect(find.text('34 岁'), findsOneWidget);
        expect(find.text('男'), findsOneWidget);

        await tester.tap(find.text('编辑个人资料'));
        await pumpDialog(tester);
        await tester.enterText(find.byKey(const Key('heightField')), '');
        await tester.tap(find.text('保存'));
        await pumpDialog(tester);
        await settle(tester);

        final saved = (await tester.runAsync(() => data.profile.get()))!;
        expect(saved.heightCm, isNull);
        expect(saved.age, 34);
        expect(saved.sex, Sex.male);
        expect(saved.noiseEnabled, isTrue, reason: '编辑资料不应该改掉噪音开关');
        expect(find.text('172 cm'), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('权限状态', () {
    testWidgets('通知未授权：点「允许」弹出系统授权，授权后变成已允许', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      final notifications = FakeNotifications(
        status: WalkNotificationStatus.denied,
        afterRequest: WalkNotificationStatus.granted,
      );
      try {
        await pumpSettings(
          tester,
          data,
          notifications: notifications,
          locations: FakeLocations(status: WalkLocationStatus.whileInUse),
        );

        expect(find.text('允许'), findsOneWidget);
        expect(find.text('已允许'), findsOneWidget, reason: '位置已授权');

        await tester.tap(find.text('允许'));
        await tester.pump();
        await settle(tester);

        expect(notifications.requests, 1);
        expect(find.text('允许'), findsNothing);
        expect(find.text('已允许'), findsNWidgets(2));
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('位置被永久拒绝：显示原因，点「去设置」打开系统设置', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      final locations = FakeLocations(
        status: WalkLocationStatus.permanentlyDenied,
      );
      try {
        await pumpSettings(tester, data, locations: locations);

        expect(find.text('已被拒绝，需要在系统设置里允许'), findsOneWidget);
        await tester.tap(find.text('去设置'));
        await tester.pump();

        expect(locations.settingsOpened, 1);
        expect(locations.requests, 0, reason: '永久拒绝后系统不会再弹窗');
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('设备定位服务关着：给出对应提示', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(
          tester,
          data,
          locations: FakeLocations(status: WalkLocationStatus.serviceOff),
        );

        expect(find.text('设备的定位服务已关闭'), findsOneWidget);
        expect(find.text('去设置'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('清除数据', () {
    testWidgets('没有记录时不能点', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await pumpSettings(tester, data);

        expect(find.text('没有可清除的记录'), findsOneWidget);
        await tester.tap(find.text('清除所有记录'));
        await pumpDialog(tester);
        expect(find.text('清除所有记录？'), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('确认后清除，并通知其他页面刷新', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      var changed = 0;
      try {
        await tester.runAsync(
          () => addFinishedSession(
            fixtureOf(data),
            start: tokyoTime(2026, 12, 15, 8),
          ),
        );
        await pumpSettings(tester, data, onChanged: () => changed++);
        expect(find.textContaining('1 条记录'), findsOneWidget);

        await tester.tap(find.text('清除所有记录'));
        await pumpDialog(tester);
        expect(find.text('清除所有记录？'), findsOneWidget);
        await tester.tap(find.text('清除'));
        await pumpDialog(tester);
        await settle(tester);

        expect(find.text('没有可清除的记录'), findsOneWidget);
        expect(changed, 1);
        expect(
          await tester.runAsync(() => data.sessions.listSessions()),
          isEmpty,
        );
        expect(
          await tester.runAsync(() => data.stats.daily(day(2026, 12, 15))),
          isNull,
        );
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('取消不清除', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      var changed = 0;
      try {
        await tester.runAsync(
          () => addFinishedSession(
            fixtureOf(data),
            start: tokyoTime(2026, 12, 15, 8),
          ),
        );
        await pumpSettings(tester, data, onChanged: () => changed++);

        await tester.tap(find.text('清除所有记录'));
        await pumpDialog(tester);
        await tester.tap(find.text('取消'));
        await pumpDialog(tester);
        await settle(tester);

        expect(changed, 0);
        expect(
          await tester.runAsync(() => data.sessions.listSessions()),
          hasLength(1),
        );
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('有没结束的记录时：提示先结束，不清除', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await tester.runAsync(() async {
          await addFinishedSession(
            fixtureOf(data),
            start: tokyoTime(2026, 12, 14, 8),
          );
          await data.sessions.startSession(
            startTime: tokyoTime(2026, 12, 15, 8),
            timezone: tokyo,
            userWeightKg: 68,
          );
        });
        await pumpSettings(tester, data);

        await tester.tap(find.text('清除所有记录'));
        await pumpDialog(tester);

        expect(find.text('现在不能清除'), findsOneWidget);
        expect(find.text('清除所有记录？'), findsNothing);
        await tester.tap(find.text('知道了'));
        await pumpDialog(tester);

        expect(
          await tester.runAsync(() => data.sessions.listSessions()),
          hasLength(1),
        );
        expect(
          await tester.runAsync(() => data.sessions.findUnfinished()),
          hasLength(1),
        );
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  testWidgets('还没开发的功能灰色列在底部，标明后续版本', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await pumpSettings(tester, data);
      await tester.scrollUntilVisible(
        find.text('导出数据'),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('更多设置（后续版本）'), findsOneWidget);
      expect(find.text('导出数据'), findsOneWidget);
      expect(find.text('后续版本'), findsWidgets);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('记录、历史、统计三页的设置按钮都能打开设置页', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.pumpWidget(
        WalkApp(
          data: data,
          notifications: FakeNotifications(
            status: WalkNotificationStatus.granted,
          ),
          locations: FakeLocations(status: WalkLocationStatus.whileInUse),
        ),
      );
      await settle(tester);

      Future<void> openAndBack() async {
        await tester.tap(find.byTooltip('设置').first);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await settle(tester);
        expect(find.text('更多设置（后续版本）'), findsOneWidget);
        await tester.pageBack();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
      }

      await openAndBack(); // 记录页

      await tester.tap(find.text('历史'));
      await settle(tester);
      await openAndBack();

      await tester.tap(find.text('统计'));
      await settle(tester);
      await openAndBack();
    } finally {
      await tester.runAsync(() => data.close());
    }
  });
}
