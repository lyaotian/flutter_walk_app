import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/walk_data.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:flutter_walk_app/main.dart';
import 'package:flutter_walk_app/pages/session_detail_page.dart';
import 'package:flutter_walk_app/ui/components/components.dart';
import 'package:flutter_walk_app/ui/replay/canvas_map_adapter.dart';
import 'package:flutter_walk_app/ui/replay/map_adapter.dart';
import 'package:flutter_walk_app/ui/replay/maplibre_live_map.dart';
import 'package:flutter_walk_app/ui/replay/replay_view.dart';
import 'package:material_ui/material_ui.dart';

import '../data/test_support.dart';
import '../support/ui_test_helpers.dart';

WalkData newData() =>
    WalkData.withDatabase(AppDatabase(NativeDatabase.memory()));

WalkMapAdapter canvasMap(WalkPalette p) => CanvasMapAdapter(palette: p);

/// 一次 2 分钟的步行：速度和海拔都有起伏。汇总数字沿用设计稿里的那一次。
Future<int> seedSession(
  WalkData data, {
  int points = 120,
  bool recovered = false,
}) async {
  final start = tokyoTime(2026, 12, 15, 18, 12);
  final id = await data.sessions.startSession(
    startTime: start,
    timezone: tokyo,
    userWeightKg: 68,
  );
  if (points > 0) {
    await data.sessions.appendPoints(id, [
      for (var i = 0; i < points; i++)
        TrackPointData(
          timestamp: start.add(Duration(seconds: i)),
          latitude: 35.670 + i * 1.4 / 111195,
          longitude: 139.704,
          altitudeM: 30 + 10 * math.sin(i / 20),
          speedMps: 1.2 + 0.4 * math.sin(i / 15),
          horizontalAccuracyM: 5,
        ),
    ]);
  }
  final sum = summary(
    distanceM: 4820,
    movingS: 3310,
    totalS: 3504,
    kcal: 264,
    walkM: 4820,
    walkS: 3310,
    gain: 20,
  );
  if (recovered) {
    await data.sessions.recoverSession(id, summary: sum);
  } else {
    await data.sessions.finishSession(
      id,
      endTime: start.add(const Duration(seconds: 3504)),
      summary: sum,
    );
  }
  return id;
}

/// 带一个「打开」按钮的宿主，这样详情页可以正常返回。
class _Host extends StatelessWidget {
  const _Host({
    required this.data,
    required this.sessionId,
    required this.onDeleted,
  });

  final WalkData data;
  final int sessionId;
  final VoidCallback onDeleted;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FilledButton(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SessionDetailPage(
              data: data,
              sessionId: sessionId,
              mapAdapterFactory: canvasMap,
              onDeleted: onDeleted,
            ),
          ),
        ),
        child: const Text('打开'),
      ),
    ),
  );
}

