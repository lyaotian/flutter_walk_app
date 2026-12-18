import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 检查 iOS 的 Info.plist 有没有后台定位必需的几项。
/// 少了任何一项，iOS 上要么请求定位直接失败，要么开启后台定位时崩溃。
void main() {
  // flutter test 在项目根目录运行
  final plist = File('ios/Runner/Info.plist').readAsStringSync();

  String? stringValue(String key) {
    final m = RegExp(
      '<key>${RegExp.escape(key)}</key>\\s*<string>([^<]*)</string>',
    ).firstMatch(plist);
    return m?.group(1);
  }

  test('「使用期间」定位说明存在且不为空', () {
    expect(stringValue('NSLocationWhenInUseUsageDescription'), isNotEmpty);
  });

  test('「始终允许」定位说明存在且不为空', () {
    expect(
      stringValue('NSLocationAlwaysAndWhenInUseUsageDescription'),
      isNotEmpty,
    );
  });

  test('声明支持实时活动（灵动岛 / 锁屏）', () {
    expect(
      RegExp(
        r'<key>NSSupportsLiveActivities</key>\s*<true/>',
      ).hasMatch(plist),
      isTrue,
    );
  });

  test('后台模式里有 location', () {
    final m = RegExp(
      r'<key>UIBackgroundModes</key>\s*<array>(.*?)</array>',
      dotAll: true,
    ).firstMatch(plist);

    expect(m, isNotNull, reason: '缺少 UIBackgroundModes');
    expect(m!.group(1), contains('<string>location</string>'));
  });
}
