import 'dart:async';

import 'package:drift/drift.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models.dart';
import 'repositories.dart';
import '../db/app_database.dart';

/// 把本地日期格式化为 yyyy-MM-dd
String fmtDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDate(String s) {
  final p = s.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

bool _tzReady = false;

/// UTC 时刻 + IANA 时区 → 该时区的本地日期（yyyy-MM-dd）。
/// 按记录自带的时区换算，而不是手机当前所在的时区（6.2）。
String localDateOf(DateTime utc, String timezone) {
  if (!_tzReady) {
    tzdata.initializeTimeZones();
    _tzReady = true;
  }
  final loc = tz.getLocation(timezone); // 未知时区会抛出，调用方应保证传入合法 IANA 名
  final t = tz.TZDateTime.from(utc.toUtc(), loc);
  return fmtDate(DateTime(t.year, t.month, t.day));
}

/// 过短阈值（7.3）
const double _minDistanceM = 50;
const int _minDurationS = 60;

T _enumByName<T extends Enum>(List<T> values, String name, T fallback) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  return fallback;
}

SessionRecord _toRecord(SessionRow r) => SessionRecord(
  id: r.id,
  activityType: _enumByName(
    ActivityType.values,
    r.activityType,
    ActivityType.walking,
  ),
  startTime: r.startTime.toUtc(),
  endTime: r.endTime?.toUtc(),
  timezone: r.timezone,
  status: _enumByName(SessionStatus.values, r.status, SessionStatus.recording),
  movingDurationS: r.movingDurationS,
  totalDurationS: r.totalDurationS,
  distanceM: r.distanceM,
  avgSpeedMps: r.avgSpeedMps,
  maxSpeedMps: r.maxSpeedMps,
  elevationGainM: r.elevationGainM,
  elevationLossM: r.elevationLossM,
  caloriesKcal: r.caloriesKcal,
  avgNoiseDb: r.avgNoiseDb,
  avgTemperatureC: r.avgTemperatureC,
  userWeightKg: r.userWeightKg,
  walkDurationS: r.walkDurationS,
  runDurationS: r.runDurationS,
  walkDistanceM: r.walkDistanceM,
  runDistanceM: r.runDistanceM,
  userId: r.userId,
  syncStatus: r.syncStatus,
);

ActivityType _inferType(int walkS, int runS, double walkM, double runM) {
  final hasWalk = walkS > 0 || walkM > 0;
  final hasRun = runS > 0 || runM > 0;
  if (hasRun && hasWalk) return ActivityType.mixed;
  if (hasRun) return ActivityType.running;
  return ActivityType.walking;
}

/// 四个 Repository 共用一个数据库对象。
class DriftRepositories {
  DriftRepositories(AppDatabase db)
    : sessions = DriftSessionRepository(db),
      gait = DriftGaitRepository(db),
      stats = DriftStatsRepository(db),
      profile = DriftProfileRepository(db),
      maintenance = DriftMaintenanceRepository(db);

  final SessionRepository sessions;
  final GaitRepository gait;
  final StatsRepository stats;
  final ProfileRepository profile;
  final DataMaintenanceRepository maintenance;
}

// ---------------------------------------------------------------------------
// 日统计：从 Sessions 表重新聚合某一天。结束 / 删除 / 恢复 / 改标后都走这里，
// 避免「增量加减」在多次编辑后漂移。
// ---------------------------------------------------------------------------
Future<void> _recomputeDay(AppDatabase db, String date) async {
  final rows =
      await (db.select(db.sessions)..where(
            (s) =>
                s.localDate.equals(date) &
                s.status.isIn([
                  SessionStatus.finished.name,
                  SessionStatus.recovered.name,
                ]),
          ))
          .get();

  if (rows.isEmpty) {
    await (db.delete(db.dailyStats)..where((d) => d.date.equals(date))).go();
    return;
  }

  double dist = 0, walkM = 0, runM = 0, kcal = 0, gain = 0, maxD = 0;
  int dur = 0, walkS = 0, runS = 0;
  for (final r in rows) {
    dist += r.distanceM;
    walkM += r.walkDistanceM;
    runM += r.runDistanceM;
    kcal += r.caloriesKcal;
    gain += r.elevationGainM;
    dur += r.movingDurationS;
    walkS += r.walkDurationS;
    runS += r.runDurationS;
    if (r.distanceM > maxD) maxD = r.distanceM;
  }
  await db
      .into(db.dailyStats)
      .insertOnConflictUpdate(
        DailyStatsCompanion.insert(
          date: date,
          distanceM: Value(dist),
          walkDistanceM: Value(walkM),
          runDistanceM: Value(runM),
          durationS: Value(dur),
          walkDurationS: Value(walkS),
          runDurationS: Value(runS),
          caloriesKcal: Value(kcal),
          sessionCount: Value(rows.length),
          elevationGainM: Value(gain),
          maxSessionDistanceM: Value(maxD),
        ),
      );
}

