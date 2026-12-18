import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import 'sampling_mode.dart';

class WalkGpsTracker extends ChangeNotifier {
  StreamSubscription<Position>? _subscription;
  final List<List<LatLng>> _segments = <List<LatLng>>[];
  Position? _previousAccepted;
  Position? _currentPosition;
  Object? _streamError;
  double _distanceMeters = 0;
  double _movingDurationSeconds = 0;
  double _speedKmh = 0;
  double _maxSpeedKmh = 0;
  double _accuracyMeters = 0;
  double? _headingDegrees;
  int _revision = 0;

  bool get isListening => _subscription != null;
  Object? get streamError => _streamError;
  Position? get currentPosition => _currentPosition;
  double get distanceMeters => _distanceMeters;
  int get movingDurationSeconds => _movingDurationSeconds.round();
  double get speedKmh => _speedKmh;
  double get maxSpeedKmh => _maxSpeedKmh;
  double get accuracyMeters => _accuracyMeters;
  double? get headingDegrees => _headingDegrees;
  int get revision => _revision;

  LatLng? get currentLatLng {
    final position = _currentPosition;
    return position == null
        ? null
        : LatLng(position.latitude, position.longitude);
  }

  List<List<LatLng>> get routeSegments => List<List<LatLng>>.unmodifiable(
    _segments.map((segment) => List<LatLng>.unmodifiable(segment)),
  );

