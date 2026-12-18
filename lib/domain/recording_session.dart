import 'dart:async';

import 'package:geolocator/geolocator.dart' show Position;

import '../data/models.dart';
import '../data/repo/repositories.dart';
import 'calories.dart';
import 'track_math.dart';

/// 过短记录的阈值（设计文档 7.3：距离 < 50 m 或时长 < 1 分钟）。
const double kMinSessionDistanceM = 50;
const int kMinSessionDurationS = 60;

bool isTooShortSession({
  required double distanceM,
  required int totalSeconds,
}) => distanceM < kMinSessionDistanceM || totalSeconds < kMinSessionDurationS;

/// 把实时定位和数据库接起来。
///
/// 流程：
///   start → 每个定位点 [onPosition] 先进内存缓冲 → 每 [flushInterval] 批量写库
///   → pause（先写完缓冲，再打断点）→ resume → finish（写汇总、更新统计）
///
/// 崩溃时最多丢失最近 [flushInterval] 内的点（设计文档 8.3）。
/// 本类不依赖 Flutter 界面，可以直接在单元测试里驱动。
class RecordingSession {
  RecordingSession({
    required this.sessions,
    required this.profile,
    this.flushInterval = const Duration(seconds: 5),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final SessionRepository sessions;
  final ProfileRepository profile;
  final Duration flushInterval;
  final DateTime Function() _clock;

  int? _id;
  double _weightKg = kDefaultWeightKg;
  bool _usedDefaultWeight = false;
  final List<TrackPointData> _buffer = <TrackPointData>[];
  final ElevationAccumulator _elevation = ElevationAccumulator();
  Timer? _timer;
  Future<void> _chain = Future<void>.value();

  /// 最近一次写库失败的原因；成功后清空。
  Object? flushError;

  bool get isActive => _id != null;
  int? get id => _id;
  double get weightKg => _weightKg;

  /// 没有用户资料，用了默认体重。界面应提示「卡路里按默认体重估算」。
  bool get usedDefaultWeight => _usedDefaultWeight;

  /// 还在内存里、没写进数据库的点数。
  int get pendingPoints => _buffer.length;

  Future<int> start({required String timezone}) async {
    if (_id != null) throw StateError('已经在记录中');
    final p = await profile.get();
    _usedDefaultWeight = p == null;
    _weightKg = p?.weightKg ?? kDefaultWeightKg;
    final newId = await sessions.startSession(
      startTime: _clock(),
      timezone: timezone,
      userWeightKg: _weightKg,
    );
    _id = newId;
    _buffer.clear();
    _elevation.reset();
    flushError = null;
    _timer?.cancel();
    _timer = Timer.periodic(flushInterval, (_) => unawaited(flush()));
    return newId;
  }

  /// 接上一条没结束的记录继续记（崩溃恢复后用户选了「继续记录」）。
  ///
  /// 体重沿用记录开始时的，不取现在的资料，和原来的卡路里口径保持一致。
  /// [acceptedPoints] 是已落库的有效点（按时间顺序），用来重建累计爬升，
  /// 这样接着记之后的爬升是在原来的基础上累加，不会从头算。
  Future<void> attach({
    required SessionRecord record,
    required Iterable<TrackPointData> acceptedPoints,
  }) async {
    if (_id != null) throw StateError('已经在记录中');
    final p = await profile.get();
    _usedDefaultWeight = p == null;
    _weightKg = record.userWeightKg;
    _id = record.id;
    _buffer.clear();
    _elevation.reset();
    for (final point in acceptedPoints) {
      final altitude = point.altitudeM;
      if (altitude != null && altitude.isFinite) _elevation.add(altitude);
    }
    flushError = null;
    _timer?.cancel();
    _timer = Timer.periodic(flushInterval, (_) => unawaited(flush()));
  }

  /// 接 WalkGpsTracker.onPosition。[accepted] 为 false 的点也保存，标记为已过滤。
  void onPosition(Position position, bool accepted) {
    if (_id == null) return;
    final lat = position.latitude;
    final lng = position.longitude;
    // 非法坐标会让整批写入失败，这里先挡掉
    if (!lat.isFinite || !lng.isFinite || lat.abs() > 90 || lng.abs() > 180) {
      return;
    }
    final altitude = position.altitude.isFinite ? position.altitude : null;
    _buffer.add(
      TrackPointData(
        timestamp: position.timestamp,
        latitude: lat,
        longitude: lng,
        altitudeM: altitude,
        horizontalAccuracyM: position.accuracy.isFinite
            ? position.accuracy
            : null,
        speedMps: position.speed.isFinite && position.speed >= 0
            ? position.speed
            : null,
        bearing:
            position.heading.isFinite &&
                position.heading >= 0 &&
                position.heading < 360
            ? position.heading
            : null,
        isFiltered: !accepted,
      ),
    );
    if (accepted && altitude != null) _elevation.add(altitude);
  }

  /// 把缓冲里的点写进数据库。多次调用会排队，不会并发写。
  /// 失败时点放回缓冲，等下一次重试，原因记在 [flushError]。
  Future<void> flush() {
    final current = _id;
    if (current == null || _buffer.isEmpty) return _chain;
    final batch = List<TrackPointData>.of(_buffer);
    _buffer.clear();
    _chain = _chain.then((_) async {
      try {
        await sessions.appendPoints(current, batch);
        flushError = null;
      } catch (e) {
        flushError = e;
        _buffer.insertAll(0, batch);
      }
    });
    return _chain;
  }

  /// 暂停：先把缓冲写完，再让数据库在最后一个点打上断点。
  Future<void> pause() async {
    final current = _id;
    if (current == null) return;
    await flush();
    await sessions.pauseSession(current);
  }

  Future<void> resume() async {
    final current = _id;
    if (current == null) return;
    await sessions.resumeSession(current);
  }

  /// 估算卡路里（界面在结束确认框里显示用）。
  double estimateKcal({required double distanceM, required int movingSeconds}) {
    final kmh = movingSeconds > 0 ? distanceM / movingSeconds * 3.6 : 0.0;
    return estimateWalkingKcal(
      avgSpeedKmh: kmh,
      movingSeconds: movingSeconds,
      weightKg: _weightKg,
    );
  }

  /// 结束并保存。仍有点没能写进数据库时抛出异常，不会悄悄丢数据，状态保持不变可重试。
  Future<void> finish({
    required double distanceM,
    required int movingSeconds,
    required int totalSeconds,
    required double maxSpeedKmh,
  }) async {
    final current = _requireId();
    await flush();
    if (_buffer.isNotEmpty) {
      throw StateError('还有 ${_buffer.length} 个轨迹点没能写入数据库：$flushError');
    }
    final moving = movingSeconds > totalSeconds ? totalSeconds : movingSeconds;
    final avgMps = moving > 0 ? distanceM / moving : 0.0;
    final summary = SessionSummary(
      movingDurationS: moving,
      totalDurationS: totalSeconds,
      distanceM: distanceM,
      avgSpeedMps: avgMps,
      maxSpeedMps: maxSpeedKmh / 3.6,
      elevationGainM: _elevation.gain,
      elevationLossM: _elevation.loss,
      caloriesKcal: estimateKcal(distanceM: distanceM, movingSeconds: moving),
      walkDurationS: moving,
      runDurationS: 0,
      walkDistanceM: distanceM,
      runDistanceM: 0,
      activityType: ActivityType.walking,
    );
    await sessions.finishSession(current, endTime: _clock(), summary: summary);
    _reset();
  }

  /// 丢弃这次记录（过短且用户选择不保存时）。
  Future<void> discard() async {
    final current = _id;
    if (current == null) return;
    await _chain;
    await sessions.deleteSession(current);
    _reset();
  }

  int _requireId() {
    final current = _id;
    if (current == null) throw StateError('当前没有正在进行的记录');
    return current;
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _id = null;
    _buffer.clear();
    _elevation.reset();
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}
