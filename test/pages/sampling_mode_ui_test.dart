import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/location/sampling_mode.dart';
import 'package:flutter_walk_app/location/sampling_mode_settings.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/pages/sampling_mode_sheet.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:material_ui/material_ui.dart';

import '../support/ui_test_helpers.dart';

class _FailingStorage implements SamplingModeStorage {
  @override
  Future<String?> read() async => null;

  @override
  Future<void> write(String value) async => throw StateError('磁盘已满');
}

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

Future<void> pumpApp(
  WidgetTester tester,
  WalkData data,
  SamplingModeSettings settings,
) async {
  await tester.pumpWidget(
    WalkApp(
      data: data,
      notifications: FakeNotifications(status: WalkNotificationStatus.granted),
      locations: FakeLocations(status: WalkLocationStatus.whileInUse),
      samplingMode: settings,
    ),
  );
  await settle(tester);
}

/// 等底部面板、对话框的动画走完。
Future<void> pumpAnimations(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

Finder option(String name) => find.byKey(Key('samplingMode_$name'));

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('记录页：按钮显示当前模式，点开选择面板，选中后立即更新并保存', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final storage = MemorySamplingStorage();
    final settings = SamplingModeSettings(storage);
    try {
      await pumpApp(tester, data, settings);
      expect(find.text('标准模式'), findsOneWidget);

      await tester.tap(
        find.byIcon(samplingModeIcon(WalkSamplingMode.standard)),
      );
      await pumpAnimations(tester);
      expect(option('saver'), findsOneWidget);
      expect(option('standard'), findsOneWidget);
      expect(option('precise'), findsOneWidget);
      expect(find.textContaining('下次开始或继续记录时生效'), findsOneWidget);

      await tester.tap(option('saver'));
      await pumpAnimations(tester);

      expect(find.text('省电模式'), findsOneWidget);
      expect(
        find.byIcon(samplingModeIcon(WalkSamplingMode.saver)),
        findsOneWidget,
        reason: '按钮图标跟着换成省电模式的图标',
      );
      expect(find.text('标准模式'), findsNothing);
      expect(settings.mode.name, 'saver');
      expect(storage.value, 'saver');
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('记录页：高精度模式的按钮文字是「高精度」', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final settings = SamplingModeSettings(MemorySamplingStorage());
    try {
      await pumpApp(tester, data, settings);

      await tester.tap(
        find.byIcon(samplingModeIcon(WalkSamplingMode.standard)),
      );
      await pumpAnimations(tester);
      await tester.tap(option('precise'));
      await pumpAnimations(tester);

      expect(find.text('高精度'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('点到面板外面取消：不改模式，也不保存', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final storage = MemorySamplingStorage();
    final settings = SamplingModeSettings(storage);
    try {
      await pumpApp(tester, data, settings);

      await tester.tap(
        find.byIcon(samplingModeIcon(WalkSamplingMode.standard)),
      );
      await pumpAnimations(tester);
      await tester.tapAt(const Offset(180, 40));
      await pumpAnimations(tester);

      expect(option('saver'), findsNothing);
      expect(find.text('标准模式'), findsOneWidget);
      expect(storage.value, isNull);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('保存失败：提示原因，模式保持不变', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final settings = SamplingModeSettings(_FailingStorage());
    try {
      await pumpApp(tester, data, settings);

      await tester.tap(
        find.byIcon(samplingModeIcon(WalkSamplingMode.standard)),
      );
      await pumpAnimations(tester);
      await tester.tap(option('precise'));
      await pumpAnimations(tester);

      expect(find.textContaining('保存采集精度失败'), findsOneWidget);
      expect(find.text('标准模式'), findsOneWidget);
      expect(settings.mode.name, 'standard');
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('设置页：采集精度不再是「后续版本」，改完回到记录页能看到新模式', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final storage = MemorySamplingStorage();
    final settings = SamplingModeSettings(storage);
    try {
      await pumpApp(tester, data, settings);

      await tester.tap(find.byTooltip('设置').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await settle(tester);

      expect(find.text('数据采集'), findsOneWidget);
      expect(find.text('采集精度'), findsOneWidget);
      expect(find.text('标准模式'), findsOneWidget);
      expect(find.textContaining('下次开始或继续记录时生效'), findsOneWidget);

      await tester.tap(find.text('采集精度'));
      await pumpAnimations(tester);
      await tester.tap(option('precise'));
      await pumpAnimations(tester);

      expect(find.text('高精度模式'), findsOneWidget, reason: '设置页的值已更新');
      expect(storage.value, 'precise');

      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('高精度'), findsOneWidget, reason: '记录页的按钮也跟着变');
      expect(
        find.byIcon(samplingModeIcon(WalkSamplingMode.precise)),
        findsOneWidget,
      );
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('不传采集精度存储时用内存默认值，页面照常工作', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.pumpWidget(WalkApp(data: data));
      await settle(tester);

      expect(find.text('标准模式'), findsOneWidget);
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  testWidgets('记录页：按钮图标跟着当前模式一路变化', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    final settings = SamplingModeSettings(MemorySamplingStorage());
    try {
      await pumpApp(tester, data, settings);
      Finder iconOf(WalkSamplingMode m) => find.byIcon(samplingModeIcon(m));
      expect(iconOf(WalkSamplingMode.standard), findsOneWidget);

      var current = WalkSamplingMode.standard;
      for (final next in [
        WalkSamplingMode.saver,
        WalkSamplingMode.precise,
        WalkSamplingMode.standard,
      ]) {
        await tester.tap(iconOf(current));
        await pumpAnimations(tester);
        await tester.tap(option(next.name));
        await pumpAnimations(tester);

        expect(iconOf(next), findsOneWidget, reason: '换成 ${next.name} 的图标');
        expect(iconOf(current), findsNothing, reason: '旧图标不再显示');
        current = next;
      }
    } finally {
      await tester.runAsync(() => data.close());
    }
  });

  test('三个模式的图标各不相同', () {
    final icons = {
      for (final m in WalkSamplingMode.values) samplingModeIcon(m),
    };
    expect(icons, hasLength(WalkSamplingMode.values.length));
  });
}
