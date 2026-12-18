import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../widget/widget_models.dart';

/// iOS 实时活动（灵动岛 / 锁屏）。
///
/// 数据和 Android 桌面小组件用同一份快照：记录中 / 已暂停时显示，待开始时结束。
/// 原生实现在 ios/LiveActivity/WalkLiveActivityController.swift。
abstract interface class WalkLiveActivityBridge {
  /// 失败时不抛异常：实时活动出问题不能影响记录。
  Future<void> update(WalkWidgetSnapshot snapshot);
}

class NoopWalkLiveActivityBridge implements WalkLiveActivityBridge {
  const NoopWalkLiveActivityBridge();

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {}
}

class MethodChannelWalkLiveActivityBridge implements WalkLiveActivityBridge {
  MethodChannelWalkLiveActivityBridge({MethodChannel? channel, bool? enabled})
    : _channel = channel ?? const MethodChannel(channelName),
      _enabled = enabled ?? defaultTargetPlatform == TargetPlatform.iOS;

  /// 和 Swift 里的 WalkLiveActivityChannel.name 保持一致
  static const String channelName =
      'org.eu.lyaotian.flutter_walk_app/live_activity';

  final MethodChannel _channel;
  final bool _enabled;

  /// 原生还没接上（没把 Swift 文件加进工程、iOS 16.1 以下）时只提示一次
  bool _missingLogged = false;

  @override
  Future<void> update(WalkWidgetSnapshot snapshot) async {
    if (!_enabled) return;
    try {
      await _channel.invokeMethod<void>('update', snapshot.toMap());
    } on MissingPluginException {
      if (!_missingLogged) {
        _missingLogged = true;
        debugPrint('实时活动的原生通道没有注册，跳过灵动岛显示');
      }
    } catch (error) {
      debugPrint('更新实时活动失败：$error');
    }
  }
}
