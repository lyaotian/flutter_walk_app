import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/widget/widget_bridge.dart';
import 'package:flutter_walk_app/widget/widget_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/walk_widget');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  final snapshot = buildWidgetSnapshot(
    WalkWidgetIdleData.empty(DateTime(2026, 12, 18)),
    WalkWidgetLive.idle,
  );

  late MethodChannelWalkWidgetBridge bridge;

  setUp(
    () =>
        bridge = MethodChannelWalkWidgetBridge(channel: channel, enabled: true),
  );

  tearDown(() {
    bridge.dispose();
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('通道名和 Kotlin 里的 WalkWidgetChannel.NAME 一致', () {
    expect(
      MethodChannelWalkWidgetBridge.channelName,
      'org.eu.lyaotian.flutter_walk_app/widget',
    );
  });

  group('update', () {
    test('把快照的 Map 传给原生', () async {
      MethodCall? received;
      messenger.setMockMethodCallHandler(channel, (call) async {
        received = call;
        return null;
      });

      await bridge.update(snapshot);

      expect(received!.method, 'update');
      expect(received!.arguments, snapshot.toMap());
    });

    test('没有原生实现：不抛异常', () async {
      await bridge.update(snapshot);
    });

    test('原生报错：不抛异常', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'boom');
      });

      await bridge.update(snapshot);
    });

    test('未启用（非 Android）：根本不调用原生', () async {
      var calls = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls++;
        return null;
      });
      final off = MethodChannelWalkWidgetBridge(
        channel: channel,
        enabled: false,
      );

      await off.update(snapshot);
      final action = await off.takePendingAction();

      expect(calls, 0);
      expect(action, isNull);
    });
  });

  group('takePendingAction', () {
    Future<WalkWidgetAction?> takeReturning(Object? value) async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'takePendingAction');
        return value;
      });
      return bridge.takePendingAction();
    }

    test('认识的指令', () async {
      expect(await takeReturning('start'), WalkWidgetAction.start);
      expect(await takeReturning('pause'), WalkWidgetAction.pause);
      expect(await takeReturning('resume'), WalkWidgetAction.resume);
      expect(await takeReturning('stop'), WalkWidgetAction.stop);
    });

    test('没有指令、不认识的指令：null', () async {
      expect(await takeReturning(null), isNull);
      expect(await takeReturning('bogus'), isNull);
    });

    test('没有原生实现、原生报错：null', () async {
      expect(await bridge.takePendingAction(), isNull);

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'boom');
      });
      expect(await bridge.takePendingAction(), isNull);
    });
  });

  group('原生通知有新指令', () {
    Future<void> nativeCalls(String method) async {
      final data = const StandardMethodCodec().encodeMethodCall(
        MethodCall(method),
      );
      await messenger.handlePlatformMessage(channel.name, data, (_) {});
    }

    test('actionAvailable 触发回调', () async {
      var fired = 0;
      bridge.onActionAvailable = () => fired++;

      await nativeCalls('actionAvailable');

      expect(fired, 1);
    });

    test('别的方法名不触发', () async {
      var fired = 0;
      bridge.onActionAvailable = () => fired++;

      await nativeCalls('somethingElse');

      expect(fired, 0);
    });

    test('没有设置回调也不报错', () async {
      await nativeCalls('actionAvailable');
    });

    test('dispose 之后不再触发，回调也清掉了', () async {
      var fired = 0;
      bridge.onActionAvailable = () => fired++;

      bridge.dispose();
      await nativeCalls('actionAvailable');

      expect(fired, 0);
      expect(bridge.onActionAvailable, isNull);
    });
  });
}
