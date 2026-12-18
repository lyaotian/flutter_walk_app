import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'widget_models.dart';

/// 和原生小组件通信。抽成接口，测试时可以换成假的实现。
abstract interface class WalkWidgetBridge {
  /// 把最新快照交给原生，原生保存并刷新桌面上的小组件。
  /// 失败时不抛异常：小组件出问题不能影响记录。
  Future<void> update(WalkWidgetSnapshot snapshot);

  /// 取走小组件按钮留下的指令。没有、已过期或不认识都返回 null；取走后就清掉。
  Future<WalkWidgetAction?> takePendingAction();

  /// App 在运行时又点了小组件按钮：原生通知这里去取指令。
  VoidCallback? get onActionAvailable;
  set onActionAvailable(VoidCallback? callback);

  void dispose();
}

/// 什么都不做：不支持小组件的平台，以及测试里不关心小组件时。
class NoopWalkWidgetBridge implements WalkWidgetBridge {
  @override
  VoidCallback? onActionAvailable;

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {}

  @override
  Future<WalkWidgetAction?> takePendingAction() async => null;

  @override
  void dispose() {}
}

/// 通过 MethodChannel 和 Android 原生通信。
///
/// 原生那边在 MainActivity.kt 里注册了同名通道。
/// 没有原生实现（测试、热重载刚加上通道时）会抛 MissingPluginException，这里一律吞掉。
class MethodChannelWalkWidgetBridge implements WalkWidgetBridge {
  MethodChannelWalkWidgetBridge({MethodChannel? channel, bool? enabled})
    : _channel = channel ?? const MethodChannel(channelName),
      _enabled = enabled ?? defaultTargetPlatform == TargetPlatform.android {
    if (_enabled) _channel.setMethodCallHandler(_onCall);
  }

  /// 和 Kotlin 里的 WalkWidgetChannel.NAME 保持一致
  static const String channelName = 'org.eu.lyaotian.flutter_walk_app/widget';

  final MethodChannel _channel;
  final bool _enabled;

  @override
  VoidCallback? onActionAvailable;

  Future<Object?> _onCall(MethodCall call) async {
    if (call.method == 'actionAvailable') onActionAvailable?.call();
    return null;
  }

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('update', snapshot.toMap());
    } on MissingPluginException {
      // 没有原生实现，忽略
    } catch (error) {
      debugPrint('更新桌面小组件失败：$error');
    }
  }

  @override
  Future<WalkWidgetAction?> takePendingAction() async {
    if (!_enabled) return null;
    try {
      final name = await _channel.invokeMethod<String>('takePendingAction');
      return WalkWidgetAction.fromName(name);
    } on MissingPluginException {
      return null;
    } catch (error) {
      debugPrint('读取桌面小组件指令失败：$error');
      return null;
    }
  }

  @override
  void dispose() {
    if (_enabled) _channel.setMethodCallHandler(null);
    onActionAvailable = null;
  }
}
