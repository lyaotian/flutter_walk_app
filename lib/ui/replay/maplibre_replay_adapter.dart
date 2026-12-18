import 'dart:async';

import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/walk_theme.dart';
import 'map_adapter.dart';
import 'map_geometry.dart';
import 'track_data.dart';

String _hex(Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

LatLng _ll(WalkGeoPoint p) => LatLng(p.lat, p.lng);

/// 用 MapLibre（OpenFreeMap 底图）实现 [WalkMapAdapter]：回放轨迹的真实地图。
///
/// 只用了实时记录页（maplibre_live_map.dart）里已经在用的接口：
/// addLine / removeLine / addCircle / updateCircle / removeCircle /
/// animateCamera(newCameraPosition)。镜头适配自己算（见 fitCamera），
/// 不依赖「适配边界」之类没有核对过的接口。
///
/// 地图和样式是异步加载的，而回放视图一打开就会调用 setTrack / fitTrack / setCursor。
/// 所以这里只记下最新的请求，等样式加载完成再统一画；
/// 画的过程中又来了新请求时，等当前这轮画完再重画一次，不并发操作地图。
class MapLibreReplayAdapter extends WalkMapAdapter {
  MapLibreReplayAdapter({required this.palette, this.onError});

  final WalkPalette palette;

  /// 画图出错时回调（比如地图被释放了）。出错不影响页面其他部分。
  final ValueChanged<Object>? onError;

  static const LatLng _fallbackCenter = LatLng(35.6595, 139.7005);
  static const int _levels = 12;
  static const double _followZoom = 16.5;

  MapLibreMapController? _controller;
  bool _styleLoaded = false;
  bool _disposed = false;
  Size _viewport = Size.zero;

  WalkTrack? _track;
  WalkTrackColoring _coloring = WalkTrackColoring.none;
  final List<Line> _lines = <Line>[];
  bool _drawing = false;
  bool _drawAgain = false;

  WalkTrackPoint? _cursor;
  Circle? _cursorCircle;
  bool _cursorSyncing = false;
  bool _cursorAgain = false;
  bool _follow = false;

  WalkTrack? _pendingFit;
  EdgeInsets _fitPadding = const EdgeInsets.all(48);

  bool get _ready => !_disposed && _controller != null && _styleLoaded;

  void _report(Object error, StackTrace stack) {
    debugPrint('回放地图更新失败：$error\n$stack');
    onError?.call(error);
  }

  LatLng _initialCenter() {
    final first = _track?.points.firstOrNull;
    return first == null ? _fallbackCenter : LatLng(first.lat, first.lng);
  }

  @override
  Widget buildMap(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      _viewport = Size(constraints.maxWidth, constraints.maxHeight);
      return MapLibreMap(
        styleString: MapLibreStyles.openfreemapLiberty,
        initialCameraPosition: CameraPosition(
          target: _initialCenter(),
          zoom: 15,
        ),
        onMapCreated: (controller) => _controller = controller,
        onStyleLoadedCallback: _onStyleLoaded,
        compassEnabled: false,
        myLocationEnabled: false,
      );
    },
  );

  void _onStyleLoaded() {
    _styleLoaded = true;
    // 样式重新加载后，之前画的线和点都没了，只留下引用会指向不存在的东西
    _lines.clear();
    _cursorCircle = null;
    unawaited(_syncTrack());
    unawaited(_applyFit());
    unawaited(_syncCursor());
  }

  // ---- 轨迹 ----

  @override
  Future<void> setTrack(
    WalkTrack track, {
    WalkTrackColoring coloring = WalkTrackColoring.none,
    List<double> stops = const [],
  }) {
    _track = track;
    _coloring = coloring;
    return _syncTrack();
  }

  Future<void> _syncTrack() async {
    if (!_ready) return;
    if (_drawing) {
      _drawAgain = true;
      return;
    }
    _drawing = true;
    try {
      do {
        _drawAgain = false;
        await _drawTrack();
      } while (_drawAgain && !_disposed);
    } catch (error, stack) {
      _report(error, stack);
    } finally {
      _drawing = false;
    }
  }

  Future<void> _drawTrack() async {
    final controller = _controller;
    if (controller == null) return;

    for (final line in List<Line>.of(_lines)) {
      try {
        await controller.removeLine(line);
      } catch (_) {
        // 线已经不在了（样式重载过），忽略
      }
    }
    _lines.clear();

    final track = _track;
    if (track == null || track.length < 2) return;

    // 先画一层白色描边，再在上面画彩色线，和实时记录页的轨迹样式一致
    for (final segment in splitTrackSegments(track)) {
      if (_drawAgain || _disposed) return;
      _lines.add(
        await controller.addLine(
          LineOptions(
            geometry: segment.map(_ll).toList(growable: false),
            lineColor: _hex(palette.trackCasing),
            lineWidth: 9,
            lineOpacity: 1,
            lineJoin: 'round',
          ),
        ),
      );
    }

    final fractions = walkColorFractions(track, _coloring);
    final ramp = _coloring == WalkTrackColoring.elevation
        ? palette.elevationRamp
        : palette.speedRamp;
    for (final run in buildTrackRuns(
      track,
      fractions: fractions,
      levels: _levels,
    )) {
      if (_drawAgain || _disposed) return;
      final color = _coloring == WalkTrackColoring.none
          ? palette.track
          : walkSampleRamp(ramp, run.level / (_levels - 1));
      _lines.add(
        await controller.addLine(
          LineOptions(
            geometry: run.points.map(_ll).toList(growable: false),
            lineColor: _hex(color),
            lineWidth: 5.5,
            lineOpacity: 1,
            lineJoin: 'round',
          ),
        ),
      );
    }
  }

  // ---- 当前位置 ----

  @override
  Future<void> setCursor(WalkTrackPoint? point) {
    _cursor = point;
    return _syncCursor();
  }

  Future<void> _syncCursor() async {
    if (!_ready) return;
    if (_cursorSyncing) {
      _cursorAgain = true;
      return;
    }
    _cursorSyncing = true;
    try {
      do {
        _cursorAgain = false;
        await _applyCursor();
      } while (_cursorAgain && !_disposed);
    } catch (error, stack) {
      _report(error, stack);
    } finally {
      _cursorSyncing = false;
    }
  }

  Future<void> _applyCursor() async {
    final controller = _controller;
    if (controller == null) return;
    final point = _cursor;
    final existing = _cursorCircle;
    if (point == null) {
      if (existing != null) {
        await controller.removeCircle(existing);
        _cursorCircle = null;
      }
      return;
    }
    final target = LatLng(point.lat, point.lng);
    final options = CircleOptions(
      geometry: target,
      circleRadius: 8,
      circleColor: _hex(palette.track),
      circleStrokeWidth: 4,
      circleStrokeColor: '#FFFFFF',
    );
    if (existing == null) {
      _cursorCircle = await controller.addCircle(options);
    } else {
      await controller.updateCircle(existing, options);
    }
    if (_follow) {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: target, zoom: _followZoom),
        ),
      );
    }
  }

  // ---- 镜头 ----

  @override
  Future<void> fitTrack(
    WalkTrack track, {
    EdgeInsets padding = const EdgeInsets.all(48),
  }) {
    _pendingFit = track;
    _fitPadding = padding;
    return _applyFit();
  }

  Future<void> _applyFit() async {
    final track = _pendingFit;
    final controller = _controller;
    if (track == null || !_ready || controller == null) return;
    if (_viewport.isEmpty) return; // 还没布局完，等下一次
    final fit = fitCamera(track, viewport: _viewport, padding: _fitPadding);
    if (fit == null) return;
    _pendingFit = null;
    try {
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(fit.lat, fit.lng), zoom: fit.zoom),
        ),
      );
    } catch (error, stack) {
      _report(error, stack);
    }
  }

  @override
  Future<void> followCursor(bool follow) {
    _follow = follow;
    return _syncCursor();
  }

  @override
  void dispose() {
    _disposed = true;
    _controller = null;
    _lines.clear();
    _cursorCircle = null;
  }
}
