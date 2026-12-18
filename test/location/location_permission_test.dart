import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:geolocator/geolocator.dart';

void main() {
  WalkLocationStatus map(LocationPermission p, {bool service = true}) =>
      mapLocationPermission(p, serviceEnabled: service);

  test('已授权：使用期间 / 始终', () {
    expect(map(LocationPermission.whileInUse), WalkLocationStatus.whileInUse);
    expect(map(LocationPermission.always), WalkLocationStatus.always);
    expect(WalkLocationStatus.whileInUse.isGranted, isTrue);
    expect(WalkLocationStatus.always.isGranted, isTrue);
  });

  test('未授权：还能再请求', () {
    expect(map(LocationPermission.denied), WalkLocationStatus.denied);
    expect(
      map(LocationPermission.unableToDetermine),
      WalkLocationStatus.denied,
    );
    expect(WalkLocationStatus.denied.isGranted, isFalse);
  });

  test('永久拒绝：只能去系统设置', () {
    expect(
      map(LocationPermission.deniedForever),
      WalkLocationStatus.permanentlyDenied,
    );
    expect(WalkLocationStatus.permanentlyDenied.isGranted, isFalse);
  });

  test('定位服务关着时优先提示，哪怕权限已经给了', () {
    expect(
      map(LocationPermission.always, service: false),
      WalkLocationStatus.serviceOff,
    );
    expect(
      map(LocationPermission.denied, service: false),
      WalkLocationStatus.serviceOff,
    );
    expect(WalkLocationStatus.serviceOff.isGranted, isFalse);
  });
}
