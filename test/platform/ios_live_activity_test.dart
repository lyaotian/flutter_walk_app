import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// iOS 实时活动（灵动岛 / 锁屏）的原生文件检查。
/// Swift 代码 flutter test 编译不了，这里只检查最容易出错、又不会在 Dart 端报错的几处。
void main() {
  const runnerAttrs = 'ios/Runner/WalkLiveActivityAttributes.swift';
  const extAttrs = 'ios/WalkLiveActivity/WalkLiveActivityAttributes.swift';

  String read(String path) => File(path).readAsStringSync();

  test('App 和扩展里的 WalkLiveActivityAttributes 完全相同', () {
    expect(
      read(runnerAttrs),
      read(extAttrs),
      reason: '两份不一致时，App 推送的状态扩展读不出来，灵动岛不会显示',
    );
  });

  test('通道名和 Dart 端一致', () {
    expect(
      read('ios/Runner/WalkLiveActivityController.swift'),
      contains('"org.eu.lyaotian.flutter_walk_app/live_activity"'),
    );
  });

  test('扩展里只有一个 @main（Bundle），只提供实时活动', () {
    final mains = Directory('ios/WalkLiveActivity')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.swift'))
        .where((f) => f.readAsStringSync().contains('@main'))
        .map((f) => f.uri.pathSegments.last)
        .toList();

    expect(mains, ['WalkLiveActivityBundle.swift']);
    expect(
      read('ios/WalkLiveActivity/WalkLiveActivityBundle.swift'),
      contains('WalkLiveActivityLiveActivity()'),
    );
  });

  test('扩展最低系统是 iOS 16.2（实时活动需要），不是 Xcode 默认的最新版', () {
    final pbx = read('ios/Runner.xcodeproj/project.pbxproj');
    final targets = RegExp(
      r'IPHONEOS_DEPLOYMENT_TARGET = ([\d.]+);',
    ).allMatches(pbx).map((m) => m.group(1)).toSet();

    expect(targets, {'15.5', '16.2'});
  });
}
