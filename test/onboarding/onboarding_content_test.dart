import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/location_permission.dart';
import 'package:flutter_walk_app/onboarding/onboarding_content.dart';

void main() {
  group('步骤', () {
    test('Android：权限、体重、电池三步', () {
      expect(onboardingSteps(android: true), [
        OnboardingStep.permissions,
        OnboardingStep.weight,
        OnboardingStep.battery,
      ]);
    });

    test('iOS：没有电池这一步', () {
      expect(onboardingSteps(android: false), [
        OnboardingStep.permissions,
        OnboardingStep.weight,
      ]);
    });
  });

  group('权限说明', () {
    test('Android 四项，iOS 没有通知这一项', () {
      expect(onboardingPermissionItems(android: true).map((e) => e.kind), [
        OnboardingPermissionKind.location,
        OnboardingPermissionKind.motion,
        OnboardingPermissionKind.microphone,
        OnboardingPermissionKind.notification,
      ]);
      expect(
        onboardingPermissionItems(android: false).map((e) => e.kind),
        isNot(contains(OnboardingPermissionKind.notification)),
      );
    });

    test('每一项都写了用途和拒绝后少了什么', () {
      for (final android in [true, false]) {
        for (final item in onboardingPermissionItems(android: android)) {
          expect(item.purpose, isNotEmpty, reason: item.title);
          expect(item.ifDenied, isNotEmpty, reason: item.title);
        }
      }
    });

    test('位置是必需的；麦克风标为可选、默认关闭，并写明不录音', () {
      final items = onboardingPermissionItems(android: true);
      final location = items.firstWhere(
        (e) => e.kind == OnboardingPermissionKind.location,
      );
      final mic = items.firstWhere(
        (e) => e.kind == OnboardingPermissionKind.microphone,
      );

      expect(location.tag, '必需');
      expect(location.planned, isFalse);
      expect(mic.tag, contains('可选'));
      expect(mic.tag, contains('默认关'));
      expect(mic.purpose, contains('不录音'));
    });

    test('还没上线的功能标出来，说明现在不会请求', () {
      final planned = onboardingPermissionItems(
        android: true,
      ).where((e) => e.planned);

      expect(planned.map((e) => e.kind), [
        OnboardingPermissionKind.motion,
        OnboardingPermissionKind.microphone,
      ]);
      for (final p in planned) {
        expect(p.ifDenied, contains('现在不会请求'));
      }
    });

    test('后台提示按平台写：Android 通知栏，iOS 状态栏蓝色指示', () {
      String purpose(bool android) => onboardingPermissionItems(
        android: android,
      ).first.purpose;

      expect(purpose(true), contains('通知栏'));
      expect(purpose(false), contains('蓝色的定位指示'));
    });
  });

  test('第一步主按钮的文字随位置权限状态变化', () {
    expect(locationActionLabel(null), '授予位置权限');
    expect(locationActionLabel(WalkLocationStatus.denied), '授予位置权限');
    expect(locationActionLabel(WalkLocationStatus.whileInUse), '下一步');
    expect(locationActionLabel(WalkLocationStatus.always), '下一步');
    expect(locationActionLabel(WalkLocationStatus.permanentlyDenied), '去系统设置');
    expect(locationActionLabel(WalkLocationStatus.serviceOff), '打开定位服务');
  });

  group('体重', () {
    test('限制在 20–300 kg，保留一位小数', () {
      expect(clampWeightKg(5), 20);
      expect(clampWeightKg(999), 300);
      expect(clampWeightKg(68.46), 68.5);
      expect(clampWeightKg(double.nan), kOnboardingDefaultWeightKg);
    });

    test('显示一位小数', () {
      expect(fmtWeightKg(68), '68.0');
      expect(fmtWeightKg(68.46), '68.5');
    });
  });
}
