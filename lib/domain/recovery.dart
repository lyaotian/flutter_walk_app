import '../data/models.dart';
import '../data/repo/repositories.dart';
import 'track_math.dart';

/// 中断超过这么久（以最后一个定位点为准）就不再提供「继续记录」。
/// 隔了太久，用户早就不在原来的步行里了，接着记只会把两段无关的路混在一起。
const Duration kMaxResumeAge = Duration(hours: 3);

/// 接着记录所需要的状态，全部由已落库的轨迹点重新算出。
///
/// 不另存检查点：数据库里的点就是唯一的事实来源，不会出现「检查点和点对不上」，
/// 也不需要改表结构。代价是总时长是按点的时间推算的，和被杀掉前秒表上的数
/// 最多差几秒（最后一批没来得及写库的点，以及最后一个点之后的那一小段）。
class ResumeState {
  const ResumeState({
    required this.distanceM,
    required this.movingSeconds,
    required this.totalSeconds,
    required this.maxSpeedKmh,
    required this.segments,
    required this.lastPointTime,
  });

  static const ResumeState empty = ResumeState(
    distanceM: 0,
    movingSeconds: 0,
    totalSeconds: 0,
    maxSpeedKmh: 0,
    segments: <List<TrackPointData>>[],
    lastPointTime: null,
  );

  final double distanceM;

  /// 有效移动的时长（相邻有效点的时间差之和）
  final int movingSeconds;

  /// 总时长：所有点（含被过滤的）的时间跨度，暂停造成的空白不算
  final int totalSeconds;
  final double maxSpeedKmh;

  /// 有效点，按暂停断点分成若干段，每段非空
  final List<List<TrackPointData>> segments;

  /// 最后一个点（含被过滤的）的时间；没有点是 null
  final DateTime? lastPointTime;

  /// 所有有效点，按时间顺序。
  List<TrackPointData> get acceptedPoints => <TrackPointData>[
    for (final s in segments) ...s,
  ];
}

/// 一次扫描算出 [ResumeState]。[all] 要包含被过滤的点，并按时间升序。
///
/// 规则和实时记录一致：
/// - 暂停断点（segmentBreak）之后不连线、不累计，断点标在被过滤的点上也一样；
/// - 相邻有效点之间速度超过 25 km/h 视为漂移，不累计距离和时长；
/// - 总时长看所有点，所以站着不动（点被过滤）的时间也算。
ResumeState buildResumeState(List<TrackPointData> all) {
  const maxDriftMps = 25 / 3.6;
  var distance = 0.0;
  var moving = 0.0;
  var total = 0.0;
  var maxMps = 0.0;
  final segments = <List<TrackPointData>>[<TrackPointData>[]];
  TrackPointData? previous;
  TrackPointData? previousAccepted;

  for (final p in all) {
    final before = previous;
    if (before != null && !before.segmentBreak) {
      final dt = p.timestamp.difference(before.timestamp).inMilliseconds / 1000;
      if (dt > 0) total += dt;
    }
    if (!p.isFiltered) {
      final last = previousAccepted;
      if (last != null) {
        final dt = p.timestamp.difference(last.timestamp).inMilliseconds / 1000;
        if (dt > 0) {
          final d = haversineM(
            last.latitude,
            last.longitude,
            p.latitude,
            p.longitude,
          );
          final v = d / dt;
          if (v <= maxDriftMps) {
            distance += d;
            moving += dt;
            if (v > maxMps) maxMps = v;
          }
        }
      }
      segments.last.add(p);
      previousAccepted = p;
    }
    if (p.segmentBreak) {
      if (segments.last.isNotEmpty) segments.add(<TrackPointData>[]);
      previousAccepted = null;
    }
    previous = p;
  }
  segments.removeWhere((s) => s.isEmpty);

  final movingS = moving.round();
  final totalS = total.round();
  return ResumeState(
    distanceM: distance,
    movingSeconds: movingS,
    totalSeconds: totalS < movingS ? movingS : totalS,
    maxSpeedKmh: maxMps * 3.6,
    segments: segments,
    lastPointTime: all.isEmpty ? null : all.last.timestamp,
  );
}

/// 一条没有正常结束的记录，以及按已落库的轨迹点算出的汇总。
class UnfinishedSession {
  const UnfinishedSession({
    required this.record,
    required this.summary,
    required this.pointCount,
    this.resume = ResumeState.empty,
  });

  final SessionRecord record;
  final SessionSummary summary;

  /// 有效点的个数（不含被过滤的）
  final int pointCount;

  /// 接着记录要用的状态
  final ResumeState resume;

  /// 能不能接着记：至少有一个有效点，并且最后一个点离 [now] 不超过 [kMaxResumeAge]。
  bool canResume(DateTime now) {
    final last = resume.lastPointTime;
    if (last == null || resume.segments.isEmpty) return false;
    return now.difference(last) <= kMaxResumeAge;
  }
}

/// App 启动时调用：找出被系统杀掉、还停在 recording / paused 的记录。
Future<List<UnfinishedSession>> loadUnfinishedSessions(
  SessionRepository sessions,
) async {
  final list = await sessions.findUnfinished();
  final result = <UnfinishedSession>[];
  for (final r in list) {
    // 取全部点（含被过滤的）：总时长和暂停断点都要看它们
    final all = await sessions.getTrackPoints(r.id, includeFiltered: true);
    final accepted = all.where((p) => !p.isFiltered).toList();
    result.add(
      UnfinishedSession(
        record: r,
        summary: summarizeStoredPoints(all, weightKg: r.userWeightKg),
        pointCount: accepted.length,
        resume: buildResumeState(all),
      ),
    );
  }
  return result;
}

/// 保存恢复的记录（状态变为 recovered，计入统计）。
Future<void> saveUnfinishedSession(
  SessionRepository sessions,
  UnfinishedSession u,
) => sessions.recoverSession(u.record.id, summary: u.summary);

/// 丢弃恢复的记录。
Future<void> discardUnfinishedSession(
  SessionRepository sessions,
  UnfinishedSession u,
) => sessions.deleteSession(u.record.id);
