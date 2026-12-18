import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/notification_permission.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  test('授权状态映射', () {
    expect(
      mapPermissionStatus(PermissionStatus.granted),
      WalkNotificationStatus.granted,
    );
    expect(
      mapPermissionStatus(PermissionStatus.limited),
      WalkNotificationStatus.granted,
    );
    expect(
      mapPermissionStatus(PermissionStatus.provisional),
      WalkNotificationStatus.granted,
    );
  });

  test('拒绝状态映射：普通拒绝可以再请求，永久拒绝只能去设置', () {
    expect(
      mapPermissionStatus(PermissionStatus.denied),
      WalkNotificationStatus.denied,
    );
    expect(
      mapPermissionStatus(PermissionStatus.permanentlyDenied),
      WalkNotificationStatus.permanentlyDenied,
    );
    expect(
      mapPermissionStatus(PermissionStatus.restricted),
      WalkNotificationStatus.permanentlyDenied,
    );
  });
}
