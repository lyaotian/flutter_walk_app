import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// 电池优化（Android「不受电池优化限制」）的状态。
enum WalkBatteryStatus {
  /// 不受限制：系统不会因为省电把后台记录停掉
  unrestricted,

  /// 受省电限制
  restricted,

  /// 不适用或查不到（iOS、测试环境、插件出错）
  unsupported,
}

/// 电池优化白名单。抽成接口，测试时换成假的实现。
abstract interface class WalkBatteryOptimization {
  Future<WalkBatteryStatus> check();

  /// 弹出系统确认框，请求「不受电池优化限制」。
  Future<WalkBatteryStatus> request();

  /// 打开本应用的系统设置页。
  Future<bool> openSettings();
}

/// 用 permission_handler 实现，只在 Android 上生效。
///
/// 需要在 AndroidManifest.xml 声明 REQUEST_IGNORE_BATTERY_OPTIMIZATIONS。
/// 任何异常（没有原生实现、插件出错）都当作 unsupported，不影响使用。
class SystemWalkBatteryOptimization implements WalkBatteryOptimization {
  const SystemWalkBatteryOptimization();

  bool get _android => defaultTargetPlatform == TargetPlatform.android;

  WalkBatteryStatus _map(PermissionStatus s) =>
      s.isGranted ? WalkBatteryStatus.unrestricted : WalkBatteryStatus.restricted;

  @override
  Future<WalkBatteryStatus> check() async {
    if (!_android) return WalkBatteryStatus.unsupported;
    try {
      return _map(await Permission.ignoreBatteryOptimizations.status);
    } catch (error) {
      debugPrint('查询电池优化状态失败：$error');
      return WalkBatteryStatus.unsupported;
    }
  }

  @override
  Future<WalkBatteryStatus> request() async {
    if (!_android) return WalkBatteryStatus.unsupported;
    try {
      return _map(await Permission.ignoreBatteryOptimizations.request());
    } catch (error) {
      debugPrint('请求电池优化白名单失败：$error');
      return WalkBatteryStatus.unsupported;
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } catch (error) {
      debugPrint('打开系统设置失败：$error');
      return false;
    }
  }
}
