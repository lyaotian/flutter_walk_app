import 'dart:async';

import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import 'map_follow_mode.dart';

class WalkLiveMap extends StatefulWidget {
  const WalkLiveMap({
    super.key,
    required this.segments,
    required this.currentLocation,
    required this.revision,
    required this.onError,
    this.showUserLocation = false,
    this.followMode = WalkMapFollowMode.free,
    this.onFollowModeChanged,
  });

  final List<List<LatLng>> segments;
  final LatLng? currentLocation;
  final int revision;
  final ValueChanged<Object> onError;

  /// 显示地图库自带的「我的位置」：蓝点 + 精度圈 + 指南针朝向。
  /// 必须在已经有定位权限后才设为 true（Android 上没有权限时地图库不会显示，只打日志）。
  /// 为 false 时退回原来的绿色圆点（用 [currentLocation]）。
  final bool showUserLocation;

  /// 镜头跟随方式。只有 [showUserLocation] 为 true 时才能真正跟随。
  final WalkMapFollowMode followMode;

  /// 地图自己改变了跟随方式（比如用户拖动地图，跟随被取消）时回调。
  final ValueChanged<WalkMapFollowMode>? onFollowModeChanged;

  /// 测试时设为 false，用纯色占位代替原生地图
  /// （flutter test 里没有原生平台视图，创建 MapLibreMap 会抛 MissingPluginException）。
  static bool nativeMapEnabled = true;

  @override
  WalkLiveMapState createState() => WalkLiveMapState();
}

class WalkLiveMapState extends State<WalkLiveMap> {
  static const LatLng _fallbackCamera = LatLng(35.6595, 139.7005);

  MapLibreMapController? _controller;
  Circle? _positionCircle;
  LatLng? _renderedPosition;
  final List<Line> _routeLines = <Line>[];
  bool _styleLoaded = false;
  bool _syncing = false;
  bool _syncAgain = false;
  LatLng? _pendingCameraTarget;

  /// 已经交给地图的跟随方式。和 widget.followMode 不同时才需要再设置一次。
  WalkMapFollowMode _appliedMode = WalkMapFollowMode.free;

  /// 地图库自己的定位点（「我的位置」打开时才有）
  LatLng? _nativeLocation;

  /// 代码在移动镜头。这期间地图报告的「跟随被取消」不是用户拖的，忽略掉。
  bool _movingCamera = false;

  @override
  void didUpdateWidget(covariant WalkLiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldLocation = oldWidget.currentLocation;
    final newLocation = widget.currentLocation;
    final locationChanged =
        oldLocation?.latitude != newLocation?.latitude ||
        oldLocation?.longitude != newLocation?.longitude;
    final userLocationChanged =
        oldWidget.showUserLocation != widget.showUserLocation;
    if (_styleLoaded &&
        (locationChanged ||
            userLocationChanged ||
            oldWidget.revision != widget.revision)) {
      unawaited(_syncMapData());
    }
    if (widget.followMode != _appliedMode ||
        (userLocationChanged && widget.showUserLocation)) {
      unawaited(_applyFollowMode());
    }
  }

  void recenterTo(LatLng point) {
    final controller = _controller;
    if (controller == null) {
      _pendingCameraTarget = point;
      return;
    }
    _pendingCameraTarget = null;
    unawaited(_moveCameraTo(controller, point));
  }

