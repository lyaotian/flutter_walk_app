/// 测试共用的夹具与工厂。
/// 测试针对 Repository 接口，不关心背后是 drift 还是别的实现。
library;

import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/repo/repositories.dart';

/// 被测对象集合。测试通过 [createFixture] 拿到一套全新的内存数据库。
class DbFixture {
  DbFixture({
    required this.sessions,
    required this.gait,
    required this.stats,
    required this.profile,
    required this.close,
  });

  final SessionRepository sessions;
  final GaitRepository gait;
  final StatsRepository stats;
  final ProfileRepository profile;
  final Future<void> Function() close;
}

/// 日本时区（UTC+9，无夏令时）
const tokyo = 'Asia/Tokyo';
const losAngeles = 'America/Los_Angeles';

/// 东京本地时间 → UTC。例如 tokyoTime(2026, 12, 15, 18, 12) 是东京 18:12。
DateTime tokyoTime(int y, int mo, int d, [int h = 0, int mi = 0, int s = 0]) =>
    DateTime.utc(y, mo, d, h, mi, s).subtract(const Duration(hours: 9));

/// 日期（无时区）
DateTime day(int y, int mo, int d) => DateTime(y, mo, d);

/// 生成一串沿纬度方向等间隔的轨迹点，每秒一个。
List<TrackPointData> makePoints(
  DateTime start, {
  int count = 60,
  double speedMps = 1.4,
  bool filterEvery = false,
}) {
  const lat0 = 35.6700, lng0 = 139.7040;
  // 1 度纬度约 111 km
  final dLat = speedMps / 111000.0;
  return [
    for (var i = 0; i < count; i++)
      TrackPointData(
        timestamp: start.add(Duration(seconds: i)),
        latitude: lat0 + dLat * i,
        longitude: lng0,
        altitudeM: 30,
        horizontalAccuracyM: 6,
        speedMps: speedMps,
        isFiltered: filterEvery && i % 10 == 5,
      ),
  ];
}

List<SensorSampleData> makeSamples(
  DateTime start, {
  int count = 60,
  double cadence = 118,
  Gait gait = Gait.walk,
}) => [
  for (var i = 0; i < count; i++)
    SensorSampleData(
      timestamp: start.add(Duration(seconds: i)),
      accelMean: 1.0,
      accelPeak: 1.8,
      stepCount: 2,
      cadenceSpm: cadence,
      gait: gait,
      noiseDb: 60,
      pressureHpa: 1013,
      temperatureC: 9,
      temperatureSource: TemperatureSource.weatherApi,
    ),
];

/// 构造一份汇总。默认是 1 公里、10 分钟的步行。
SessionSummary summary({
  int movingS = 600,
  int totalS = 620,
  double distanceM = 1000,
  double kcal = 50,
  int walkS = 600,
  int runS = 0,
  double walkM = 1000,
  double runM = 0,
  double gain = 5,
  ActivityType? type,
}) => SessionSummary(
  movingDurationS: movingS,
  totalDurationS: totalS,
  distanceM: distanceM,
  avgSpeedMps: movingS == 0 ? 0 : distanceM / movingS,
  maxSpeedMps: 1.8,
  elevationGainM: gain,
  elevationLossM: 3,
  caloriesKcal: kcal,
  walkDurationS: walkS,
  runDurationS: runS,
  walkDistanceM: walkM,
  runDistanceM: runM,
  activityType: type,
);

/// 一条完整的、已结束的步行记录，返回 id。
Future<int> addFinishedSession(
  DbFixture db, {
  required DateTime start,
  String timezone = tokyo,
  double weightKg = 68,
  SessionSummary? sum,
  List<GaitSegmentData> Function(int id)? segments,
}) async {
  final id = await db.sessions.startSession(
    startTime: start,
    timezone: timezone,
    userWeightKg: weightKg,
  );
  final s = sum ?? summary();
  await db.sessions.appendPoints(id, makePoints(start, count: 30));
  await db.sessions.finishSession(
    id,
    endTime: start.add(Duration(seconds: s.totalDurationS)),
    summary: s,
    segments: segments?.call(id) ?? const [],
  );
  return id;
}
