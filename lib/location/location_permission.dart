import 'package:geolocator/geolocator.dart';
import 'package:meta/meta.dart';

/// 位置权限状态。
enum WalkLocationStatus {
  /// 始终允许
  always,

  /// 使用期间允许。记录时前台服务会让定位在后台继续
  whileInUse,

  /// 未授权，还可以再请求
  denied,

  /// 被永久拒绝，只能去系统设置里改
  permanentlyDenied,

  /// 设备的定位服务（GPS 总开关）关着
  serviceOff,
}

extension WalkLocationStatusX on WalkLocationStatus {
  bool get isGranted =>
      this == WalkLocationStatus.always ||
      this == WalkLocationStatus.whileInUse;
}

/// 位置权限。抽成接口是为了让界面测试可以替换成假的实现。
abstract interface class WalkLocationPermission {
  /// 当前状态，不弹窗。
  Future<WalkLocationStatus> check();

  /// 弹出系统授权对话框，返回授权后的状态。
  Future<WalkLocationStatus> request();

  /// 定位服务关着时打开系统定位设置，否则打开本应用的权限设置。
  Future<bool> openSettings();
}

@visibleForTesting
WalkLocationStatus mapLocationPermission(
  LocationPermission permission, {
  required bool serviceEnabled,
}) {
  // 定位服务关着时，权限给得再全也记录不了，所以优先提示这个
  if (!serviceEnabled) return WalkLocationStatus.serviceOff;
  return switch (permission) {
    LocationPermission.always => WalkLocationStatus.always,
    LocationPermission.whileInUse => WalkLocationStatus.whileInUse,
    LocationPermission.deniedForever => WalkLocationStatus.permanentlyDenied,
    LocationPermission.denied ||
    LocationPermission.unableToDetermine => WalkLocationStatus.denied,
  };
}

/// 用 geolocator 实现。
class SystemWalkLocationPermission implements WalkLocationPermission {
  const SystemWalkLocationPermission();

  @override
  Future<WalkLocationStatus> check() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    final permission = await Geolocator.checkPermission();
    return mapLocationPermission(permission, serviceEnabled: enabled);
  }

  @override
  Future<WalkLocationStatus> request() async {
    final current = await Geolocator.checkPermission();
    if (current == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    return check();
  }

  @override
  Future<bool> openSettings() async {
    final status = await check();
    return status == WalkLocationStatus.serviceOff
        ? Geolocator.openLocationSettings()
        : Geolocator.openAppSettings();
  }
}