  Future<Position> locateCurrentPosition() async {
    await _ensureLocationPermission();
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  /// 开始（或继续）定位。[mode] 决定采样间隔和精度，只在这一次定位流里生效。
  Future<void> start({
    WalkSamplingMode mode = WalkSamplingMode.standard,
  }) async {
    if (_subscription != null) return;

    await _ensureLocationPermission();
    final platform = defaultTargetPlatform;
    if (platform == TargetPlatform.iOS) await _ensurePreciseLocation();
    _streamError = null;
    beginSegment();

    final settings = locationSettingsFor(
      mode,
      android: platform == TargetPlatform.android,
      ios: platform == TargetPlatform.iOS,
    );

    _subscription = Geolocator.getPositionStream(locationSettings: settings)
        .listen(
          processPosition,
          onError: (Object error) {
            _streamError = error;
            unawaited(pause());
          },
        );
    notifyListeners();
  }

  Future<void> ensureLocationPermission() => _ensureLocationPermission();

  /// iOS 14 起用户可以关掉「精确位置」。关掉后误差常常有几公里，
  /// 每个点都会被「精度大于 30 米丢弃」的规则过滤掉，记下来是一条空轨迹，
  /// 所以开始记录前先拦下来，告诉用户去哪里打开。
  /// 只在开始记录时检查：「定位到当前位置」用模糊位置也够用。
  Future<void> _ensurePreciseLocation() async {
    final LocationAccuracyStatus status;
    try {
      status = await Geolocator.getLocationAccuracy();
    } catch (error) {
      // 查不到时不拦，按原样开始
      debugPrint('查询精确位置开关失败：$error');
      return;
    }
    if (status == LocationAccuracyStatus.reduced) {
      throw const WalkGpsException(kPreciseLocationOffMessage);
    }
  }

  @visibleForTesting
  void beginSegment() {
    _previousAccepted = null;
    _segments.add(<LatLng>[]);
  }

  Future<void> _ensureLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const WalkGpsException('请先开启设备定位服务。');
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever ||
        permission == LocationPermission.unableToDetermine) {
      throw const WalkGpsException('没有定位权限，请在系统设置中允许定位。');
    }
  }

  /// 接上一次被中断的记录：灌入已有的距离、时长、最高速度和轨迹。
  ///
  /// 必须在定位停止时调用（先 [clear]）。之后点「继续」会走 [start]，
  /// 它会另开一段新轨迹，所以中断期间的空白不会被连成线，也不会多算距离。
  void restore({
    required double distanceMeters,
    required int movingSeconds,
    required double maxSpeedKmh,
    required List<List<LatLng>> segments,
  }) {
    if (_subscription != null) {
      throw StateError('定位还在进行，不能恢复记录');
    }
    _segments
      ..clear()
      ..addAll(
        segments.where((s) => s.isNotEmpty).map((s) => List<LatLng>.of(s)),
      );
    _previousAccepted = null;
    _currentPosition = null;
    _distanceMeters = distanceMeters.isFinite && distanceMeters > 0
        ? distanceMeters
        : 0;
    _movingDurationSeconds = movingSeconds > 0 ? movingSeconds.toDouble() : 0;
    _maxSpeedKmh = maxSpeedKmh.isFinite && maxSpeedKmh > 0 ? maxSpeedKmh : 0;
    _speedKmh = 0;
    _accuracyMeters = 0;
    _headingDegrees = null;
    _streamError = null;
    _revision++;
    notifyListeners();
  }

  Future<void> pause() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    _previousAccepted = null;
    _speedKmh = 0;
    notifyListeners();
  }

  Future<void> clear() async {
    await pause();
    _segments.clear();
    _previousAccepted = null;
    _currentPosition = null;
    _distanceMeters = 0;
    _movingDurationSeconds = 0;
    _speedKmh = 0;
    _maxSpeedKmh = 0;
    _accuracyMeters = 0;
    _headingDegrees = null;
    _revision++;
    notifyListeners();
  }

  /// 每处理一个定位点后回调。[accepted] 为 false 表示该点被过滤
  /// （精度差、漂移或原地抖动）：不计入距离，但原始点仍应保存（is_filtered = true）。
  void Function(Position position, bool accepted)? onPosition;

  @visibleForTesting
  void processPosition(Position position) {
    final accepted = _evaluatePosition(position);
    onPosition?.call(position, accepted);
  }

  bool _evaluatePosition(Position position) {
    if (_segments.isEmpty) beginSegment();
    _accuracyMeters = position.accuracy;
    _currentPosition = position;
    if (position.speed.isFinite &&
        position.speed >= 0.5 &&
        position.heading.isFinite &&
        position.heading >= 0 &&
        position.heading < 360) {
      _headingDegrees = position.heading;
    }
    if (!position.accuracy.isFinite || position.accuracy > 30) {
      _speedKmh = _usableSpeedKmh(position.speed);
      notifyListeners();
      return false;
    }

    final point = LatLng(position.latitude, position.longitude);
    final previous = _previousAccepted;
    if (previous == null) {
      _previousAccepted = position;
      _speedKmh = 0;
      _segments.last.add(point);
      _revision++;
      notifyListeners();
      return true;
    }

    final elapsedSeconds =
        position.timestamp.difference(previous.timestamp).inMilliseconds / 1000;
    if (elapsedSeconds <= 0) {
      _speedKmh = 0;
      notifyListeners();
      return false;
    }

    final distance = Geolocator.distanceBetween(
      previous.latitude,
      previous.longitude,
      position.latitude,
      position.longitude,
    );
    final speedMps = distance / elapsedSeconds;

    if (distance < 2 || speedMps > (25 / 3.6)) {
      _speedKmh = distance < 2 ? _usableSpeedKmh(position.speed) : 0;
      notifyListeners();
      return false;
    }

    _previousAccepted = position;
    _distanceMeters += distance;
    _movingDurationSeconds += elapsedSeconds;
    _speedKmh = speedMps * 3.6;
    if (_speedKmh > _maxSpeedKmh) _maxSpeedKmh = _speedKmh;
    _segments.last.add(point);
    _revision++;
    notifyListeners();
    return true;
  }

  double _usableSpeedKmh(double speedMetersPerSecond) {
    if (!speedMetersPerSecond.isFinite || speedMetersPerSecond < 0) return 0;
    final speedKmh = speedMetersPerSecond * 3.6;
    return speedKmh <= 25 ? speedKmh : 0;
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }
}

/// iOS 关掉了「精确位置」时的提示。
const String kPreciseLocationOffMessage =
    '「精确位置」已关闭，无法记录轨迹。请到 设置 › 本 App › 位置，打开「精确位置」。';

class WalkGpsException implements Exception {
  const WalkGpsException(this.message);

  final String message;

  @override
  String toString() => message;
}
