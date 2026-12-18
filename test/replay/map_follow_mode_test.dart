import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/ui/replay/map_follow_mode.dart';
import 'package:maplibre_gl/maplibre_gl.dart' show MyLocationTrackingMode;

void main() {
  test('点定位按钮的顺序：自由 → 跟随 → 跟随朝向 → 跟随', () {
    expect(WalkMapFollowMode.free.next, WalkMapFollowMode.follow);
    expect(WalkMapFollowMode.follow.next, WalkMapFollowMode.followHeading);
    expect(WalkMapFollowMode.followHeading.next, WalkMapFollowMode.follow);
  });

  test('一直点也不会回到自由（自由只能靠拖动地图）', () {
    var m = WalkMapFollowMode.follow;
    for (var i = 0; i < 10; i++) {
      m = m.next;
      expect(m, isNot(WalkMapFollowMode.free));
    }
  });

  test('对应地图库的跟踪模式', () {
    expect(WalkMapFollowMode.free.trackingMode, MyLocationTrackingMode.none);
    expect(
      WalkMapFollowMode.follow.trackingMode,
      MyLocationTrackingMode.tracking,
    );
    expect(
      WalkMapFollowMode.followHeading.trackingMode,
      MyLocationTrackingMode.trackingCompass,
    );
  });

  test('地图库报告的模式能还原，来回转换不变', () {
    for (final m in WalkMapFollowMode.values) {
      expect(WalkMapFollowMode.fromTracking(m.trackingMode), m);
    }
    expect(
      WalkMapFollowMode.fromTracking(MyLocationTrackingMode.trackingGps),
      WalkMapFollowMode.follow,
    );
  });

  test('三种模式的图标和提示都不一样', () {
    final icons = {for (final m in WalkMapFollowMode.values) m.icon};
    final tips = {for (final m in WalkMapFollowMode.values) m.tooltip};

    expect(icons, hasLength(3));
    expect(tips, hasLength(3));
  });
}
