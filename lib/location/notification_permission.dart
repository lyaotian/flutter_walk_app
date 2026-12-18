import 'package:meta/meta.dart';
import 'package:permission_handler/permission_handler.dart';

/// 通知权限状态（只保留界面需要区分的三种）。
enum WalkNotificationStatus { granted, denied, permanentlyDenied }

/// 通知权限。
///
/// Android 13（API 33）起，应用必须在运行时获得 POST_NOTIFICATIONS 授权才能显示通知，
/// 前台服务的常驻通知也不例外。没有授权时前台服务仍然会运行，定位不会停，
/// 但通知栏里看不到「正在记录」，用户也就不知道后台还在记录。
///
/// 抽成接口是为了让界面测试可以替换成假的实现。
abstract interface class WalkNotificationPermission {
  /// 当前状态，不弹窗。
  Future<WalkNotificationStatus> check();

  /// 弹出系统授权对话框。已被永久拒绝时系统不会再弹，直接返回拒绝。
  Future<WalkNotificationStatus> request();

  /// 打开本应用的系统设置页。返回 false 表示没能打开。
  Future<bool> openSettings();
}

@visibleForTesting
WalkNotificationStatus mapPermissionStatus(PermissionStatus status) {
  if (status.isGranted || status.isLimited || status.isProvisional) {
    return WalkNotificationStatus.granted;
  }
  if (status.isPermanentlyDenied || status.isRestricted) {
    return WalkNotificationStatus.permanentlyDenied;
  }
  return WalkNotificationStatus.denied;
}

/// 用 permission_handler 实现。
///
/// Android 12 及以下没有这个运行时权限，插件会按「系统设置里是否允许了本应用的通知」
/// 返回结果，所以用户在系统设置里手动关掉通知的情况也能检测到。
class SystemWalkNotificationPermission implements WalkNotificationPermission {
  const SystemWalkNotificationPermission();

  @override
  Future<WalkNotificationStatus> check() async =>
      mapPermissionStatus(await Permission.notification.status);

  @override
  Future<WalkNotificationStatus> request() async =>
      mapPermissionStatus(await Permission.notification.request());

  @override
  Future<bool> openSettings() => openAppSettings();
}
