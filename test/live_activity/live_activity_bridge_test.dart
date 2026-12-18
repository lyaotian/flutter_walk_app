import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/live_activity/live_activity_bridge.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/live_activity');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final recording = buildWidgetSnapshot(
    WalkWidgetIdleData.empty(DateTime(2026, 12, 18)),
    const WalkWidgetLive(
      phase: WalkWidgetPhase.recording,
      distanceM: 2360,
      elapsed: Duration(minutes: 27, seconds: 48),
      speedKmh: 5.4,
      gpsLabel: '±5 m',
    ),
  );

  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('通道名和 Swift 里的 WalkLiveActivityChannel.name 一致', () {
    expect(
      MethodChannelWalkLiveActivityBridge.channelName,
      'org.eu.lyaotian.flutter_walk_app/live_activity',
    );
  });

  test('把快照原样交给原生：Swift 按这些键读取', () async {
    MethodCall? received;
    messenger.setMockMethodCallHandler(channel, (call) async {
      received = call;
      return null;
    });

    await MethodChannelWalkLiveActivityBridge(
      channel: channel,
      enabled: true,
    ).update(recording);

    expect(received!.method, 'update');
    final args = received!.arguments as Map;
    expect(args['phase'], 'recording');
    expect(args['liveKm'], '2.36');
    expect(args['liveElapsedMs'], 1668000);
    expect(args['liveSpeed'], '5.4');
    expect(args['gps'], '±5 m');
  });

  test('原生没接上、原生报错：都不抛异常', () async {
    final bridge = MethodChannelWalkLiveActivityBridge(
      channel: channel,
      enabled: true,
    );
    await bridge.update(recording);
    await bridge.update(recording);

    messenger.setMockMethodCallHandler(channel, (call) async {
      throw PlatformException(code: 'boom');
    });
    await bridge.update(recording);
  });

  test('未启用（不是 iOS）：不调用原生', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls++;
      return null;
    });

    await MethodChannelWalkLiveActivityBridge(
      channel: channel,
      enabled: false,
    ).update(recording);

    expect(calls, 0);
  });

  test('默认只在 iOS 上启用（测试环境默认是 Android）', () async {
    var calls = 0;
    messenger.setMockMethodCallHandler(
      const MethodChannel(MethodChannelWalkLiveActivityBridge.channelName),
      (call) async {
        calls++;
        return null;
      },
    );
    addTearDown(
      () => messenger.setMockMethodCallHandler(
        const MethodChannel(MethodChannelWalkLiveActivityBridge.channelName),
        null,
      ),
    );

    await MethodChannelWalkLiveActivityBridge().update(recording);

    expect(calls, 0);
  });
}
