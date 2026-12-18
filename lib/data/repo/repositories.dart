/// Repository 接口：这就是数据库模块的「规格」。
/// 测试针对接口写，实现可以替换（drift / 内存假实现）。
library;

import '../models.dart';

/// 记录与轨迹。
abstract interface class SessionRepository {
  /// 开始一次记录，返回新 id。status = recording。
  /// [timezone] 为 IANA 名称（如 Asia/Tokyo），用于归属日期。
  Future<int> startSession({
    required DateTime startTime,
    required String timezone,
    required double userWeightKg,
    ActivityType activityType = ActivityType.walking,
  });

  /// 暂停 / 继续。暂停时给最后一个轨迹点打 segmentBreak。
  Future<void> pauseSession(int id);
  Future<void> resumeSession(int id);

  /// 批量写入轨迹点和每秒样本。必须在一个事务内完成，要么全写要么全不写。
  /// 对已结束的记录写入应抛出 [StateError]。
  Future<void> appendPoints(
    int sessionId,
    List<TrackPointData> points, {
    List<SensorSampleData> samples = const [],
  });

  /// 结束记录：写入汇总、状态改 finished、更新 DailyStat。
  /// 返回 false 表示被视为过短而丢弃（距离 < 50 m 或时长 < 60 s，且 [discardIfTooShort] 为 true）。
  Future<bool> finishSession(
    int id, {
    required DateTime endTime,
    required SessionSummary summary,
    List<GaitSegmentData> segments = const [],
    bool discardIfTooShort = false,
  });

  Future<SessionRecord?> getSession(int id);

  /// 倒序（开始时间新→旧）。可按类型过滤，可分页。
  Future<List<SessionRecord>> listSessions({
    ActivityType? type,
    int limit = 50,
    int offset = 0,
  });

  /// 某本地日期的所有记录。
  Future<List<SessionRecord>> sessionsOn(DateTime localDate);

  Future<List<TrackPointData>> getTrackPoints(
    int sessionId, {
    bool includeFiltered = false,
  });
  Future<List<SensorSampleData>> getSamples(int sessionId);

  /// 删除记录及其轨迹点、样本、分段，并重算受影响日期的 DailyStat。
  Future<void> deleteSession(int id);

  /// 崩溃恢复：返回仍处于 recording / paused 的记录（App 被杀后下次启动用）。
  Future<List<SessionRecord>> findUnfinished();

  /// 把未结束的记录标记为 recovered，并按已落库的数据补算汇总、更新 DailyStat。
  Future<void> recoverSession(int id, {required SessionSummary summary});
}

/// 结束记录时由处理层算好的汇总。数据库不含公式。
class SessionSummary {
  const SessionSummary({
    required this.movingDurationS,
    required this.totalDurationS,
    required this.distanceM,
    required this.avgSpeedMps,
    required this.maxSpeedMps,
    required this.elevationGainM,
    required this.elevationLossM,
    required this.caloriesKcal,
    this.avgNoiseDb,
    this.avgTemperatureC,
    required this.walkDurationS,
    required this.runDurationS,
    required this.walkDistanceM,
    required this.runDistanceM,
    this.activityType,
  });

  final int movingDurationS;
  final int totalDurationS;
  final double distanceM;
  final double avgSpeedMps;
  final double maxSpeedMps;
  final double elevationGainM;
  final double elevationLossM;
  final double caloriesKcal;
  final double? avgNoiseDb;
  final double? avgTemperatureC;
  final int walkDurationS;
  final int runDurationS;
  final double walkDistanceM;
  final double runDistanceM;

  /// 缺省时由 walk / run 占比推断：只有步行 = walking，只有跑步 = running，两者都有 = mixed
  final ActivityType? activityType;
}

/// 步态分段与手动改标。
abstract interface class GaitRepository {
  Future<List<GaitSegmentData>> segmentsOf(int sessionId);

  /// 手动改标某一段。source 记为 manual，并用 [newCaloriesKcal] / [newDistanceM] 覆盖该段数值；
  /// 然后重算 Session 的 walk/run 汇总、activity_type、calories，并更新受影响日期的 DailyStat。
  /// 对 idle 段改标应抛出 [ArgumentError]。
  Future<void> relabelSegment(
    int segmentId, {
    required Gait gait,
    required double newCaloriesKcal,
    double? newDistanceM,
  });

  /// 自动判断重跑：不会覆盖 source = manual 的段。
  Future<void> replaceAutoSegments(
    int sessionId,
    List<GaitSegmentData> segments,
  );
}

/// 统计查询。数据来自 DailyStat 预聚合，不扫描轨迹点。
abstract interface class StatsRepository {
  Future<DailyStatData?> daily(DateTime localDate);

  /// 某月每天一条（有记录的日子）。
  Future<List<DailyStatData>> dailyInMonth(int year, int month);

  /// 某年 12 个月的汇总（无数据的月份距离为 0）。
  Future<List<StatSummary>> monthlyInYear(int year);

  Future<StatSummary> summaryForDay(DateTime localDate);
  Future<StatSummary> summaryForMonth(int year, int month);
  Future<StatSummary> summaryForYear(int year);

  /// 按记录开始时的本地日期重算某天（编辑 / 删除后调用）。
  Future<void> recomputeDay(DateTime localDate);
}

/// 用户资料与设置。
abstract interface class ProfileRepository {
  /// 无资料时返回 null（首次引导尚未完成）。
  Future<UserProfileData?> get();
  Future<void> save(UserProfileData profile);

  /// 监听变化（设置页开关）。
  Stream<UserProfileData?> watch();
}

/// 数据维护：统计数量、清除。
abstract interface class DataMaintenanceRepository {
  /// 已结束（含异常恢复）的记录条数。
  Future<int> finishedSessionCount();

  /// 删除所有记录及其轨迹点、样本、分段和日统计。个人资料保留。
  ///
  /// 还有未结束的记录（正在记录或暂停中）时抛出 [StateError]，
  /// 此时不删除任何数据。整个过程在一个事务里，要么全删要么全不删。
  Future<void> clearAllRecords();
}
