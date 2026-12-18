import 'dart:async';

import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

class WalkLiveMap extends StatefulWidget {
  const WalkLiveMap({
    super.key,
    required this.segments,
    required this.currentLocation,
    required this.revision,
    required this.onError,
  });

  final List<List<LatLng>> segments;
  final LatLng? currentLocation;
  final int revision;
  final ValueChanged<Object> onError;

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

  @override
  void didUpdateWidget(covariant WalkLiveMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldLocation = oldWidget.currentLocation;
    final newLocation = widget.currentLocation;
    final locationChanged =
        oldLocation?.latitude != newLocation?.latitude ||
        oldLocation?.longitude != newLocation?.longitude;
    if (_styleLoaded &&
        (locationChanged || oldWidget.revision != widget.revision)) {
      unawaited(_syncMapData());
    }
  }

  void recenterTo(LatLng point) {
    final controller = _controller;
    if (controller == null) {
      _pendingCameraTarget = point;
      return;
    }
    _pendingCameraTarget = null;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(CameraPosition(target: point, zoom: 16)),
    );
  }

  void _onMapCreated(MapLibreMapController controller) {
    _controller = controller;
    final pendingTarget = _pendingCameraTarget;
    if (pendingTarget != null) recenterTo(pendingTarget);
  }

  void _onStyleLoaded() {
    _styleLoaded = true;
    unawaited(_syncMapData());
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
    final point = widget.currentLocation;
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
          myLocationEnabled: false,
        );
}