Future<void> openDetail(
  WidgetTester tester,
  WalkData data,
  int id, {
  VoidCallback? onDeleted,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: buildWalkTheme(),
      home: _Host(data: data, sessionId: id, onDeleted: onDeleted ?? () {}),
    ),
  );
  await tester.tap(find.text('打开'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await settle(tester);
}

Future<void> pumpDialog(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() => WalkLiveMap.nativeMapEnabled = false);
  tearDown(() => WalkLiveMap.nativeMapEnabled = true);

  group('内容', () {
    testWidgets('标题、日期、汇总数字和统计格', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!);

        expect(find.text('傍晚步行'), findsOneWidget);
        expect(find.textContaining('12月15日 周二 · 18:12'), findsOneWidget);
        expect(find.byType(WalkReplayView), findsOneWidget);
        expect(find.text('4.82'), findsOneWidget);
        expect(find.text('58:24'), findsOneWidget);
        expect(find.text('55:10'), findsOneWidget);
        expect(find.text("11'27\""), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('卡路里'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('5.2'), findsOneWidget);
        expect(find.text('6.5'), findsOneWidget);
        expect(find.text('20 / 3'), findsOneWidget);
        expect(find.text('264'), findsOneWidget);
        expect(find.text('估算 · 按 68 kg'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('只显示有数据的指标：速度、海拔；没有采集的噪音、步频不显示', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!);

        expect(find.widgetWithText(ChoiceChip, '速度'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, '海拔'), findsOneWidget);
        expect(find.widgetWithText(ChoiceChip, '噪音'), findsNothing);
        expect(find.widgetWithText(ChoiceChip, '步频'), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('切到海拔：标题换成海拔的结论', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!);
        expect(find.textContaining('最高'), findsWidgets);

        await tester.tap(find.widgetWithText(ChoiceChip, '海拔'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.textContaining('相差'), findsOneWidget);
        expect(find.textContaining('接入气压计'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('异常恢复的记录：带「已恢复」标签和说明', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(
          () => seedSession(data, recovered: true),
        );
        await openDetail(tester, data, id!);

        expect(find.text('已恢复'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('被系统关闭后恢复'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('被系统关闭后恢复'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('回放', () {
    testWidgets('点播放变成暂停，再点回到播放', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!);
        expect(find.byIcon(Icons.play_arrow), findsOneWidget);

        await tester.tap(find.byIcon(Icons.play_arrow));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.byIcon(Icons.pause), findsOneWidget);

        await tester.tap(find.byIcon(Icons.pause));
        await tester.pump();
        expect(find.byIcon(Icons.play_arrow), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('没有轨迹可放', () {
    testWidgets('没有定位点：说明原因，汇总照常显示，没有回放', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data, points: 0));
        await openDetail(tester, data, id!);

        expect(find.text('这条记录无法回放轨迹'), findsOneWidget);
        expect(find.textContaining('没有可用的定位点'), findsOneWidget);
        expect(find.byType(WalkReplayView), findsNothing);
        expect(find.text('4.82'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('只有一个定位点：说明点数', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        final id = await tester.runAsync(() => seedSession(data, points: 1));
        await openDetail(tester, data, id!);

        expect(find.textContaining('只有 1 个可用的定位点'), findsOneWidget);
        expect(find.byType(WalkReplayView), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('记录不存在', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await openDetail(tester, data, 9999);

        expect(find.text('这条记录已不存在'), findsOneWidget);
        expect(find.byType(PopupMenuButton<String>), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('删除', () {
    testWidgets('确认后删除、返回上一页、通知刷新', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      var deleted = 0;
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!, onDeleted: () => deleted++);

        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('删除记录'));
        await pumpDialog(tester);
        expect(find.text('删除这条记录？'), findsOneWidget);
        await tester.tap(find.text('删除'));
        await pumpDialog(tester);
        await settle(tester);

        expect(deleted, 1);
        expect(find.text('打开'), findsOneWidget, reason: '已经回到上一页');
        expect(
          await tester.runAsync(() => data.sessions.getSession(id)),
          isNull,
        );
        expect(
          await tester.runAsync(
            () => data.sessions.getTrackPoints(id, includeFiltered: true),
          ),
          isEmpty,
        );
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('取消不删除', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      var deleted = 0;
      try {
        final id = await tester.runAsync(() => seedSession(data));
        await openDetail(tester, data, id!, onDeleted: () => deleted++);

        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('删除记录'));
        await pumpDialog(tester);
        await tester.tap(find.text('取消'));
        await pumpDialog(tester);

        expect(deleted, 0);
        expect(find.byType(WalkReplayView), findsOneWidget);
        expect(
          await tester.runAsync(() => data.sessions.getSession(id)),
          isNotNull,
        );
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });

  group('从历史页进入', () {
    Future<void> pumpApp(WidgetTester tester, WalkData data) async {
      await tester.pumpWidget(
        WalkApp(
          data: data,
          notifications: FakeNotifications(
            status: WalkNotificationStatus.granted,
          ),
          locations: FakeLocations(status: WalkLocationStatus.whileInUse),
          mapAdapterFactory: canvasMap,
        ),
      );
      await settle(tester);
    }

    testWidgets('点记录卡片打开详情，返回后历史还在', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await tester.runAsync(() => seedSession(data));
        await pumpApp(tester, data);

        await tester.tap(find.text('历史'));
        await settle(tester);
        await tester.tap(find.text('傍晚步行'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await settle(tester);

        expect(find.byType(WalkReplayView), findsOneWidget);
        expect(find.text('记录详情与轨迹回放尚未接入'), findsNothing);

        await tester.pageBack();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        expect(find.byType(WalkReplayView), findsNothing);
        expect(find.text('傍晚步行'), findsOneWidget);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });

    testWidgets('在详情页删除：回到历史页，列表里这条没了', (tester) async {
      usePhoneScreen(tester);
      final data = newData();
      try {
        await tester.runAsync(() => seedSession(data));
        await pumpApp(tester, data);

        await tester.tap(find.text('历史'));
        await settle(tester);
        await tester.tap(find.text('傍晚步行'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await settle(tester);

        await tester.tap(find.byType(PopupMenuButton<String>));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        await tester.tap(find.text('删除记录'));
        await pumpDialog(tester);
        await tester.tap(find.text('删除'));
        await pumpDialog(tester);
        await settle(tester);

        expect(find.text('还没有记录'), findsOneWidget);
        expect(find.text('傍晚步行'), findsNothing);
      } finally {
        await tester.runAsync(() => data.close());
      }
    });
  });
}
