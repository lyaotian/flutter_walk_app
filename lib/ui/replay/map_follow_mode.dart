import 'package:maplibre_gl/maplibre_gl.dart' show MyLocationTrackingMode;
import 'package:material_ui/material_ui.dart';

/// 实时地图的镜头跟随方式，交互仿照谷歌地图的定位按钮：
///
/// - 自由：用户自己拖地图，镜头不动；
/// - 跟随：镜头跟着当前位置走，北朝上；
/// - 跟随朝向：镜头跟着当前位置走，并按手机朝向旋转地图（面朝哪里，哪里就在上方）。
///
/// 点定位按钮：自由 → 跟随 → 跟随朝向 → 跟随（回到北朝上）……
/// 拖动地图时自动回到「自由」。
enum WalkMapFollowMode {
  free,
  follow,
  followHeading;

  /// 点一下定位按钮之后的模式。
  WalkMapFollowMode get next => switch (this) {
    WalkMapFollowMode.free => WalkMapFollowMode.follow,
    WalkMapFollowMode.follow => WalkMapFollowMode.followHeading,
    WalkMapFollowMode.followHeading => WalkMapFollowMode.follow,
  };

  /// 对应地图库的镜头跟踪模式。
  MyLocationTrackingMode get trackingMode => switch (this) {
    WalkMapFollowMode.free => MyLocationTrackingMode.none,
    WalkMapFollowMode.follow => MyLocationTrackingMode.tracking,
    WalkMapFollowMode.followHeading => MyLocationTrackingMode.trackingCompass,
  };

  /// 地图库报告的跟踪模式 → 我们的模式。按 GPS 方向旋转（trackingGps）我们不用，按跟随处理。
  static WalkMapFollowMode fromTracking(MyLocationTrackingMode mode) =>
      switch (mode) {
        MyLocationTrackingMode.none => WalkMapFollowMode.free,
        MyLocationTrackingMode.tracking => WalkMapFollowMode.follow,
        MyLocationTrackingMode.trackingGps => WalkMapFollowMode.follow,
        MyLocationTrackingMode.trackingCompass =>
          WalkMapFollowMode.followHeading,
      };

  /// 定位按钮上的图标：表示当前状态（和谷歌地图一样）。
  IconData get icon => switch (this) {
    WalkMapFollowMode.free => Icons.location_searching,
    WalkMapFollowMode.follow => Icons.my_location,
    WalkMapFollowMode.followHeading => Icons.explore,
  };

  /// 定位按钮的提示文字：表示点下去会怎样。
  String get tooltip => switch (this) {
    WalkMapFollowMode.free => '回到我的位置',
    WalkMapFollowMode.follow => '按朝向旋转地图',
    WalkMapFollowMode.followHeading => '恢复北朝上',
  };
}
