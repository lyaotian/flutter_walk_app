import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/models.dart';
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

/// 造一条没结束的记录：最后一个点在 [lastPointAgo] 之前。
Future<int> addUnfinished(
  WalkData data, {
  required Duration lastPointAgo,
  int points = 60,
}) async {
  // 点的时间跨度是 points - 1 秒，让最后一个点正好落在 lastPointAgo 之前
  final start = DateTime.now().toUtc().subtract(
    lastPointAgo + Duration(seconds: points - 1),
  );
  final id = await data.sessions.startSession(
    startTime: start,
    timezone: deviceTimezoneName(),
    userWeightKg: 68,
  );
  if (points > 0) {
    await data.sessions.appendPoints(id, makePoints(start, count: points));
  }
  return id;
}

Future<FakeWidgetBridge> pumpApp(WidgetTester tester, WalkData data) async {
  final bridge = FakeWidgetBridge();
  await tester.pumpWidget(
    WalkApp(
      data: data,
      notifications: FakeNotifications(status: WalkNotificationStatus.granted),
      locations: FakeLocations(status: WalkLocationStatus.whileInUse),
      widgetBridge: bridge,
    ),
  );
  await settle(tester);
  return bridge;
}

/// 先把界面卸载（取消记录页里的定时器），再关数据库。
Future<void> teardownApp(WidgetTester tester, WalkData data) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  await tester.runAsync(() => data.close());
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  testWidgets('中断不久：三个选项（继续记录 / 保存 / 丢弃）', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(minutes: 10)),
      );

      await pumpApp(tester, data);

      expect(find.text('上次的步行没有正常结束'), findsOneWidget);
      expect(find.text('继续记录'), findsOneWidget);
      expect(find.text('保存'), findsOneWidget);
      expect(find.text('丢弃'), findsOneWidget);
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('选「继续记录」：回到记录页，停在已暂停，时长和距离是接着的', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    late int id;
    try {
      id = (await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(minutes: 10)),
      ))!;
      final bridge = await pumpApp(tester, data);

      await tester.tap(find.text('继续记录'));
      await settle(tester);

      expect(find.text('上次的步行没有正常结束'), findsNothing);
      expect(find.text('00:59'), findsWidgets, reason: '59 秒的轨迹');
      final unfinished = (await tester.runAsync(
        () => data.sessions.findUnfinished(),
      ))!;
      expect(unfinished.single.id, id);
      expect(unfinished.single.status, SessionStatus.paused);
      final last = bridge.updates.last;
      expect(last.phase, WalkWidgetPhase.paused);
      expect(last.liveKm, '0.08');
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('选「保存」：记录变成已恢复，进统计', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    late int id;
    try {
      id = (await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(minutes: 10)),
      ))!;
      await pumpApp(tester, data);

      await tester.tap(find.text('保存'));
      await settle(tester);

      expect(
        await tester.runAsync(() => data.sessions.findUnfinished()),
        isEmpty,
      );
      final saved = (await tester.runAsync(
        () => data.sessions.getSession(id),
      ))!;
      expect(saved.status, SessionStatus.recovered);
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('选「丢弃」：记录删除', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    late int id;
    try {
      id = (await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(minutes: 10)),
      ))!;
      await pumpApp(tester, data);

      await tester.tap(find.text('丢弃'));
      await settle(tester);

      expect(await tester.runAsync(() => data.sessions.getSession(id)), isNull);
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('点到对话框外：什么都不做，记录留到下次再问', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(minutes: 10)),
      );
      await pumpApp(tester, data);

      await tester.tapAt(const Offset(5, 5));
      await settle(tester);

      expect(find.text('上次的步行没有正常结束'), findsNothing);
      expect(
        await tester.runAsync(() => data.sessions.findUnfinished()),
        hasLength(1),
      );
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('中断超过 3 小时：只有保存 / 丢弃，不能继续', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.runAsync(
        () => addUnfinished(data, lastPointAgo: const Duration(hours: 4)),
      );

      await pumpApp(tester, data);

      expect(find.text('上次的步行没有正常结束'), findsOneWidget);
      expect(find.text('保存记录'), findsOneWidget);
      expect(find.text('丢弃'), findsOneWidget);
      expect(find.text('继续记录'), findsNothing);
    } finally {
      await teardownApp(tester, data);
    }
  });

  testWidgets('一个点都没有：直接丢掉，不弹窗', (tester) async {
    usePhoneScreen(tester);
    final data = newData();
    try {
      await tester.runAsync(
        () => addUnfinished(
          data,
          lastPointAgo: const Duration(minutes: 1),
          points: 0,
        ),
      );

      await pumpApp(tester, data);

      expect(find.text('上次的步行没有正常结束'), findsNothing);
      expect(
        await tester.runAsync(() => data.sessions.findUnfinished()),
        isEmpty,
      );
    } finally {
      await teardownApp(tester, data);
    }
  });
}