  Future<void> _moveCameraTo(
    MapLibreMapController controller,
    LatLng point,
  ) async {
    final keep = _appliedMode;
    _movingCamera = true;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: point, zoom: 16),
        ),
      );
      // 代码移动镜头可能会让地图取消跟随，正在跟随时重新接上
      if (widget.showUserLocation && keep != WalkMapFollowMode.free) {
        await controller.updateMyLocationTrackingMode(keep.trackingMode);
      }
    } catch (error) {
      debugPrint('移动地图镜头失败：$error');
    } finally {
      _movingCamera = false;
    }
  }

  /// 把 widget.followMode 交给地图。
  Future<void> _applyFollowMode() async {
    final controller = _controller;
    if (controller == null) return;
    final from = _appliedMode;
    final to = widget.followMode;
    _appliedMode = to;
    if (!widget.showUserLocation) {
      // 没有地图自己的定位点，跟随不了，只能把镜头移过去一次
      final point = widget.currentLocation;
      if (to != WalkMapFollowMode.free && point != null) {
        await _moveCameraTo(controller, point);
      }
      return;
    }
    _movingCamera = true;
    try {
      if (from == WalkMapFollowMode.free && to != WalkMapFollowMode.free) {
        // 从自由切到跟随：先飞到当前位置，放大到街道级别（地图可能缩得很小）
        final point = _nativeLocation ?? widget.currentLocation;
        if (point != null) {
          await controller.animateCamera(
            CameraUpdate.newCameraPosition(
              CameraPosition(target: point, zoom: 16),
            ),
          );
        }
      }
      await controller.updateMyLocationTrackingMode(to.trackingMode);
      if (from == WalkMapFollowMode.followHeading &&
          to != WalkMapFollowMode.followHeading) {
        // 退出「跟随朝向」：地图转回北朝上
        await controller.animateCamera(CameraUpdate.bearingTo(0));
      }
    } catch (error) {
      debugPrint('切换地图跟随方式失败：$error');
      widget.onError(error);
    } finally {
      _movingCamera = false;
    }
  }

  /// 地图报告跟随方式变了（用户拖地图、转地图等）。
  void _onTrackingReported(WalkMapFollowMode mode) {
    if (_movingCamera || mode == _appliedMode) return;
    _appliedMode = mode;
    widget.onFollowModeChanged?.call(mode);
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller = controller;
    final pendingTarget = _pendingCameraTarget;
    if (pendingTarget != null) recenterTo(pendingTarget);
  }

  void _onStyleLoaded() {
    _styleLoaded = true;
    unawaited(_syncMapData());
    if (widget.followMode != WalkMapFollowMode.free) {
      _appliedMode = WalkMapFollowMode.free;
      unawaited(_applyFollowMode());
    }
  }

  Future<void> _syncMapData() async {
    if (!_styleLoaded || _controller == null) return;
    if (_syncing) {
      _syncAgain = true;
      return;
    }

    _syncing = true;
    try {
      do {
        _syncAgain = false;
        try {
          await _syncPositionMarker();
          await _syncRouteLines();
        } catch (error, stackTrace) {
          debugPrint('Unable to update the live map: $error');
          debugPrintStack(stackTrace: stackTrace);
          widget.onError(error);
        }
      } while (_syncAgain);
    } finally {
      _syncing = false;
    }
  }

  Future<void> _syncPositionMarker() async {
    final controller = _controller;
    if (controller == null) return;
    // 显示地图自带的「我的位置」时，不再画自己的圆点，免得出现两个点
    final point = widget.showUserLocation ? null : widget.currentLocation;
    if (point == null) {
      final previous = _positionCircle;
      if (previous != null) await controller.removeCircle(previous);
      _positionCircle = null;
      _renderedPosition = null;
      return;
    }
    if (_renderedPosition?.latitude == point.latitude &&
        _renderedPosition?.longitude == point.longitude) {
      return;
    }

    final options = CircleOptions(
      geometry: point,
      circleRadius: 8,
      circleColor: '#3B6939',
      circleStrokeWidth: 4,
      circleStrokeColor: '#FFFFFF',
    );
    final previous = _positionCircle;
    if (previous == null) {
      _positionCircle = await controller.addCircle(options);
    } else {
      await controller.updateCircle(previous, options);
    }
    _renderedPosition = point;
  }

  Future<void> _syncRouteLines() async {
    final controller = _controller;
    if (controller == null) return;
    final segments = widget.segments
        .where((segment) => segment.length >= 2)
        .toList(growable: false);
    final sharedCount = _routeLines.length < segments.length
        ? _routeLines.length
        : segments.length;

    for (var index = 0; index < sharedCount; index++) {
      await controller.updateLine(
        _routeLines[index],
        LineOptions(
          geometry: segments[index],
          lineColor: '#3B6939',
          lineWidth: 6,
          lineOpacity: 1,
          lineJoin: 'round',
        ),
      );
    }
    for (final line in _routeLines.skip(sharedCount)) {
      await controller.removeLine(line);
    }
    _routeLines.removeRange(sharedCount, _routeLines.length);
    for (final segment in segments.skip(sharedCount)) {
      _routeLines.add(
        await controller.addLine(
          LineOptions(
            geometry: segment,
            lineColor: '#3B6939',
            lineWidth: 6,
            lineOpacity: 1,
            lineJoin: 'round',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => !WalkLiveMap.nativeMapEnabled
      ? const ColoredBox(color: Color(0xFFE6EBE0))
      : MapLibreMap(
          styleString: MapLibreStyles.openfreemapLiberty,
          initialCameraPosition: CameraPosition(
            target: widget.currentLocation ?? _fallbackCamera,
            zoom: 15.5,
          ),
          onMapCreated: _onMapCreated,
          onStyleLoadedCallback: _onStyleLoaded,
          compassEnabled: false,
          // 「我的位置」：蓝点 + 精度圈；compass 表示按手机指南针显示朝向
          // （iOS 是扇形光锥，Android 是蓝点边上的方向箭头）
          myLocationEnabled: widget.showUserLocation,
          myLocationRenderMode: widget.showUserLocation
              ? MyLocationRenderMode.compass
              : MyLocationRenderMode.normal,
          onUserLocationUpdated: (location) =>
              _nativeLocation = location.position,
          onCameraTrackingDismissed: () =>
              _onTrackingReported(WalkMapFollowMode.free),
          onCameraTrackingChanged: (mode) =>
              _onTrackingReported(WalkMapFollowMode.fromTracking(mode)),
        );
}
