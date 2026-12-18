/// 数据层领域模型与枚举。纯 Dart，不依赖 drift，方便 UI 与测试引用。
library;

import 'package:meta/meta.dart';

/// 运动类型（Session.activity_type）。枚举保留扩展，后续加入 cycling 等。
enum ActivityType { walking, running, mixed }

/// 记录状态（Session.status）。
enum SessionStatus { recording, paused, finished, recovered }

/// 步态（GaitSegment.gait / SensorSample.gait）。
enum Gait { walk, run, idle }

/// 步态来源。manual 表示用户手动改标，不再被自动判断覆盖。
enum GaitSource { auto, manual }

enum Sex { male, female, undisclosed }

enum UnitSystem { metric, imperial }

/// 温度来源。v1 固定 weatherApi。
enum TemperatureSource { weatherApi }

/// 一次记录（Session）。
@immutable
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.activityType,
    required this.startTime,
    this.endTime,
    required this.timezone,
    required this.status,
    this.movingDurationS = 0,
    this.totalDurationS = 0,
    this.distanceM = 0,
    this.avgSpeedMps = 0,
    this.maxSpeedMps = 0,
    this.elevationGainM = 0,
    this.elevationLossM = 0,
    this.caloriesKcal = 0,
    this.avgNoiseDb,
    this.avgTemperatureC,
    required this.userWeightKg,
    this.walkDurationS = 0,
    this.runDurationS = 0,
    this.walkDistanceM = 0,
    this.runDistanceM = 0,
    this.userId,
    this.syncStatus = 'local',
  });

  final int id;
  final ActivityType activityType;

  /// UTC 时刻
  final DateTime startTime;
  final DateTime? endTime;

  /// 记录开始时的 IANA 时区，如 Asia/Tokyo。归属日期按它换算。
  final String timezone;
  final SessionStatus status;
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

  /// 记录时的体重快照
  final double userWeightKg;
  final int walkDurationS;
  final int runDurationS;
  final double walkDistanceM;
  final double runDistanceM;

  /// 预留给云同步（14.4）：v1 恒为 null / 'local'
  final String? userId;
  final String syncStatus;

  SessionRecord copyWith({
    ActivityType? activityType,
    DateTime? endTime,
    SessionStatus? status,
    int? movingDurationS,
    int? totalDurationS,
    double? distanceM,
    double? avgSpeedMps,
    double? maxSpeedMps,
    double? elevationGainM,
    double? elevationLossM,
    double? caloriesKcal,
    double? avgNoiseDb,
    double? avgTemperatureC,
    int? walkDurationS,
    int? runDurationS,
    double? walkDistanceM,
    double? runDistanceM,
  }) => SessionRecord(
    id: id,
    activityType: activityType ?? this.activityType,
    startTime: startTime,
    endTime: endTime ?? this.endTime,
    timezone: timezone,
    status: status ?? this.status,
    movingDurationS: movingDurationS ?? this.movingDurationS,
    totalDurationS: totalDurationS ?? this.totalDurationS,
    distanceM: distanceM ?? this.distanceM,
    avgSpeedMps: avgSpeedMps ?? this.avgSpeedMps,
    maxSpeedMps: maxSpeedMps ?? this.maxSpeedMps,
    elevationGainM: elevationGainM ?? this.elevationGainM,
    elevationLossM: elevationLossM ?? this.elevationLossM,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    avgNoiseDb: avgNoiseDb ?? this.avgNoiseDb,
    avgTemperatureC: avgTemperatureC ?? this.avgTemperatureC,
    userWeightKg: userWeightKg,
    walkDurationS: walkDurationS ?? this.walkDurationS,
    runDurationS: runDurationS ?? this.runDurationS,
    walkDistanceM: walkDistanceM ?? this.walkDistanceM,
    runDistanceM: runDistanceM ?? this.runDistanceM,
    userId: userId,
    syncStatus: syncStatus,
  );
}

/// 轨迹点（TrackPoint）。
@immutable
class TrackPointData {
  const TrackPointData({
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.altitudeM,
    this.horizontalAccuracyM,
    this.speedMps,
    this.bearing,
    this.isFiltered = false,
    this.segmentBreak = false,
  });

  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double? altitudeM;
  final double? horizontalAccuracyM;
  final double? speedMps;
  final double? bearing;

  /// 被判定为异常点（漂移等）。原始点保留，展示和累计时跳过。
  final bool isFiltered;

  /// true = 该点之后轨迹断开（暂停恢复处不连线）
  final bool segmentBreak;
}

/// 每秒聚合样本（SensorSample）。
@immutable
class SensorSampleData {
  const SensorSampleData({
    required this.timestamp,
    this.accelMean,
    this.accelPeak,
    this.stepCount,
    this.cadenceSpm,
    this.gait,
    this.gaitSource = GaitSource.auto,
    this.noiseDb,
    this.pressureHpa,
    this.temperatureC,
    this.temperatureSource,
  });

