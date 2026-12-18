/// 桌面小组件要显示的数据。纯 Dart，方便测试。
///
/// 原生那一侧只负责画，所以文字在这里就格式化好，和 App 里其他地方保持一致。
library;

import '../data/repo/repositories.dart';
import '../domain/formatters.dart';
import '../domain/time_zone_utils.dart';

/// yyyy-MM-dd，按手机当前时区的本地日期。
String widgetDateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';

/// 小组件上能看到的三种状态。
enum WalkWidgetPhase { idle, recording, paused }

/// 小组件上的按钮发回 App 的指令。
enum WalkWidgetAction {
  start,
  pause,
  resume,
  stop;

  /// 不认识的名字返回 null，不会抛异常。
  static WalkWidgetAction? fromName(String? name) {
    for (final action in values) {
      if (action.name == name) return action;
    }
    return null;
  }
}

/// 「待开始」时显示的今日概览。
class WalkWidgetIdleData {
  const WalkWidgetIdleData({
    required this.dateKey,
    required this.km,
    required this.count,
    required this.duration,
    required this.lastTime,
  });

  /// 还没读到数据库时用的占位：今天什么都没有。
  factory WalkWidgetIdleData.empty(DateTime now) => WalkWidgetIdleData(
    dateKey: widgetDateKey(now),
    km: '0.00',
    count: 0,
    duration: '0 分',
    lastTime: '—',
  );

  /// 这份数据属于哪一天（yyyy-MM-dd）。过了午夜，原生据此把今日数字清零。
  final String dateKey;

  /// 今天已走，公里，如 `3.60`
  final String km;

  /// 今天的记录次数
  final int count;

  /// 今天累计的移动时长，如 `42 分`
  final String duration;

  /// 今天最近一次的开始时间，如 `18:26`；没有记录是 `—`
  final String lastTime;
}

/// 记录中 / 已暂停时的实时数据。
class WalkWidgetLive {
  const WalkWidgetLive({
    this.phase = WalkWidgetPhase.idle,
    this.distanceM = 0,
    this.elapsed = Duration.zero,
    this.speedKmh = 0,
    this.gpsLabel,
  });

  static const WalkWidgetLive idle = WalkWidgetLive();

  final WalkWidgetPhase phase;
  final double distanceM;
  final Duration elapsed;
  final double speedKmh;

  /// 如 `±5 m`
  final String? gpsLabel;
}

/// 推给原生的完整快照。
class WalkWidgetSnapshot {
  const WalkWidgetSnapshot({
    required this.phase,
    required this.idle,
    required this.liveKm,
    required this.liveElapsedMs,
    required this.liveSpeed,
    required this.gps,
  });

  final WalkWidgetPhase phase;
  final WalkWidgetIdleData idle;
  final String liveKm;
  final int liveElapsedMs;
  final String liveSpeed;
  final String gps;

  /// MethodChannel 传的参数。键名要和 Kotlin 里 WalkWidgetStore 读的一致。
  Map<String, Object> toMap() => <String, Object>{
    'phase': phase.name,
    'date': idle.dateKey,
    'todayKm': idle.km,
    'todayCount': idle.count,
    'todayDuration': idle.duration,
    'lastTime': idle.lastTime,
    'liveKm': liveKm,
    'liveElapsedMs': liveElapsedMs,
    'liveSpeed': liveSpeed,
    'gps': gps,
  };
}

/// 把今日概览和实时数据合成一份快照。
///
/// 待开始时，实时那几项没有意义，一律给空值，免得小组件显示上一次的残留。
WalkWidgetSnapshot buildWidgetSnapshot(
  WalkWidgetIdleData idle,
  WalkWidgetLive live,
) {
  if (live.phase == WalkWidgetPhase.idle) {
    return WalkWidgetSnapshot(
      phase: WalkWidgetPhase.idle,
      idle: idle,
      liveKm: '0.00',
      liveElapsedMs: 0,
      liveSpeed: '—',
      gps: '',
    );
  }
  final recording = live.phase == WalkWidgetPhase.recording;
  final speed = recording && live.speedKmh.isFinite && live.speedKmh > 0
      ? live.speedKmh.toStringAsFixed(1)
      : '—';
  final ms = live.elapsed.inMilliseconds;
  final distance = live.distanceM.isFinite && live.distanceM > 0
      ? live.distanceM
      : 0.0;
  return WalkWidgetSnapshot(
    phase: live.phase,
    idle: idle,
    liveKm: fmtKm(distance),
    liveElapsedMs: ms < 0 ? 0 : ms,
    liveSpeed: speed,
    gps: live.gpsLabel ?? '',
  );
}

/// 从数据库读今天的概览。
Future<WalkWidgetIdleData> loadWidgetIdleData(
  StatsRepository stats,
  SessionRepository sessions,
  DateTime now,
) async {
  final today = DateTime(now.year, now.month, now.day);
  final summary = await stats.summaryForDay(today);
  final list = await sessions.sessionsOn(today);
  var lastTime = '—';
  if (list.isNotEmpty) {
    // sessionsOn 按开始时间升序，最后一条就是最近一次
    final last = list.last;
    final t = localTimeIn(last.startTime, last.timezone);
    lastTime = '${two(t.hour)}:${two(t.minute)}';
  }
  return WalkWidgetIdleData(
    dateKey: widgetDateKey(today),
    km: fmtKm(summary.distanceM),
    count: summary.sessionCount,
    duration: fmtHm(summary.durationS),
    lastTime: lastTime,
  );
}
