import '../data/models.dart';
import '../data/repo/repositories.dart';
import 'track_math.dart';

/// 一条没有正常结束的记录，以及按已落库的轨迹点算出的汇总。
class UnfinishedSession {
  const UnfinishedSession({
    required this.record,
    required this.summary,
    required this.pointCount,
  });

  final SessionRecord record;
  final SessionSummary summary;
  final int pointCount;
}

/// App 启动时调用：找出被系统杀掉、还停在 recording / paused 的记录。
Future<List<UnfinishedSession>> loadUnfinishedSessions(
  SessionRepository sessions,
) async {
  final list = await sessions.findUnfinished();
  final result = <UnfinishedSession>[];
  for (final r in list) {
    final points = await sessions.getTrackPoints(r.id);
    result.add(
      UnfinishedSession(
        record: r,
        summary: summarizeStoredPoints(points, weightKg: r.userWeightKg),
        pointCount: points.length,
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