  final DateTime timestamp;
  final double? accelMean;
  final double? accelPeak;
  final int? stepCount;
  final double? cadenceSpm;
  final Gait? gait;
  final GaitSource gaitSource;
  final double? noiseDb;
  final double? pressureHpa;
  final double? temperatureC;
  final TemperatureSource? temperatureSource;
}

/// 步态分段（GaitSegment）：连续同类型的一段。
@immutable
class GaitSegmentData {
  const GaitSegmentData({
    this.id,
    required this.sessionId,
    required this.start,
    required this.end,
    required this.gait,
    this.source = GaitSource.auto,
    this.distanceM = 0,
    this.caloriesKcal = 0,
  });

  final int? id;
  final int sessionId;
  final DateTime start;
  final DateTime end;
  final Gait gait;
  final GaitSource source;
  final double distanceM;

  /// 由处理层算好后传入，数据库不含 MET 公式
  final double caloriesKcal;

  Duration get duration => end.difference(start);

  GaitSegmentData copyWith({
    Gait? gait,
    GaitSource? source,
    double? distanceM,
    double? caloriesKcal,
  }) => GaitSegmentData(
    id: id,
    sessionId: sessionId,
    start: start,
    end: end,
    gait: gait ?? this.gait,
    source: source ?? this.source,
    distanceM: distanceM ?? this.distanceM,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
  );
}

/// 日统计（DailyStat）。date 为记录开始时的本地日期。
@immutable
class DailyStatData {
  const DailyStatData({
    required this.date,
    this.distanceM = 0,
    this.walkDistanceM = 0,
    this.runDistanceM = 0,
    this.durationS = 0,
    this.walkDurationS = 0,
    this.runDurationS = 0,
    this.caloriesKcal = 0,
    this.sessionCount = 0,
    this.elevationGainM = 0,
    this.maxSessionDistanceM = 0,
  });

  /// 仅年月日，无时区
  final DateTime date;
  final double distanceM;
  final double walkDistanceM;
  final double runDistanceM;
  final int durationS;
  final int walkDurationS;
  final int runDurationS;
  final double caloriesKcal;
  final int sessionCount;
  final double elevationGainM;
  final double maxSessionDistanceM;
}

/// 汇总卡片（日 / 月 / 年共用，6.1）。
@immutable
class StatSummary {
  const StatSummary({
    this.distanceM = 0,
    this.walkDistanceM = 0,
    this.runDistanceM = 0,
    this.durationS = 0,
    this.walkDurationS = 0,
    this.runDurationS = 0,
    this.caloriesKcal = 0,
    this.sessionCount = 0,
    this.elevationGainM = 0,
    this.longestSessionM = 0,
  });

  final double distanceM;
  final double walkDistanceM;
  final double runDistanceM;
  final int durationS;
  final int walkDurationS;
  final int runDurationS;
  final double caloriesKcal;
  final int sessionCount;
  final double elevationGainM;

  /// 最长一次的距离
  final double longestSessionM;

  /// 平均速度（km/h）：总距离 / 总时长；时长为 0 时返回 0
  double get avgSpeedKmh =>
      durationS == 0 ? 0 : distanceM / 1000 / (durationS / 3600);
}

/// 用户资料（UserProfile）。
@immutable
class UserProfileData {
  const UserProfileData({
    required this.weightKg,
    this.heightCm,
    this.age,
    this.sex,
    this.unitSystem = UnitSystem.metric,
    this.noiseEnabled = false,
    this.temperatureEnabled = true,
    this.autoGaitEnabled = true,
    this.splitAtMidnight = false,
  });

  /// 必填
  final double weightKg;
  final double? heightCm;
  final int? age;
  final Sex? sex;
  final UnitSystem unitSystem;

  /// 噪音采集默认关闭（4.4）
  final bool noiseEnabled;
  final bool temperatureEnabled;

  /// 自动判断步行/跑步（7.2）
  final bool autoGaitEnabled;

  /// 跨午夜步行是否按时间拆分（6.2），默认归属开始日
  final bool splitAtMidnight;

  UserProfileData copyWith({
    double? weightKg,
    double? heightCm,
    int? age,
    Sex? sex,
    UnitSystem? unitSystem,
    bool? noiseEnabled,
    bool? temperatureEnabled,
    bool? autoGaitEnabled,
    bool? splitAtMidnight,
  }) => UserProfileData(
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm ?? this.heightCm,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    unitSystem: unitSystem ?? this.unitSystem,
    noiseEnabled: noiseEnabled ?? this.noiseEnabled,
    temperatureEnabled: temperatureEnabled ?? this.temperatureEnabled,
    autoGaitEnabled: autoGaitEnabled ?? this.autoGaitEnabled,
    splitAtMidnight: splitAtMidnight ?? this.splitAtMidnight,
  );
}