/// 删除一次记录及其轨迹点、样本、分段，并且只删这一条记录的数据。
///
/// 不依赖数据库的外键级联：drift 生成的表结构里没有外键约束
/// （app_database.g.dart 里找不到 REFERENCES），PRAGMA foreign_keys 也就不起作用，
/// 所以子表数据必须在这里显式删除。调用方应在事务内调用。
Future<void> _deleteSessionRows(AppDatabase db, int id) async {
  await (db.delete(db.trackPoints)..where((t) => t.sessionId.equals(id))).go();
  await (db.delete(
    db.sensorSamples,
  )..where((t) => t.sessionId.equals(id))).go();
  await (db.delete(db.gaitSegments)..where((t) => t.sessionId.equals(id))).go();
  await (db.delete(db.sessions)..where((t) => t.id.equals(id))).go();
}

// ---------------------------------------------------------------------------
class DriftSessionRepository implements SessionRepository {
  DriftSessionRepository(this.db);

  final AppDatabase db;

  @override
  Future<int> startSession({
    required DateTime startTime,
    required String timezone,
    required double userWeightKg,
    ActivityType activityType = ActivityType.walking,
  }) {
    final utc = startTime.toUtc();
    return db
        .into(db.sessions)
        .insert(
          SessionsCompanion.insert(
            startTime: utc,
            timezone: timezone,
            localDate: localDateOf(utc, timezone),
            userWeightKg: userWeightKg,
            activityType: Value(activityType.name),
            status: Value(SessionStatus.recording.name),
          ),
        );
  }

