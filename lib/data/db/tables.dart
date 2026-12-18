import 'package:drift/drift.dart';

/// 一次记录。对应设计文档 9.1。
@DataClassName('SessionRow')
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get activityType =>
      text().withDefault(const Constant('walking'))();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  TextColumn get timezone => text()();

  /// 记录开始时的本地日期，格式 yyyy-MM-dd。开始时一次算好，之后不再变（6.2）。
  /// 单独存一列，统计不用每次换算时区，也方便按日索引。
  TextColumn get localDate => text()();
  TextColumn get status => text().withDefault(const Constant('recording'))();
  IntColumn get movingDurationS => integer().withDefault(const Constant(0))();
  IntColumn get totalDurationS => integer().withDefault(const Constant(0))();
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  RealColumn get avgSpeedMps => real().withDefault(const Constant(0))();
  RealColumn get maxSpeedMps => real().withDefault(const Constant(0))();
  RealColumn get elevationGainM => real().withDefault(const Constant(0))();
  RealColumn get elevationLossM => real().withDefault(const Constant(0))();
  RealColumn get caloriesKcal => real().withDefault(const Constant(0))();
  RealColumn get avgNoiseDb => real().nullable()();
  RealColumn get avgTemperatureC => real().nullable()();
  RealColumn get userWeightKg => real()();
  IntColumn get walkDurationS => integer().withDefault(const Constant(0))();
  IntColumn get runDurationS => integer().withDefault(const Constant(0))();
  RealColumn get walkDistanceM => real().withDefault(const Constant(0))();
  RealColumn get runDistanceM => real().withDefault(const Constant(0))();

  /// 预留给云同步（14.4）
  TextColumn get userId => text().nullable()();
  TextColumn get syncStatus => text().withDefault(const Constant('local'))();
}

/// 轨迹点。对应 9.2。
@DataClassName('TrackPointRow')
@TableIndex(name: 'idx_track_session_time', columns: {#sessionId, #timestamp})
class TrackPoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get latitude => real()();
  RealColumn get longitude => real()();
  RealColumn get altitudeM => real().nullable()();
  RealColumn get horizontalAccuracyM => real().nullable()();
  RealColumn get speedMps => real().nullable()();
  RealColumn get bearing => real().nullable()();
  BoolColumn get isFiltered => boolean().withDefault(const Constant(false))();
  BoolColumn get segmentBreak => boolean().withDefault(const Constant(false))();
}

/// 每秒聚合样本。对应 9.3。
@DataClassName('SensorSampleRow')
@TableIndex(name: 'idx_sample_session_time', columns: {#sessionId, #timestamp})
class SensorSamples extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get timestamp => dateTime()();
  RealColumn get accelMean => real().nullable()();
  RealColumn get accelPeak => real().nullable()();
  IntColumn get stepCount => integer().nullable()();
  RealColumn get cadenceSpm => real().nullable()();
  TextColumn get gait => text().nullable()();
  TextColumn get gaitSource => text().withDefault(const Constant('auto'))();
  RealColumn get noiseDb => real().nullable()();
  RealColumn get pressureHpa => real().nullable()();
  RealColumn get temperatureC => real().nullable()();
  TextColumn get temperatureSource => text().nullable()();
}

/// 步态分段。对应 9.6。
@DataClassName('GaitSegmentRow')
@TableIndex(name: 'idx_gait_session', columns: {#sessionId, #startTime})
class GaitSegments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get sessionId =>
      integer().references(Sessions, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime()();
  TextColumn get gait => text()();
  TextColumn get gaitSource => text().withDefault(const Constant('auto'))();
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  RealColumn get caloriesKcal => real().withDefault(const Constant(0))();
}

/// 日统计预聚合。对应 9.4。主键为本地日期。
@DataClassName('DailyStatRow')
class DailyStats extends Table {
  TextColumn get date => text()(); // yyyy-MM-dd
  RealColumn get distanceM => real().withDefault(const Constant(0))();
  RealColumn get walkDistanceM => real().withDefault(const Constant(0))();
  RealColumn get runDistanceM => real().withDefault(const Constant(0))();
  IntColumn get durationS => integer().withDefault(const Constant(0))();
  IntColumn get walkDurationS => integer().withDefault(const Constant(0))();
  IntColumn get runDurationS => integer().withDefault(const Constant(0))();
  RealColumn get caloriesKcal => real().withDefault(const Constant(0))();
  IntColumn get sessionCount => integer().withDefault(const Constant(0))();
  RealColumn get elevationGainM => real().withDefault(const Constant(0))();
  RealColumn get maxSessionDistanceM => real().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {date};
}

/// 用户资料。只有一行（id 固定为 1）。对应 9.5。
@DataClassName('UserProfileRow')
class UserProfiles extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  RealColumn get weightKg => real()();
  RealColumn get heightCm => real().nullable()();
  IntColumn get age => integer().nullable()();
  TextColumn get sex => text().nullable()();
  TextColumn get unitSystem => text().withDefault(const Constant('metric'))();
  BoolColumn get noiseEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get temperatureEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get autoGaitEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get splitAtMidnight =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