  Future<SessionRow> _require(int id) async {
    final r = await (db.select(
      db.sessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (r == null) throw StateError('记录 $id 不存在');
    return r;
  }

  @override
  Future<void> pauseSession(int id) => db.transaction(() async {
    final r = await _require(id);
    if (r.status != SessionStatus.recording.name) return;
    // 给最后一个点打断点标记
    final last =
        await (db.select(db.trackPoints)
              ..where((p) => p.sessionId.equals(id))
              ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
              ..limit(1))
            .getSingleOrNull();
    if (last != null) {
      await (db.update(db.trackPoints)..where((p) => p.id.equals(last.id)))
          .write(const TrackPointsCompanion(segmentBreak: Value(true)));
    }
    await (db.update(db.sessions)..where((s) => s.id.equals(id))).write(
      SessionsCompanion(status: Value(SessionStatus.paused.name)),
    );
  });

  @override
  Future<void> resumeSession(int id) async {
    final r = await _require(id);
    if (r.status != SessionStatus.paused.name) return;
    await (db.update(db.sessions)..where((s) => s.id.equals(id))).write(
      SessionsCompanion(status: Value(SessionStatus.recording.name)),
    );
  }

  @override
  Future<void> appendPoints(
    int sessionId,
    List<TrackPointData> points, {
    List<SensorSampleData> samples = const [],
  }) async {
    // 先校验，再开事务：非法数据整批拒绝
    for (final p in points) {
      if (p.latitude.isNaN ||
          p.longitude.isNaN ||
          p.latitude.isInfinite ||
          p.longitude.isInfinite ||
          p.latitude.abs() > 90 ||
          p.longitude.abs() > 180) {
        throw ArgumentError('非法坐标：(${p.latitude}, ${p.longitude})');
      }
    }
    await db.transaction(() async {
      final r = await _require(sessionId);
      if (r.status == SessionStatus.finished.name ||
          r.status == SessionStatus.recovered.name) {
        throw StateError('记录 $sessionId 已结束，不能再写入');
      }
      await db.batch((b) {
        b.insertAll(db.trackPoints, [
          for (final p in points)
            TrackPointsCompanion.insert(
              sessionId: sessionId,
              timestamp: p.timestamp.toUtc(),
              latitude: p.latitude,
              longitude: p.longitude,
              altitudeM: Value(p.altitudeM),
              horizontalAccuracyM: Value(p.horizontalAccuracyM),
              speedMps: Value(p.speedMps),
              bearing: Value(p.bearing),
              isFiltered: Value(p.isFiltered),
              segmentBreak: Value(p.segmentBreak),
            ),
        ]);
        b.insertAll(db.sensorSamples, [
          for (final s in samples)
            SensorSamplesCompanion.insert(
              sessionId: sessionId,
              timestamp: s.timestamp.toUtc(),
              accelMean: Value(s.accelMean),
              accelPeak: Value(s.accelPeak),
              stepCount: Value(s.stepCount),
              cadenceSpm: Value(s.cadenceSpm),
              gait: Value(s.gait?.name),
              gaitSource: Value(s.gaitSource.name),
              noiseDb: Value(s.noiseDb),
              pressureHpa: Value(s.pressureHpa),
              temperatureC: Value(s.temperatureC),
              temperatureSource: Value(s.temperatureSource?.name),
            ),
        ]);
      });
    });
  }

  Future<void> _writeSummary(
    int id,
    DateTime end,
    SessionSummary s,
    SessionStatus status,
  ) {
    final type =
        s.activityType ??
        _inferType(
          s.walkDurationS,
          s.runDurationS,
          s.walkDistanceM,
          s.runDistanceM,
        );
    return (db.update(db.sessions)..where((r) => r.id.equals(id))).write(
      SessionsCompanion(
        endTime: Value(end.toUtc()),
        status: Value(status.name),
        activityType: Value(type.name),
        movingDurationS: Value(s.movingDurationS),
        totalDurationS: Value(s.totalDurationS),
        distanceM: Value(s.distanceM),
        avgSpeedMps: Value(s.avgSpeedMps),
        maxSpeedMps: Value(s.maxSpeedMps),
        elevationGainM: Value(s.elevationGainM),
        elevationLossM: Value(s.elevationLossM),
        caloriesKcal: Value(s.caloriesKcal),
        avgNoiseDb: Value(s.avgNoiseDb),
        avgTemperatureC: Value(s.avgTemperatureC),
        walkDurationS: Value(s.walkDurationS),
        runDurationS: Value(s.runDurationS),
        walkDistanceM: Value(s.walkDistanceM),
        runDistanceM: Value(s.runDistanceM),
      ),
    );
  }

  @override
  Future<bool> finishSession(
    int id, {
    required DateTime endTime,
    required SessionSummary summary,
    List<GaitSegmentData> segments = const [],
    bool discardIfTooShort = false,
  }) {
    return db.transaction(() async {
      final r = await _require(id);
      if (r.status == SessionStatus.finished.name ||
          r.status == SessionStatus.recovered.name) {
        throw StateError('记录 $id 已经结束');
      }
      final tooShort =
          summary.distanceM < _minDistanceM ||
          summary.totalDurationS < _minDurationS;
      if (discardIfTooShort && tooShort) {
        // 轨迹点、样本、分段一并删除
        await _deleteSessionRows(db, id);
        return false;
      }
      await _writeSummary(id, endTime, summary, SessionStatus.finished);
      for (final g in segments) {
        await db
            .into(db.gaitSegments)
            .insert(
              GaitSegmentsCompanion.insert(
                sessionId: id,
                startTime: g.start.toUtc(),
                endTime: g.end.toUtc(),
                gait: g.gait.name,
                gaitSource: Value(g.source.name),
                distanceM: Value(g.distanceM),
                caloriesKcal: Value(g.caloriesKcal),
              ),
            );
      }
      await _recomputeDay(db, r.localDate);
      return true;
    });
  }

  @override
  Future<SessionRecord?> getSession(int id) async {
    final r = await (db.select(
      db.sessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    return r == null ? null : _toRecord(r);
  }

  static const _finishedStates = ['finished', 'recovered'];

  @override
  Future<List<SessionRecord>> listSessions({
    ActivityType? type,
    int limit = 50,
    int offset = 0,
  }) async {
    final q = db.select(db.sessions)
      ..where(
        (s) =>
            s.status.isIn(_finishedStates) &
            (type == null
                ? const Constant(true)
                : s.activityType.equals(type.name)),
      )
      ..orderBy([(s) => OrderingTerm.desc(s.startTime)])
      ..limit(limit, offset: offset);
    return (await q.get()).map(_toRecord).toList();
  }

  @override
  Future<List<SessionRecord>> sessionsOn(DateTime localDate) async {
    final q = db.select(db.sessions)
      ..where(
        (s) =>
            s.localDate.equals(fmtDate(localDate)) &
            s.status.isIn(_finishedStates),
      )
      ..orderBy([(s) => OrderingTerm.asc(s.startTime)]);
    return (await q.get()).map(_toRecord).toList();
  }

  @override
  Future<List<TrackPointData>> getTrackPoints(
    int sessionId, {
    bool includeFiltered = false,
  }) async {
    final q = db.select(db.trackPoints)
      ..where(
        (p) =>
            p.sessionId.equals(sessionId) &
            (includeFiltered
                ? const Constant(true)
                : p.isFiltered.equals(false)),
      )
      ..orderBy([
        (p) => OrderingTerm.asc(p.timestamp),
        (p) => OrderingTerm.asc(p.id),
      ]);
    return (await q.get())
        .map(
          (p) => TrackPointData(
            timestamp: p.timestamp.toUtc(),
            latitude: p.latitude,
            longitude: p.longitude,
            altitudeM: p.altitudeM,
            horizontalAccuracyM: p.horizontalAccuracyM,
            speedMps: p.speedMps,
            bearing: p.bearing,
            isFiltered: p.isFiltered,
            segmentBreak: p.segmentBreak,
          ),
        )
        .toList();
  }

  @override
  Future<List<SensorSampleData>> getSamples(int sessionId) async {
    final q = db.select(db.sensorSamples)
      ..where((s) => s.sessionId.equals(sessionId))
      ..orderBy([
        (s) => OrderingTerm.asc(s.timestamp),
        (s) => OrderingTerm.asc(s.id),
      ]);
    return (await q.get())
        .map(
          (s) => SensorSampleData(
            timestamp: s.timestamp.toUtc(),
            accelMean: s.accelMean,
            accelPeak: s.accelPeak,
            stepCount: s.stepCount,
            cadenceSpm: s.cadenceSpm,
            gait: s.gait == null
                ? null
                : _enumByName(Gait.values, s.gait!, Gait.walk),
            gaitSource: _enumByName(
              GaitSource.values,
              s.gaitSource,
              GaitSource.auto,
            ),
            noiseDb: s.noiseDb,
            pressureHpa: s.pressureHpa,
            temperatureC: s.temperatureC,
            temperatureSource: s.temperatureSource == null
                ? null
                : TemperatureSource.weatherApi,
          ),
        )
        .toList();
  }

  @override
  Future<void> deleteSession(int id) => db.transaction(() async {
    final r = await (db.select(
      db.sessions,
    )..where((s) => s.id.equals(id))).getSingleOrNull();
    if (r == null) return; // 不存在：静默
    await _deleteSessionRows(db, id);
    await _recomputeDay(db, r.localDate);
  });

  @override
  Future<List<SessionRecord>> findUnfinished() async {
    final q = db.select(db.sessions)
      ..where((s) => s.status.isIn(['recording', 'paused']))
      ..orderBy([(s) => OrderingTerm.desc(s.startTime)]);
    return (await q.get()).map(_toRecord).toList();
  }

  @override
  Future<void> recoverSession(int id, {required SessionSummary summary}) =>
      db.transaction(() async {
        final r = await _require(id);
        if (r.status == SessionStatus.finished.name ||
            r.status == SessionStatus.recovered.name) {
          throw StateError('记录 $id 已经结束，无需恢复');
        }
        // 结束时间：取最后一个轨迹点；没有点则用开始时间 + 总时长
        final last =
            await (db.select(db.trackPoints)
                  ..where((p) => p.sessionId.equals(id))
                  ..orderBy([(p) => OrderingTerm.desc(p.timestamp)])
                  ..limit(1))
                .getSingleOrNull();
        final end =
            last?.timestamp ??
            r.startTime.add(Duration(seconds: summary.totalDurationS));
        await _writeSummary(id, end, summary, SessionStatus.recovered);
        await _recomputeDay(db, r.localDate);
      });
}

// ---------------------------------------------------------------------------
class DriftGaitRepository implements GaitRepository {
  DriftGaitRepository(this.db);

  final AppDatabase db;

  GaitSegmentData _toData(GaitSegmentRow g) => GaitSegmentData(
    id: g.id,
    sessionId: g.sessionId,
    start: g.startTime.toUtc(),
    end: g.endTime.toUtc(),
    gait: _enumByName(Gait.values, g.gait, Gait.walk),
    source: _enumByName(GaitSource.values, g.gaitSource, GaitSource.auto),
    distanceM: g.distanceM,
    caloriesKcal: g.caloriesKcal,
  );

  @override
  Future<List<GaitSegmentData>> segmentsOf(int sessionId) async {
    final q = db.select(db.gaitSegments)
      ..where((g) => g.sessionId.equals(sessionId))
      ..orderBy([(g) => OrderingTerm.asc(g.startTime)]);
    return (await q.get()).map(_toData).toList();
  }

  /// 按分段重算 Session 的步行 / 跑步 / 卡路里汇总，并更新当天统计。
  /// 总距离、总时长、爬升等不由分段决定，保持不变。
  Future<void> _rollup(int sessionId) async {
    final s = await (db.select(
      db.sessions,
    )..where((r) => r.id.equals(sessionId))).getSingle();
    final segs = await (db.select(
      db.gaitSegments,
    )..where((g) => g.sessionId.equals(sessionId))).get();

    int walkS = 0, runS = 0;
    double walkM = 0, runM = 0, kcal = 0;
    for (final g in segs) {
      final secs = g.endTime.difference(g.startTime).inSeconds;
      if (g.gait == Gait.walk.name) {
        walkS += secs;
        walkM += g.distanceM;
        kcal += g.caloriesKcal;
      } else if (g.gait == Gait.run.name) {
        runS += secs;
        runM += g.distanceM;
        kcal += g.caloriesKcal;
      } // idle 不计入
    }
    final type = _inferType(walkS, runS, walkM, runM);
    await (db.update(db.sessions)..where((r) => r.id.equals(sessionId))).write(
      SessionsCompanion(
        walkDurationS: Value(walkS),
        runDurationS: Value(runS),
        walkDistanceM: Value(walkM),
        runDistanceM: Value(runM),
        caloriesKcal: Value(kcal),
        activityType: Value(type.name),
      ),
    );
    await _recomputeDay(db, s.localDate);
  }

  @override
  Future<void> relabelSegment(
    int segmentId, {
    required Gait gait,
    required double newCaloriesKcal,
    double? newDistanceM,
  }) async {
    if (gait == Gait.idle) throw ArgumentError('不能改标为静止');
    await db.transaction(() async {
      final g = await (db.select(
        db.gaitSegments,
      )..where((x) => x.id.equals(segmentId))).getSingleOrNull();
      if (g == null) throw StateError('分段 $segmentId 不存在');
      if (g.gait == Gait.idle.name) throw ArgumentError('静止段不可改标');
      await (db.update(
        db.gaitSegments,
      )..where((x) => x.id.equals(segmentId))).write(
        GaitSegmentsCompanion(
          gait: Value(gait.name),
          gaitSource: Value(GaitSource.manual.name),
          caloriesKcal: Value(newCaloriesKcal),
          distanceM: newDistanceM == null
              ? const Value.absent()
              : Value(newDistanceM),
        ),
      );
      await _rollup(g.sessionId);
    });
  }

  @override
  Future<void> replaceAutoSegments(
    int sessionId,
    List<GaitSegmentData> segments,
  ) => db.transaction(() async {
    // 只删 auto，保留 manual
    await (db.delete(db.gaitSegments)..where(
          (g) =>
              g.sessionId.equals(sessionId) &
              g.gaitSource.equals(GaitSource.auto.name),
        ))
        .go();
    for (final g in segments) {
      await db
          .into(db.gaitSegments)
          .insert(
            GaitSegmentsCompanion.insert(
              sessionId: sessionId,
              startTime: g.start.toUtc(),
              endTime: g.end.toUtc(),
              gait: g.gait.name,
              gaitSource: const Value('auto'),
              distanceM: Value(g.distanceM),
              caloriesKcal: Value(g.caloriesKcal),
            ),
          );
    }
    await _rollup(sessionId);
  });
}

// ---------------------------------------------------------------------------
class DriftStatsRepository implements StatsRepository {
  DriftStatsRepository(this.db);

  final AppDatabase db;

  DailyStatData _toData(DailyStatRow r) => DailyStatData(
    date: parseDate(r.date),
    distanceM: r.distanceM,
    walkDistanceM: r.walkDistanceM,
    runDistanceM: r.runDistanceM,
    durationS: r.durationS,
    walkDurationS: r.walkDurationS,
    runDurationS: r.runDurationS,
    caloriesKcal: r.caloriesKcal,
    sessionCount: r.sessionCount,
    elevationGainM: r.elevationGainM,
    maxSessionDistanceM: r.maxSessionDistanceM,
  );

  @override
  Future<DailyStatData?> daily(DateTime localDate) async {
    final r = await (db.select(
      db.dailyStats,
    )..where((d) => d.date.equals(fmtDate(localDate)))).getSingleOrNull();
    return r == null ? null : _toData(r);
  }

  /// 区间 [from, to)，按字符串字典序比较即可（yyyy-MM-dd 定长）
  Future<List<DailyStatRow>> _range(String from, String toExclusive) =>
      (db.select(db.dailyStats)
            ..where(
              (d) =>
                  d.date.isBiggerOrEqualValue(from) &
                  d.date.isSmallerThanValue(toExclusive),
            )
            ..orderBy([(d) => OrderingTerm.asc(d.date)]))
          .get();

  String _monthStart(int y, int m) => fmtDate(DateTime(y, m, 1));
  String _nextMonthStart(int y, int m) =>
      fmtDate(m == 12 ? DateTime(y + 1, 1, 1) : DateTime(y, m + 1, 1));

  @override
  Future<List<DailyStatData>> dailyInMonth(int year, int month) async =>
      (await _range(
        _monthStart(year, month),
        _nextMonthStart(year, month),
      )).map(_toData).toList();

  StatSummary _sum(Iterable<DailyStatRow> rows) {
    double dist = 0, walkM = 0, runM = 0, kcal = 0, gain = 0, longest = 0;
    int dur = 0, walkS = 0, runS = 0, n = 0;
    for (final r in rows) {
      dist += r.distanceM;
      walkM += r.walkDistanceM;
      runM += r.runDistanceM;
      kcal += r.caloriesKcal;
      gain += r.elevationGainM;
      dur += r.durationS;
      walkS += r.walkDurationS;
      runS += r.runDurationS;
      n += r.sessionCount;
      if (r.maxSessionDistanceM > longest) longest = r.maxSessionDistanceM;
    }
    return StatSummary(
      distanceM: dist,
      walkDistanceM: walkM,
      runDistanceM: runM,
      durationS: dur,
      walkDurationS: walkS,
      runDurationS: runS,
      caloriesKcal: kcal,
      sessionCount: n,
      elevationGainM: gain,
      longestSessionM: longest,
    );
  }

  @override
  Future<StatSummary> summaryForDay(DateTime localDate) async {
    final r = await (db.select(
      db.dailyStats,
    )..where((d) => d.date.equals(fmtDate(localDate)))).get();
    return _sum(r);
  }

  @override
  Future<StatSummary> summaryForMonth(int year, int month) async => _sum(
    await _range(_monthStart(year, month), _nextMonthStart(year, month)),
  );

  @override
  Future<StatSummary> summaryForYear(int year) async => _sum(
    await _range(
      fmtDate(DateTime(year, 1, 1)),
      fmtDate(DateTime(year + 1, 1, 1)),
    ),
  );

  @override
  Future<List<StatSummary>> monthlyInYear(int year) async {
    final rows = await _range(
      fmtDate(DateTime(year, 1, 1)),
      fmtDate(DateTime(year + 1, 1, 1)),
    );
    return [
      for (var m = 1; m <= 12; m++)
        _sum(rows.where((r) => parseDate(r.date).month == m)),
    ];
  }

  @override
  Future<void> recomputeDay(DateTime localDate) =>
      _recomputeDay(db, fmtDate(localDate));
}

// ---------------------------------------------------------------------------
class DriftProfileRepository implements ProfileRepository {
  DriftProfileRepository(this.db);

  final AppDatabase db;

  UserProfileData _toData(UserProfileRow r) => UserProfileData(
    weightKg: r.weightKg,
    heightCm: r.heightCm,
    age: r.age,
    sex: r.sex == null
        ? null
        : _enumByName(Sex.values, r.sex!, Sex.undisclosed),
    unitSystem: _enumByName(UnitSystem.values, r.unitSystem, UnitSystem.metric),
    noiseEnabled: r.noiseEnabled,
    temperatureEnabled: r.temperatureEnabled,
    autoGaitEnabled: r.autoGaitEnabled,
    splitAtMidnight: r.splitAtMidnight,
  );

  @override
  Future<UserProfileData?> get() async {
    final r = await (db.select(
      db.userProfiles,
    )..where((p) => p.id.equals(1))).getSingleOrNull();
    return r == null ? null : _toData(r);
  }

  @override
  Future<void> save(UserProfileData p) async {
    if (!(p.weightKg > 0)) throw ArgumentError('体重必须为正数');
    await db
        .into(db.userProfiles)
        .insertOnConflictUpdate(
          UserProfilesCompanion.insert(
            id: const Value(1),
            weightKg: p.weightKg,
            heightCm: Value(p.heightCm),
            age: Value(p.age),
            sex: Value(p.sex?.name),
            unitSystem: Value(p.unitSystem.name),
            noiseEnabled: Value(p.noiseEnabled),
            temperatureEnabled: Value(p.temperatureEnabled),
            autoGaitEnabled: Value(p.autoGaitEnabled),
            splitAtMidnight: Value(p.splitAtMidnight),
          ),
        );
  }

  @override
  Stream<UserProfileData?> watch() =>
      (db.select(db.userProfiles)..where((p) => p.id.equals(1)))
          .watchSingleOrNull()
          .map((r) => r == null ? null : _toData(r));
}

// ---------------------------------------------------------------------------
class DriftMaintenanceRepository implements DataMaintenanceRepository {
  DriftMaintenanceRepository(this.db);

  final AppDatabase db;

  @override
  Future<int> finishedSessionCount() async {
    final count = countAll();
    final query = db.selectOnly(db.sessions)
      ..addColumns([count])
      ..where(db.sessions.status.isIn(['finished', 'recovered']));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  @override
  Future<void> clearAllRecords() => db.transaction(() async {
    final unfinished = await (db.select(
      db.sessions,
    )..where((s) => s.status.isIn(['recording', 'paused']))).get();
    if (unfinished.isNotEmpty) {
      throw StateError('还有 ${unfinished.length} 条未结束的记录，请先结束或丢弃');
    }
    // 表里没有外键约束，子表要逐个删除
    await db.delete(db.trackPoints).go();
    await db.delete(db.sensorSamples).go();
    await db.delete(db.gaitSegments).go();
    await db.delete(db.dailyStats).go();
    await db.delete(db.sessions).go();
  });
}
