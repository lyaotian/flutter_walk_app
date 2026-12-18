// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SessionsTable extends Sessions
    with TableInfo<$SessionsTable, SessionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('walking'),
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _timezoneMeta = const VerificationMeta(
    'timezone',
  );
  @override
  late final GeneratedColumn<String> timezone = GeneratedColumn<String>(
    'timezone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('recording'),
  );
  static const VerificationMeta _movingDurationSMeta = const VerificationMeta(
    'movingDurationS',
  );
  @override
  late final GeneratedColumn<int> movingDurationS = GeneratedColumn<int>(
    'moving_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _totalDurationSMeta = const VerificationMeta(
    'totalDurationS',
  );
  @override
  late final GeneratedColumn<int> totalDurationS = GeneratedColumn<int>(
    'total_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgSpeedMpsMeta = const VerificationMeta(
    'avgSpeedMps',
  );
  @override
  late final GeneratedColumn<double> avgSpeedMps = GeneratedColumn<double>(
    'avg_speed_mps',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxSpeedMpsMeta = const VerificationMeta(
    'maxSpeedMps',
  );
  @override
  late final GeneratedColumn<double> maxSpeedMps = GeneratedColumn<double>(
    'max_speed_mps',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elevationGainMMeta = const VerificationMeta(
    'elevationGainM',
  );
  @override
  late final GeneratedColumn<double> elevationGainM = GeneratedColumn<double>(
    'elevation_gain_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elevationLossMMeta = const VerificationMeta(
    'elevationLossM',
  );
  @override
  late final GeneratedColumn<double> elevationLossM = GeneratedColumn<double>(
    'elevation_loss_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _avgNoiseDbMeta = const VerificationMeta(
    'avgNoiseDb',
  );
  @override
  late final GeneratedColumn<double> avgNoiseDb = GeneratedColumn<double>(
    'avg_noise_db',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avgTemperatureCMeta = const VerificationMeta(
    'avgTemperatureC',
  );
  @override
  late final GeneratedColumn<double> avgTemperatureC = GeneratedColumn<double>(
    'avg_temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _userWeightKgMeta = const VerificationMeta(
    'userWeightKg',
  );
  @override
  late final GeneratedColumn<double> userWeightKg = GeneratedColumn<double>(
    'user_weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _walkDurationSMeta = const VerificationMeta(
    'walkDurationS',
  );
  @override
  late final GeneratedColumn<int> walkDurationS = GeneratedColumn<int>(
    'walk_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runDurationSMeta = const VerificationMeta(
    'runDurationS',
  );
  @override
  late final GeneratedColumn<int> runDurationS = GeneratedColumn<int>(
    'run_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _walkDistanceMMeta = const VerificationMeta(
    'walkDistanceM',
  );
  @override
  late final GeneratedColumn<double> walkDistanceM = GeneratedColumn<double>(
    'walk_distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runDistanceMMeta = const VerificationMeta(
    'runDistanceM',
  );
  @override
  late final GeneratedColumn<double> runDistanceM = GeneratedColumn<double>(
    'run_distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activityType,
    startTime,
    endTime,
    timezone,
    localDate,
    status,
    movingDurationS,
    totalDurationS,
    distanceM,
    avgSpeedMps,
    maxSpeedMps,
    elevationGainM,
    elevationLossM,
    caloriesKcal,
    avgNoiseDb,
    avgTemperatureC,
    userWeightKg,
    walkDurationS,
    runDurationS,
    walkDistanceM,
    runDistanceM,
    userId,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SessionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('timezone')) {
      context.handle(
        _timezoneMeta,
        timezone.isAcceptableOrUnknown(data['timezone']!, _timezoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timezoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('moving_duration_s')) {
      context.handle(
        _movingDurationSMeta,
        movingDurationS.isAcceptableOrUnknown(
          data['moving_duration_s']!,
          _movingDurationSMeta,
        ),
      );
    }
    if (data.containsKey('total_duration_s')) {
      context.handle(
        _totalDurationSMeta,
        totalDurationS.isAcceptableOrUnknown(
          data['total_duration_s']!,
          _totalDurationSMeta,
        ),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('avg_speed_mps')) {
      context.handle(
        _avgSpeedMpsMeta,
        avgSpeedMps.isAcceptableOrUnknown(
          data['avg_speed_mps']!,
          _avgSpeedMpsMeta,
        ),
      );
    }
    if (data.containsKey('max_speed_mps')) {
      context.handle(
        _maxSpeedMpsMeta,
        maxSpeedMps.isAcceptableOrUnknown(
          data['max_speed_mps']!,
          _maxSpeedMpsMeta,
        ),
      );
    }
    if (data.containsKey('elevation_gain_m')) {
      context.handle(
        _elevationGainMMeta,
        elevationGainM.isAcceptableOrUnknown(
          data['elevation_gain_m']!,
          _elevationGainMMeta,
        ),
      );
    }
    if (data.containsKey('elevation_loss_m')) {
      context.handle(
        _elevationLossMMeta,
        elevationLossM.isAcceptableOrUnknown(
          data['elevation_loss_m']!,
          _elevationLossMMeta,
        ),
      );
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    }
    if (data.containsKey('avg_noise_db')) {
      context.handle(
        _avgNoiseDbMeta,
        avgNoiseDb.isAcceptableOrUnknown(
          data['avg_noise_db']!,
          _avgNoiseDbMeta,
        ),
      );
    }
    if (data.containsKey('avg_temperature_c')) {
      context.handle(
        _avgTemperatureCMeta,
        avgTemperatureC.isAcceptableOrUnknown(
          data['avg_temperature_c']!,
          _avgTemperatureCMeta,
        ),
      );
    }
    if (data.containsKey('user_weight_kg')) {
      context.handle(
        _userWeightKgMeta,
        userWeightKg.isAcceptableOrUnknown(
          data['user_weight_kg']!,
          _userWeightKgMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_userWeightKgMeta);
    }
    if (data.containsKey('walk_duration_s')) {
      context.handle(
        _walkDurationSMeta,
        walkDurationS.isAcceptableOrUnknown(
          data['walk_duration_s']!,
          _walkDurationSMeta,
        ),
      );
    }
    if (data.containsKey('run_duration_s')) {
      context.handle(
        _runDurationSMeta,
        runDurationS.isAcceptableOrUnknown(
          data['run_duration_s']!,
          _runDurationSMeta,
        ),
      );
    }
    if (data.containsKey('walk_distance_m')) {
      context.handle(
        _walkDistanceMMeta,
        walkDistanceM.isAcceptableOrUnknown(
          data['walk_distance_m']!,
          _walkDistanceMMeta,
        ),
      );
    }
    if (data.containsKey('run_distance_m')) {
      context.handle(
        _runDistanceMMeta,
        runDistanceM.isAcceptableOrUnknown(
          data['run_distance_m']!,
          _runDistanceMMeta,
        ),
      );
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SessionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SessionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      timezone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timezone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      movingDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}moving_duration_s'],
      )!,
      totalDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_duration_s'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      avgSpeedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_speed_mps'],
      )!,
      maxSpeedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_speed_mps'],
      )!,
      elevationGainM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain_m'],
      )!,
      elevationLossM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_loss_m'],
      )!,
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      )!,
      avgNoiseDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_noise_db'],
      ),
      avgTemperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}avg_temperature_c'],
      ),
      userWeightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}user_weight_kg'],
      )!,
      walkDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}walk_duration_s'],
      )!,
      runDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}run_duration_s'],
      )!,
      walkDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}walk_distance_m'],
      )!,
      runDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}run_distance_m'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class SessionRow extends DataClass implements Insertable<SessionRow> {
  final int id;
  final String activityType;
  final DateTime startTime;
  final DateTime? endTime;
  final String timezone;

  /// 记录开始时的本地日期，格式 yyyy-MM-dd。开始时一次算好，之后不再变（6.2）。
  /// 单独存一列，统计不用每次换算时区，也方便按日索引。
  final String localDate;
  final String status;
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
  final double userWeightKg;
  final int walkDurationS;
  final int runDurationS;
  final double walkDistanceM;
  final double runDistanceM;

  /// 预留给云同步（14.4）
  final String? userId;
  final String syncStatus;
  const SessionRow({
    required this.id,
    required this.activityType,
    required this.startTime,
    this.endTime,
    required this.timezone,
    required this.localDate,
    required this.status,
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
    required this.userWeightKg,
    required this.walkDurationS,
    required this.runDurationS,
    required this.walkDistanceM,
    required this.runDistanceM,
    this.userId,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['activity_type'] = Variable<String>(activityType);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    map['timezone'] = Variable<String>(timezone);
    map['local_date'] = Variable<String>(localDate);
    map['status'] = Variable<String>(status);
    map['moving_duration_s'] = Variable<int>(movingDurationS);
    map['total_duration_s'] = Variable<int>(totalDurationS);
    map['distance_m'] = Variable<double>(distanceM);
    map['avg_speed_mps'] = Variable<double>(avgSpeedMps);
    map['max_speed_mps'] = Variable<double>(maxSpeedMps);
    map['elevation_gain_m'] = Variable<double>(elevationGainM);
    map['elevation_loss_m'] = Variable<double>(elevationLossM);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    if (!nullToAbsent || avgNoiseDb != null) {
      map['avg_noise_db'] = Variable<double>(avgNoiseDb);
    }
    if (!nullToAbsent || avgTemperatureC != null) {
      map['avg_temperature_c'] = Variable<double>(avgTemperatureC);
    }
    map['user_weight_kg'] = Variable<double>(userWeightKg);
    map['walk_duration_s'] = Variable<int>(walkDurationS);
    map['run_duration_s'] = Variable<int>(runDurationS);
    map['walk_distance_m'] = Variable<double>(walkDistanceM);
    map['run_distance_m'] = Variable<double>(runDistanceM);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      activityType: Value(activityType),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      timezone: Value(timezone),
      localDate: Value(localDate),
      status: Value(status),
      movingDurationS: Value(movingDurationS),
      totalDurationS: Value(totalDurationS),
      distanceM: Value(distanceM),
      avgSpeedMps: Value(avgSpeedMps),
      maxSpeedMps: Value(maxSpeedMps),
      elevationGainM: Value(elevationGainM),
      elevationLossM: Value(elevationLossM),
      caloriesKcal: Value(caloriesKcal),
      avgNoiseDb: avgNoiseDb == null && nullToAbsent
          ? const Value.absent()
          : Value(avgNoiseDb),
      avgTemperatureC: avgTemperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(avgTemperatureC),
      userWeightKg: Value(userWeightKg),
      walkDurationS: Value(walkDurationS),
      runDurationS: Value(runDurationS),
      walkDistanceM: Value(walkDistanceM),
      runDistanceM: Value(runDistanceM),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      syncStatus: Value(syncStatus),
    );
  }

  factory SessionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SessionRow(
      id: serializer.fromJson<int>(json['id']),
      activityType: serializer.fromJson<String>(json['activityType']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      timezone: serializer.fromJson<String>(json['timezone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      status: serializer.fromJson<String>(json['status']),
      movingDurationS: serializer.fromJson<int>(json['movingDurationS']),
      totalDurationS: serializer.fromJson<int>(json['totalDurationS']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      avgSpeedMps: serializer.fromJson<double>(json['avgSpeedMps']),
      maxSpeedMps: serializer.fromJson<double>(json['maxSpeedMps']),
      elevationGainM: serializer.fromJson<double>(json['elevationGainM']),
      elevationLossM: serializer.fromJson<double>(json['elevationLossM']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
      avgNoiseDb: serializer.fromJson<double?>(json['avgNoiseDb']),
      avgTemperatureC: serializer.fromJson<double?>(json['avgTemperatureC']),
      userWeightKg: serializer.fromJson<double>(json['userWeightKg']),
      walkDurationS: serializer.fromJson<int>(json['walkDurationS']),
      runDurationS: serializer.fromJson<int>(json['runDurationS']),
      walkDistanceM: serializer.fromJson<double>(json['walkDistanceM']),
      runDistanceM: serializer.fromJson<double>(json['runDistanceM']),
      userId: serializer.fromJson<String?>(json['userId']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'activityType': serializer.toJson<String>(activityType),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'timezone': serializer.toJson<String>(timezone),
      'localDate': serializer.toJson<String>(localDate),
      'status': serializer.toJson<String>(status),
      'movingDurationS': serializer.toJson<int>(movingDurationS),
      'totalDurationS': serializer.toJson<int>(totalDurationS),
      'distanceM': serializer.toJson<double>(distanceM),
      'avgSpeedMps': serializer.toJson<double>(avgSpeedMps),
      'maxSpeedMps': serializer.toJson<double>(maxSpeedMps),
      'elevationGainM': serializer.toJson<double>(elevationGainM),
      'elevationLossM': serializer.toJson<double>(elevationLossM),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
      'avgNoiseDb': serializer.toJson<double?>(avgNoiseDb),
      'avgTemperatureC': serializer.toJson<double?>(avgTemperatureC),
      'userWeightKg': serializer.toJson<double>(userWeightKg),
      'walkDurationS': serializer.toJson<int>(walkDurationS),
      'runDurationS': serializer.toJson<int>(runDurationS),
      'walkDistanceM': serializer.toJson<double>(walkDistanceM),
      'runDistanceM': serializer.toJson<double>(runDistanceM),
      'userId': serializer.toJson<String?>(userId),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  SessionRow copyWith({
    int? id,
    String? activityType,
    DateTime? startTime,
    Value<DateTime?> endTime = const Value.absent(),
    String? timezone,
    String? localDate,
    String? status,
    int? movingDurationS,
    int? totalDurationS,
    double? distanceM,
    double? avgSpeedMps,
    double? maxSpeedMps,
    double? elevationGainM,
    double? elevationLossM,
    double? caloriesKcal,
    Value<double?> avgNoiseDb = const Value.absent(),
    Value<double?> avgTemperatureC = const Value.absent(),
    double? userWeightKg,
    int? walkDurationS,
    int? runDurationS,
    double? walkDistanceM,
    double? runDistanceM,
    Value<String?> userId = const Value.absent(),
    String? syncStatus,
  }) => SessionRow(
    id: id ?? this.id,
    activityType: activityType ?? this.activityType,
    startTime: startTime ?? this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    timezone: timezone ?? this.timezone,
    localDate: localDate ?? this.localDate,
    status: status ?? this.status,
    movingDurationS: movingDurationS ?? this.movingDurationS,
    totalDurationS: totalDurationS ?? this.totalDurationS,
    distanceM: distanceM ?? this.distanceM,
    avgSpeedMps: avgSpeedMps ?? this.avgSpeedMps,
    maxSpeedMps: maxSpeedMps ?? this.maxSpeedMps,
    elevationGainM: elevationGainM ?? this.elevationGainM,
    elevationLossM: elevationLossM ?? this.elevationLossM,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    avgNoiseDb: avgNoiseDb.present ? avgNoiseDb.value : this.avgNoiseDb,
    avgTemperatureC: avgTemperatureC.present
        ? avgTemperatureC.value
        : this.avgTemperatureC,
    userWeightKg: userWeightKg ?? this.userWeightKg,
    walkDurationS: walkDurationS ?? this.walkDurationS,
    runDurationS: runDurationS ?? this.runDurationS,
    walkDistanceM: walkDistanceM ?? this.walkDistanceM,
    runDistanceM: runDistanceM ?? this.runDistanceM,
    userId: userId.present ? userId.value : this.userId,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  SessionRow copyWithCompanion(SessionsCompanion data) {
    return SessionRow(
      id: data.id.present ? data.id.value : this.id,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      timezone: data.timezone.present ? data.timezone.value : this.timezone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      status: data.status.present ? data.status.value : this.status,
      movingDurationS: data.movingDurationS.present
          ? data.movingDurationS.value
          : this.movingDurationS,
      totalDurationS: data.totalDurationS.present
          ? data.totalDurationS.value
          : this.totalDurationS,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      avgSpeedMps: data.avgSpeedMps.present
          ? data.avgSpeedMps.value
          : this.avgSpeedMps,
      maxSpeedMps: data.maxSpeedMps.present
          ? data.maxSpeedMps.value
          : this.maxSpeedMps,
      elevationGainM: data.elevationGainM.present
          ? data.elevationGainM.value
          : this.elevationGainM,
      elevationLossM: data.elevationLossM.present
          ? data.elevationLossM.value
          : this.elevationLossM,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      avgNoiseDb: data.avgNoiseDb.present
          ? data.avgNoiseDb.value
          : this.avgNoiseDb,
      avgTemperatureC: data.avgTemperatureC.present
          ? data.avgTemperatureC.value
          : this.avgTemperatureC,
      userWeightKg: data.userWeightKg.present
          ? data.userWeightKg.value
          : this.userWeightKg,
      walkDurationS: data.walkDurationS.present
          ? data.walkDurationS.value
          : this.walkDurationS,
      runDurationS: data.runDurationS.present
          ? data.runDurationS.value
          : this.runDurationS,
      walkDistanceM: data.walkDistanceM.present
          ? data.walkDistanceM.value
          : this.walkDistanceM,
      runDistanceM: data.runDistanceM.present
          ? data.runDistanceM.value
          : this.runDistanceM,
      userId: data.userId.present ? data.userId.value : this.userId,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SessionRow(')
          ..write('id: $id, ')
          ..write('activityType: $activityType, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('timezone: $timezone, ')
          ..write('localDate: $localDate, ')
          ..write('status: $status, ')
          ..write('movingDurationS: $movingDurationS, ')
          ..write('totalDurationS: $totalDurationS, ')
          ..write('distanceM: $distanceM, ')
          ..write('avgSpeedMps: $avgSpeedMps, ')
          ..write('maxSpeedMps: $maxSpeedMps, ')
          ..write('elevationGainM: $elevationGainM, ')
          ..write('elevationLossM: $elevationLossM, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('avgNoiseDb: $avgNoiseDb, ')
          ..write('avgTemperatureC: $avgTemperatureC, ')
          ..write('userWeightKg: $userWeightKg, ')
          ..write('walkDurationS: $walkDurationS, ')
          ..write('runDurationS: $runDurationS, ')
          ..write('walkDistanceM: $walkDistanceM, ')
          ..write('runDistanceM: $runDistanceM, ')
          ..write('userId: $userId, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    activityType,
    startTime,
    endTime,
    timezone,
    localDate,
    status,
    movingDurationS,
    totalDurationS,
    distanceM,
    avgSpeedMps,
    maxSpeedMps,
    elevationGainM,
    elevationLossM,
    caloriesKcal,
    avgNoiseDb,
    avgTemperatureC,
    userWeightKg,
    walkDurationS,
    runDurationS,
    walkDistanceM,
    runDistanceM,
    userId,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SessionRow &&
          other.id == this.id &&
          other.activityType == this.activityType &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.timezone == this.timezone &&
          other.localDate == this.localDate &&
          other.status == this.status &&
          other.movingDurationS == this.movingDurationS &&
          other.totalDurationS == this.totalDurationS &&
          other.distanceM == this.distanceM &&
          other.avgSpeedMps == this.avgSpeedMps &&
          other.maxSpeedMps == this.maxSpeedMps &&
          other.elevationGainM == this.elevationGainM &&
          other.elevationLossM == this.elevationLossM &&
          other.caloriesKcal == this.caloriesKcal &&
          other.avgNoiseDb == this.avgNoiseDb &&
          other.avgTemperatureC == this.avgTemperatureC &&
          other.userWeightKg == this.userWeightKg &&
          other.walkDurationS == this.walkDurationS &&
          other.runDurationS == this.runDurationS &&
          other.walkDistanceM == this.walkDistanceM &&
          other.runDistanceM == this.runDistanceM &&
          other.userId == this.userId &&
          other.syncStatus == this.syncStatus);
}

class SessionsCompanion extends UpdateCompanion<SessionRow> {
  final Value<int> id;
  final Value<String> activityType;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<String> timezone;
  final Value<String> localDate;
  final Value<String> status;
  final Value<int> movingDurationS;
  final Value<int> totalDurationS;
  final Value<double> distanceM;
  final Value<double> avgSpeedMps;
  final Value<double> maxSpeedMps;
  final Value<double> elevationGainM;
  final Value<double> elevationLossM;
  final Value<double> caloriesKcal;
  final Value<double?> avgNoiseDb;
  final Value<double?> avgTemperatureC;
  final Value<double> userWeightKg;
  final Value<int> walkDurationS;
  final Value<int> runDurationS;
  final Value<double> walkDistanceM;
  final Value<double> runDistanceM;
  final Value<String?> userId;
  final Value<String> syncStatus;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.activityType = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.timezone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.status = const Value.absent(),
    this.movingDurationS = const Value.absent(),
    this.totalDurationS = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.avgSpeedMps = const Value.absent(),
    this.maxSpeedMps = const Value.absent(),
    this.elevationGainM = const Value.absent(),
    this.elevationLossM = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.avgNoiseDb = const Value.absent(),
    this.avgTemperatureC = const Value.absent(),
    this.userWeightKg = const Value.absent(),
    this.walkDurationS = const Value.absent(),
    this.runDurationS = const Value.absent(),
    this.walkDistanceM = const Value.absent(),
    this.runDistanceM = const Value.absent(),
    this.userId = const Value.absent(),
    this.syncStatus = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    this.activityType = const Value.absent(),
    required DateTime startTime,
    this.endTime = const Value.absent(),
    required String timezone,
    required String localDate,
    this.status = const Value.absent(),
    this.movingDurationS = const Value.absent(),
    this.totalDurationS = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.avgSpeedMps = const Value.absent(),
    this.maxSpeedMps = const Value.absent(),
    this.elevationGainM = const Value.absent(),
    this.elevationLossM = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.avgNoiseDb = const Value.absent(),
    this.avgTemperatureC = const Value.absent(),
    required double userWeightKg,
    this.walkDurationS = const Value.absent(),
    this.runDurationS = const Value.absent(),
    this.walkDistanceM = const Value.absent(),
    this.runDistanceM = const Value.absent(),
    this.userId = const Value.absent(),
    this.syncStatus = const Value.absent(),
  }) : startTime = Value(startTime),
       timezone = Value(timezone),
       localDate = Value(localDate),
       userWeightKg = Value(userWeightKg);
  static Insertable<SessionRow> custom({
    Expression<int>? id,
    Expression<String>? activityType,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<String>? timezone,
    Expression<String>? localDate,
    Expression<String>? status,
    Expression<int>? movingDurationS,
    Expression<int>? totalDurationS,
    Expression<double>? distanceM,
    Expression<double>? avgSpeedMps,
    Expression<double>? maxSpeedMps,
    Expression<double>? elevationGainM,
    Expression<double>? elevationLossM,
    Expression<double>? caloriesKcal,
    Expression<double>? avgNoiseDb,
    Expression<double>? avgTemperatureC,
    Expression<double>? userWeightKg,
    Expression<int>? walkDurationS,
    Expression<int>? runDurationS,
    Expression<double>? walkDistanceM,
    Expression<double>? runDistanceM,
    Expression<String>? userId,
    Expression<String>? syncStatus,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activityType != null) 'activity_type': activityType,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (timezone != null) 'timezone': timezone,
      if (localDate != null) 'local_date': localDate,
      if (status != null) 'status': status,
      if (movingDurationS != null) 'moving_duration_s': movingDurationS,
      if (totalDurationS != null) 'total_duration_s': totalDurationS,
      if (distanceM != null) 'distance_m': distanceM,
      if (avgSpeedMps != null) 'avg_speed_mps': avgSpeedMps,
      if (maxSpeedMps != null) 'max_speed_mps': maxSpeedMps,
      if (elevationGainM != null) 'elevation_gain_m': elevationGainM,
      if (elevationLossM != null) 'elevation_loss_m': elevationLossM,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (avgNoiseDb != null) 'avg_noise_db': avgNoiseDb,
      if (avgTemperatureC != null) 'avg_temperature_c': avgTemperatureC,
      if (userWeightKg != null) 'user_weight_kg': userWeightKg,
      if (walkDurationS != null) 'walk_duration_s': walkDurationS,
      if (runDurationS != null) 'run_duration_s': runDurationS,
      if (walkDistanceM != null) 'walk_distance_m': walkDistanceM,
      if (runDistanceM != null) 'run_distance_m': runDistanceM,
      if (userId != null) 'user_id': userId,
      if (syncStatus != null) 'sync_status': syncStatus,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<String>? activityType,
    Value<DateTime>? startTime,
    Value<DateTime?>? endTime,
    Value<String>? timezone,
    Value<String>? localDate,
    Value<String>? status,
    Value<int>? movingDurationS,
    Value<int>? totalDurationS,
    Value<double>? distanceM,
    Value<double>? avgSpeedMps,
    Value<double>? maxSpeedMps,
    Value<double>? elevationGainM,
    Value<double>? elevationLossM,
    Value<double>? caloriesKcal,
    Value<double?>? avgNoiseDb,
    Value<double?>? avgTemperatureC,
    Value<double>? userWeightKg,
    Value<int>? walkDurationS,
    Value<int>? runDurationS,
    Value<double>? walkDistanceM,
    Value<double>? runDistanceM,
    Value<String?>? userId,
    Value<String>? syncStatus,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      activityType: activityType ?? this.activityType,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      timezone: timezone ?? this.timezone,
      localDate: localDate ?? this.localDate,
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
      userWeightKg: userWeightKg ?? this.userWeightKg,
      walkDurationS: walkDurationS ?? this.walkDurationS,
      runDurationS: runDurationS ?? this.runDurationS,
      walkDistanceM: walkDistanceM ?? this.walkDistanceM,
      runDistanceM: runDistanceM ?? this.runDistanceM,
      userId: userId ?? this.userId,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (timezone.present) {
      map['timezone'] = Variable<String>(timezone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (movingDurationS.present) {
      map['moving_duration_s'] = Variable<int>(movingDurationS.value);
    }
    if (totalDurationS.present) {
      map['total_duration_s'] = Variable<int>(totalDurationS.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (avgSpeedMps.present) {
      map['avg_speed_mps'] = Variable<double>(avgSpeedMps.value);
    }
    if (maxSpeedMps.present) {
      map['max_speed_mps'] = Variable<double>(maxSpeedMps.value);
    }
    if (elevationGainM.present) {
      map['elevation_gain_m'] = Variable<double>(elevationGainM.value);
    }
    if (elevationLossM.present) {
      map['elevation_loss_m'] = Variable<double>(elevationLossM.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (avgNoiseDb.present) {
      map['avg_noise_db'] = Variable<double>(avgNoiseDb.value);
    }
    if (avgTemperatureC.present) {
      map['avg_temperature_c'] = Variable<double>(avgTemperatureC.value);
    }
    if (userWeightKg.present) {
      map['user_weight_kg'] = Variable<double>(userWeightKg.value);
    }
    if (walkDurationS.present) {
      map['walk_duration_s'] = Variable<int>(walkDurationS.value);
    }
    if (runDurationS.present) {
      map['run_duration_s'] = Variable<int>(runDurationS.value);
    }
    if (walkDistanceM.present) {
      map['walk_distance_m'] = Variable<double>(walkDistanceM.value);
    }
    if (runDistanceM.present) {
      map['run_distance_m'] = Variable<double>(runDistanceM.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('activityType: $activityType, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('timezone: $timezone, ')
          ..write('localDate: $localDate, ')
          ..write('status: $status, ')
          ..write('movingDurationS: $movingDurationS, ')
          ..write('totalDurationS: $totalDurationS, ')
          ..write('distanceM: $distanceM, ')
          ..write('avgSpeedMps: $avgSpeedMps, ')
          ..write('maxSpeedMps: $maxSpeedMps, ')
          ..write('elevationGainM: $elevationGainM, ')
          ..write('elevationLossM: $elevationLossM, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('avgNoiseDb: $avgNoiseDb, ')
          ..write('avgTemperatureC: $avgTemperatureC, ')
          ..write('userWeightKg: $userWeightKg, ')
          ..write('walkDurationS: $walkDurationS, ')
          ..write('runDurationS: $runDurationS, ')
          ..write('walkDistanceM: $walkDistanceM, ')
          ..write('runDistanceM: $runDistanceM, ')
          ..write('userId: $userId, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }
}

class $TrackPointsTable extends TrackPoints
    with TableInfo<$TrackPointsTable, TrackPointRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrackPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _altitudeMMeta = const VerificationMeta(
    'altitudeM',
  );
  @override
  late final GeneratedColumn<double> altitudeM = GeneratedColumn<double>(
    'altitude_m',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horizontalAccuracyMMeta =
      const VerificationMeta('horizontalAccuracyM');
  @override
  late final GeneratedColumn<double> horizontalAccuracyM =
      GeneratedColumn<double>(
        'horizontal_accuracy_m',
        aliasedName,
        true,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _speedMpsMeta = const VerificationMeta(
    'speedMps',
  );
  @override
  late final GeneratedColumn<double> speedMps = GeneratedColumn<double>(
    'speed_mps',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bearingMeta = const VerificationMeta(
    'bearing',
  );
  @override
  late final GeneratedColumn<double> bearing = GeneratedColumn<double>(
    'bearing',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFilteredMeta = const VerificationMeta(
    'isFiltered',
  );
  @override
  late final GeneratedColumn<bool> isFiltered = GeneratedColumn<bool>(
    'is_filtered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_filtered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _segmentBreakMeta = const VerificationMeta(
    'segmentBreak',
  );
  @override
  late final GeneratedColumn<bool> segmentBreak = GeneratedColumn<bool>(
    'segment_break',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("segment_break" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    timestamp,
    latitude,
    longitude,
    altitudeM,
    horizontalAccuracyM,
    speedMps,
    bearing,
    isFiltered,
    segmentBreak,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'track_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrackPointRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('altitude_m')) {
      context.handle(
        _altitudeMMeta,
        altitudeM.isAcceptableOrUnknown(data['altitude_m']!, _altitudeMMeta),
      );
    }
    if (data.containsKey('horizontal_accuracy_m')) {
      context.handle(
        _horizontalAccuracyMMeta,
        horizontalAccuracyM.isAcceptableOrUnknown(
          data['horizontal_accuracy_m']!,
          _horizontalAccuracyMMeta,
        ),
      );
    }
    if (data.containsKey('speed_mps')) {
      context.handle(
        _speedMpsMeta,
        speedMps.isAcceptableOrUnknown(data['speed_mps']!, _speedMpsMeta),
      );
    }
    if (data.containsKey('bearing')) {
      context.handle(
        _bearingMeta,
        bearing.isAcceptableOrUnknown(data['bearing']!, _bearingMeta),
      );
    }
    if (data.containsKey('is_filtered')) {
      context.handle(
        _isFilteredMeta,
        isFiltered.isAcceptableOrUnknown(data['is_filtered']!, _isFilteredMeta),
      );
    }
    if (data.containsKey('segment_break')) {
      context.handle(
        _segmentBreakMeta,
        segmentBreak.isAcceptableOrUnknown(
          data['segment_break']!,
          _segmentBreakMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TrackPointRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrackPointRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      altitudeM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altitude_m'],
      ),
      horizontalAccuracyM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}horizontal_accuracy_m'],
      ),
      speedMps: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speed_mps'],
      ),
      bearing: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bearing'],
      ),
      isFiltered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_filtered'],
      )!,
      segmentBreak: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}segment_break'],
      )!,
    );
  }

  @override
  $TrackPointsTable createAlias(String alias) {
    return $TrackPointsTable(attachedDatabase, alias);
  }
}

class TrackPointRow extends DataClass implements Insertable<TrackPointRow> {
  final int id;
  final int sessionId;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double? altitudeM;
  final double? horizontalAccuracyM;
  final double? speedMps;
  final double? bearing;
  final bool isFiltered;
  final bool segmentBreak;
  const TrackPointRow({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.altitudeM,
    this.horizontalAccuracyM,
    this.speedMps,
    this.bearing,
    required this.isFiltered,
    required this.segmentBreak,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    if (!nullToAbsent || altitudeM != null) {
      map['altitude_m'] = Variable<double>(altitudeM);
    }
    if (!nullToAbsent || horizontalAccuracyM != null) {
      map['horizontal_accuracy_m'] = Variable<double>(horizontalAccuracyM);
    }
    if (!nullToAbsent || speedMps != null) {
      map['speed_mps'] = Variable<double>(speedMps);
    }
    if (!nullToAbsent || bearing != null) {
      map['bearing'] = Variable<double>(bearing);
    }
    map['is_filtered'] = Variable<bool>(isFiltered);
    map['segment_break'] = Variable<bool>(segmentBreak);
    return map;
  }

  TrackPointsCompanion toCompanion(bool nullToAbsent) {
    return TrackPointsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      timestamp: Value(timestamp),
      latitude: Value(latitude),
      longitude: Value(longitude),
      altitudeM: altitudeM == null && nullToAbsent
          ? const Value.absent()
          : Value(altitudeM),
      horizontalAccuracyM: horizontalAccuracyM == null && nullToAbsent
          ? const Value.absent()
          : Value(horizontalAccuracyM),
      speedMps: speedMps == null && nullToAbsent
          ? const Value.absent()
          : Value(speedMps),
      bearing: bearing == null && nullToAbsent
          ? const Value.absent()
          : Value(bearing),
      isFiltered: Value(isFiltered),
      segmentBreak: Value(segmentBreak),
    );
  }

  factory TrackPointRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrackPointRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      altitudeM: serializer.fromJson<double?>(json['altitudeM']),
      horizontalAccuracyM: serializer.fromJson<double?>(
        json['horizontalAccuracyM'],
      ),
      speedMps: serializer.fromJson<double?>(json['speedMps']),
      bearing: serializer.fromJson<double?>(json['bearing']),
      isFiltered: serializer.fromJson<bool>(json['isFiltered']),
      segmentBreak: serializer.fromJson<bool>(json['segmentBreak']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'altitudeM': serializer.toJson<double?>(altitudeM),
      'horizontalAccuracyM': serializer.toJson<double?>(horizontalAccuracyM),
      'speedMps': serializer.toJson<double?>(speedMps),
      'bearing': serializer.toJson<double?>(bearing),
      'isFiltered': serializer.toJson<bool>(isFiltered),
      'segmentBreak': serializer.toJson<bool>(segmentBreak),
    };
  }

  TrackPointRow copyWith({
    int? id,
    int? sessionId,
    DateTime? timestamp,
    double? latitude,
    double? longitude,
    Value<double?> altitudeM = const Value.absent(),
    Value<double?> horizontalAccuracyM = const Value.absent(),
    Value<double?> speedMps = const Value.absent(),
    Value<double?> bearing = const Value.absent(),
    bool? isFiltered,
    bool? segmentBreak,
  }) => TrackPointRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    timestamp: timestamp ?? this.timestamp,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    altitudeM: altitudeM.present ? altitudeM.value : this.altitudeM,
    horizontalAccuracyM: horizontalAccuracyM.present
        ? horizontalAccuracyM.value
        : this.horizontalAccuracyM,
    speedMps: speedMps.present ? speedMps.value : this.speedMps,
    bearing: bearing.present ? bearing.value : this.bearing,
    isFiltered: isFiltered ?? this.isFiltered,
    segmentBreak: segmentBreak ?? this.segmentBreak,
  );
  TrackPointRow copyWithCompanion(TrackPointsCompanion data) {
    return TrackPointRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      altitudeM: data.altitudeM.present ? data.altitudeM.value : this.altitudeM,
      horizontalAccuracyM: data.horizontalAccuracyM.present
          ? data.horizontalAccuracyM.value
          : this.horizontalAccuracyM,
      speedMps: data.speedMps.present ? data.speedMps.value : this.speedMps,
      bearing: data.bearing.present ? data.bearing.value : this.bearing,
      isFiltered: data.isFiltered.present
          ? data.isFiltered.value
          : this.isFiltered,
      segmentBreak: data.segmentBreak.present
          ? data.segmentBreak.value
          : this.segmentBreak,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrackPointRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('horizontalAccuracyM: $horizontalAccuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('bearing: $bearing, ')
          ..write('isFiltered: $isFiltered, ')
          ..write('segmentBreak: $segmentBreak')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    timestamp,
    latitude,
    longitude,
    altitudeM,
    horizontalAccuracyM,
    speedMps,
    bearing,
    isFiltered,
    segmentBreak,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrackPointRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.timestamp == this.timestamp &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.altitudeM == this.altitudeM &&
          other.horizontalAccuracyM == this.horizontalAccuracyM &&
          other.speedMps == this.speedMps &&
          other.bearing == this.bearing &&
          other.isFiltered == this.isFiltered &&
          other.segmentBreak == this.segmentBreak);
}

class TrackPointsCompanion extends UpdateCompanion<TrackPointRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<DateTime> timestamp;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<double?> altitudeM;
  final Value<double?> horizontalAccuracyM;
  final Value<double?> speedMps;
  final Value<double?> bearing;
  final Value<bool> isFiltered;
  final Value<bool> segmentBreak;
  const TrackPointsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.altitudeM = const Value.absent(),
    this.horizontalAccuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.bearing = const Value.absent(),
    this.isFiltered = const Value.absent(),
    this.segmentBreak = const Value.absent(),
  });
  TrackPointsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required DateTime timestamp,
    required double latitude,
    required double longitude,
    this.altitudeM = const Value.absent(),
    this.horizontalAccuracyM = const Value.absent(),
    this.speedMps = const Value.absent(),
    this.bearing = const Value.absent(),
    this.isFiltered = const Value.absent(),
    this.segmentBreak = const Value.absent(),
  }) : sessionId = Value(sessionId),
       timestamp = Value(timestamp),
       latitude = Value(latitude),
       longitude = Value(longitude);
  static Insertable<TrackPointRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<DateTime>? timestamp,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<double>? altitudeM,
    Expression<double>? horizontalAccuracyM,
    Expression<double>? speedMps,
    Expression<double>? bearing,
    Expression<bool>? isFiltered,
    Expression<bool>? segmentBreak,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (timestamp != null) 'timestamp': timestamp,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (altitudeM != null) 'altitude_m': altitudeM,
      if (horizontalAccuracyM != null)
        'horizontal_accuracy_m': horizontalAccuracyM,
      if (speedMps != null) 'speed_mps': speedMps,
      if (bearing != null) 'bearing': bearing,
      if (isFiltered != null) 'is_filtered': isFiltered,
      if (segmentBreak != null) 'segment_break': segmentBreak,
    });
  }

  TrackPointsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<DateTime>? timestamp,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<double?>? altitudeM,
    Value<double?>? horizontalAccuracyM,
    Value<double?>? speedMps,
    Value<double?>? bearing,
    Value<bool>? isFiltered,
    Value<bool>? segmentBreak,
  }) {
    return TrackPointsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      timestamp: timestamp ?? this.timestamp,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitudeM: altitudeM ?? this.altitudeM,
      horizontalAccuracyM: horizontalAccuracyM ?? this.horizontalAccuracyM,
      speedMps: speedMps ?? this.speedMps,
      bearing: bearing ?? this.bearing,
      isFiltered: isFiltered ?? this.isFiltered,
      segmentBreak: segmentBreak ?? this.segmentBreak,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (altitudeM.present) {
      map['altitude_m'] = Variable<double>(altitudeM.value);
    }
    if (horizontalAccuracyM.present) {
      map['horizontal_accuracy_m'] = Variable<double>(
        horizontalAccuracyM.value,
      );
    }
    if (speedMps.present) {
      map['speed_mps'] = Variable<double>(speedMps.value);
    }
    if (bearing.present) {
      map['bearing'] = Variable<double>(bearing.value);
    }
    if (isFiltered.present) {
      map['is_filtered'] = Variable<bool>(isFiltered.value);
    }
    if (segmentBreak.present) {
      map['segment_break'] = Variable<bool>(segmentBreak.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrackPointsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('altitudeM: $altitudeM, ')
          ..write('horizontalAccuracyM: $horizontalAccuracyM, ')
          ..write('speedMps: $speedMps, ')
          ..write('bearing: $bearing, ')
          ..write('isFiltered: $isFiltered, ')
          ..write('segmentBreak: $segmentBreak')
          ..write(')'))
        .toString();
  }
}

class $SensorSamplesTable extends SensorSamples
    with TableInfo<$SensorSamplesTable, SensorSampleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SensorSamplesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accelMeanMeta = const VerificationMeta(
    'accelMean',
  );
  @override
  late final GeneratedColumn<double> accelMean = GeneratedColumn<double>(
    'accel_mean',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _accelPeakMeta = const VerificationMeta(
    'accelPeak',
  );
  @override
  late final GeneratedColumn<double> accelPeak = GeneratedColumn<double>(
    'accel_peak',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepCountMeta = const VerificationMeta(
    'stepCount',
  );
  @override
  late final GeneratedColumn<int> stepCount = GeneratedColumn<int>(
    'step_count',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cadenceSpmMeta = const VerificationMeta(
    'cadenceSpm',
  );
  @override
  late final GeneratedColumn<double> cadenceSpm = GeneratedColumn<double>(
    'cadence_spm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gaitMeta = const VerificationMeta('gait');
  @override
  late final GeneratedColumn<String> gait = GeneratedColumn<String>(
    'gait',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gaitSourceMeta = const VerificationMeta(
    'gaitSource',
  );
  @override
  late final GeneratedColumn<String> gaitSource = GeneratedColumn<String>(
    'gait_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _noiseDbMeta = const VerificationMeta(
    'noiseDb',
  );
  @override
  late final GeneratedColumn<double> noiseDb = GeneratedColumn<double>(
    'noise_db',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pressureHpaMeta = const VerificationMeta(
    'pressureHpa',
  );
  @override
  late final GeneratedColumn<double> pressureHpa = GeneratedColumn<double>(
    'pressure_hpa',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureCMeta = const VerificationMeta(
    'temperatureC',
  );
  @override
  late final GeneratedColumn<double> temperatureC = GeneratedColumn<double>(
    'temperature_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _temperatureSourceMeta = const VerificationMeta(
    'temperatureSource',
  );
  @override
  late final GeneratedColumn<String> temperatureSource =
      GeneratedColumn<String>(
        'temperature_source',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    timestamp,
    accelMean,
    accelPeak,
    stepCount,
    cadenceSpm,
    gait,
    gaitSource,
    noiseDb,
    pressureHpa,
    temperatureC,
    temperatureSource,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sensor_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<SensorSampleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('accel_mean')) {
      context.handle(
        _accelMeanMeta,
        accelMean.isAcceptableOrUnknown(data['accel_mean']!, _accelMeanMeta),
      );
    }
    if (data.containsKey('accel_peak')) {
      context.handle(
        _accelPeakMeta,
        accelPeak.isAcceptableOrUnknown(data['accel_peak']!, _accelPeakMeta),
      );
    }
    if (data.containsKey('step_count')) {
      context.handle(
        _stepCountMeta,
        stepCount.isAcceptableOrUnknown(data['step_count']!, _stepCountMeta),
      );
    }
    if (data.containsKey('cadence_spm')) {
      context.handle(
        _cadenceSpmMeta,
        cadenceSpm.isAcceptableOrUnknown(data['cadence_spm']!, _cadenceSpmMeta),
      );
    }
    if (data.containsKey('gait')) {
      context.handle(
        _gaitMeta,
        gait.isAcceptableOrUnknown(data['gait']!, _gaitMeta),
      );
    }
    if (data.containsKey('gait_source')) {
      context.handle(
        _gaitSourceMeta,
        gaitSource.isAcceptableOrUnknown(data['gait_source']!, _gaitSourceMeta),
      );
    }
    if (data.containsKey('noise_db')) {
      context.handle(
        _noiseDbMeta,
        noiseDb.isAcceptableOrUnknown(data['noise_db']!, _noiseDbMeta),
      );
    }
    if (data.containsKey('pressure_hpa')) {
      context.handle(
        _pressureHpaMeta,
        pressureHpa.isAcceptableOrUnknown(
          data['pressure_hpa']!,
          _pressureHpaMeta,
        ),
      );
    }
    if (data.containsKey('temperature_c')) {
      context.handle(
        _temperatureCMeta,
        temperatureC.isAcceptableOrUnknown(
          data['temperature_c']!,
          _temperatureCMeta,
        ),
      );
    }
    if (data.containsKey('temperature_source')) {
      context.handle(
        _temperatureSourceMeta,
        temperatureSource.isAcceptableOrUnknown(
          data['temperature_source']!,
          _temperatureSourceMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SensorSampleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SensorSampleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      accelMean: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accel_mean'],
      ),
      accelPeak: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}accel_peak'],
      ),
      stepCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_count'],
      ),
      cadenceSpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cadence_spm'],
      ),
      gait: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gait'],
      ),
      gaitSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gait_source'],
      )!,
      noiseDb: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}noise_db'],
      ),
      pressureHpa: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pressure_hpa'],
      ),
      temperatureC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temperature_c'],
      ),
      temperatureSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temperature_source'],
      ),
    );
  }

  @override
  $SensorSamplesTable createAlias(String alias) {
    return $SensorSamplesTable(attachedDatabase, alias);
  }
}

class SensorSampleRow extends DataClass implements Insertable<SensorSampleRow> {
  final int id;
  final int sessionId;
  final DateTime timestamp;
  final double? accelMean;
  final double? accelPeak;
  final int? stepCount;
  final double? cadenceSpm;
  final String? gait;
  final String gaitSource;
  final double? noiseDb;
  final double? pressureHpa;
  final double? temperatureC;
  final String? temperatureSource;
  const SensorSampleRow({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    this.accelMean,
    this.accelPeak,
    this.stepCount,
    this.cadenceSpm,
    this.gait,
    required this.gaitSource,
    this.noiseDb,
    this.pressureHpa,
    this.temperatureC,
    this.temperatureSource,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    if (!nullToAbsent || accelMean != null) {
      map['accel_mean'] = Variable<double>(accelMean);
    }
    if (!nullToAbsent || accelPeak != null) {
      map['accel_peak'] = Variable<double>(accelPeak);
    }
    if (!nullToAbsent || stepCount != null) {
      map['step_count'] = Variable<int>(stepCount);
    }
    if (!nullToAbsent || cadenceSpm != null) {
      map['cadence_spm'] = Variable<double>(cadenceSpm);
    }
    if (!nullToAbsent || gait != null) {
      map['gait'] = Variable<String>(gait);
    }
    map['gait_source'] = Variable<String>(gaitSource);
    if (!nullToAbsent || noiseDb != null) {
      map['noise_db'] = Variable<double>(noiseDb);
    }
    if (!nullToAbsent || pressureHpa != null) {
      map['pressure_hpa'] = Variable<double>(pressureHpa);
    }
    if (!nullToAbsent || temperatureC != null) {
      map['temperature_c'] = Variable<double>(temperatureC);
    }
    if (!nullToAbsent || temperatureSource != null) {
      map['temperature_source'] = Variable<String>(temperatureSource);
    }
    return map;
  }

  SensorSamplesCompanion toCompanion(bool nullToAbsent) {
    return SensorSamplesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      timestamp: Value(timestamp),
      accelMean: accelMean == null && nullToAbsent
          ? const Value.absent()
          : Value(accelMean),
      accelPeak: accelPeak == null && nullToAbsent
          ? const Value.absent()
          : Value(accelPeak),
      stepCount: stepCount == null && nullToAbsent
          ? const Value.absent()
          : Value(stepCount),
      cadenceSpm: cadenceSpm == null && nullToAbsent
          ? const Value.absent()
          : Value(cadenceSpm),
      gait: gait == null && nullToAbsent ? const Value.absent() : Value(gait),
      gaitSource: Value(gaitSource),
      noiseDb: noiseDb == null && nullToAbsent
          ? const Value.absent()
          : Value(noiseDb),
      pressureHpa: pressureHpa == null && nullToAbsent
          ? const Value.absent()
          : Value(pressureHpa),
      temperatureC: temperatureC == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureC),
      temperatureSource: temperatureSource == null && nullToAbsent
          ? const Value.absent()
          : Value(temperatureSource),
    );
  }

  factory SensorSampleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SensorSampleRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      accelMean: serializer.fromJson<double?>(json['accelMean']),
      accelPeak: serializer.fromJson<double?>(json['accelPeak']),
      stepCount: serializer.fromJson<int?>(json['stepCount']),
      cadenceSpm: serializer.fromJson<double?>(json['cadenceSpm']),
      gait: serializer.fromJson<String?>(json['gait']),
      gaitSource: serializer.fromJson<String>(json['gaitSource']),
      noiseDb: serializer.fromJson<double?>(json['noiseDb']),
      pressureHpa: serializer.fromJson<double?>(json['pressureHpa']),
      temperatureC: serializer.fromJson<double?>(json['temperatureC']),
      temperatureSource: serializer.fromJson<String?>(
        json['temperatureSource'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'accelMean': serializer.toJson<double?>(accelMean),
      'accelPeak': serializer.toJson<double?>(accelPeak),
      'stepCount': serializer.toJson<int?>(stepCount),
      'cadenceSpm': serializer.toJson<double?>(cadenceSpm),
      'gait': serializer.toJson<String?>(gait),
      'gaitSource': serializer.toJson<String>(gaitSource),
      'noiseDb': serializer.toJson<double?>(noiseDb),
      'pressureHpa': serializer.toJson<double?>(pressureHpa),
      'temperatureC': serializer.toJson<double?>(temperatureC),
      'temperatureSource': serializer.toJson<String?>(temperatureSource),
    };
  }

  SensorSampleRow copyWith({
    int? id,
    int? sessionId,
    DateTime? timestamp,
    Value<double?> accelMean = const Value.absent(),
    Value<double?> accelPeak = const Value.absent(),
    Value<int?> stepCount = const Value.absent(),
    Value<double?> cadenceSpm = const Value.absent(),
    Value<String?> gait = const Value.absent(),
    String? gaitSource,
    Value<double?> noiseDb = const Value.absent(),
    Value<double?> pressureHpa = const Value.absent(),
    Value<double?> temperatureC = const Value.absent(),
    Value<String?> temperatureSource = const Value.absent(),
  }) => SensorSampleRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    timestamp: timestamp ?? this.timestamp,
    accelMean: accelMean.present ? accelMean.value : this.accelMean,
    accelPeak: accelPeak.present ? accelPeak.value : this.accelPeak,
    stepCount: stepCount.present ? stepCount.value : this.stepCount,
    cadenceSpm: cadenceSpm.present ? cadenceSpm.value : this.cadenceSpm,
    gait: gait.present ? gait.value : this.gait,
    gaitSource: gaitSource ?? this.gaitSource,
    noiseDb: noiseDb.present ? noiseDb.value : this.noiseDb,
    pressureHpa: pressureHpa.present ? pressureHpa.value : this.pressureHpa,
    temperatureC: temperatureC.present ? temperatureC.value : this.temperatureC,
    temperatureSource: temperatureSource.present
        ? temperatureSource.value
        : this.temperatureSource,
  );
  SensorSampleRow copyWithCompanion(SensorSamplesCompanion data) {
    return SensorSampleRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      accelMean: data.accelMean.present ? data.accelMean.value : this.accelMean,
      accelPeak: data.accelPeak.present ? data.accelPeak.value : this.accelPeak,
      stepCount: data.stepCount.present ? data.stepCount.value : this.stepCount,
      cadenceSpm: data.cadenceSpm.present
          ? data.cadenceSpm.value
          : this.cadenceSpm,
      gait: data.gait.present ? data.gait.value : this.gait,
      gaitSource: data.gaitSource.present
          ? data.gaitSource.value
          : this.gaitSource,
      noiseDb: data.noiseDb.present ? data.noiseDb.value : this.noiseDb,
      pressureHpa: data.pressureHpa.present
          ? data.pressureHpa.value
          : this.pressureHpa,
      temperatureC: data.temperatureC.present
          ? data.temperatureC.value
          : this.temperatureC,
      temperatureSource: data.temperatureSource.present
          ? data.temperatureSource.value
          : this.temperatureSource,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SensorSampleRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('accelMean: $accelMean, ')
          ..write('accelPeak: $accelPeak, ')
          ..write('stepCount: $stepCount, ')
          ..write('cadenceSpm: $cadenceSpm, ')
          ..write('gait: $gait, ')
          ..write('gaitSource: $gaitSource, ')
          ..write('noiseDb: $noiseDb, ')
          ..write('pressureHpa: $pressureHpa, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('temperatureSource: $temperatureSource')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    timestamp,
    accelMean,
    accelPeak,
    stepCount,
    cadenceSpm,
    gait,
    gaitSource,
    noiseDb,
    pressureHpa,
    temperatureC,
    temperatureSource,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SensorSampleRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.timestamp == this.timestamp &&
          other.accelMean == this.accelMean &&
          other.accelPeak == this.accelPeak &&
          other.stepCount == this.stepCount &&
          other.cadenceSpm == this.cadenceSpm &&
          other.gait == this.gait &&
          other.gaitSource == this.gaitSource &&
          other.noiseDb == this.noiseDb &&
          other.pressureHpa == this.pressureHpa &&
          other.temperatureC == this.temperatureC &&
          other.temperatureSource == this.temperatureSource);
}

class SensorSamplesCompanion extends UpdateCompanion<SensorSampleRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<DateTime> timestamp;
  final Value<double?> accelMean;
  final Value<double?> accelPeak;
  final Value<int?> stepCount;
  final Value<double?> cadenceSpm;
  final Value<String?> gait;
  final Value<String> gaitSource;
  final Value<double?> noiseDb;
  final Value<double?> pressureHpa;
  final Value<double?> temperatureC;
  final Value<String?> temperatureSource;
  const SensorSamplesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.accelMean = const Value.absent(),
    this.accelPeak = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.cadenceSpm = const Value.absent(),
    this.gait = const Value.absent(),
    this.gaitSource = const Value.absent(),
    this.noiseDb = const Value.absent(),
    this.pressureHpa = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.temperatureSource = const Value.absent(),
  });
  SensorSamplesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required DateTime timestamp,
    this.accelMean = const Value.absent(),
    this.accelPeak = const Value.absent(),
    this.stepCount = const Value.absent(),
    this.cadenceSpm = const Value.absent(),
    this.gait = const Value.absent(),
    this.gaitSource = const Value.absent(),
    this.noiseDb = const Value.absent(),
    this.pressureHpa = const Value.absent(),
    this.temperatureC = const Value.absent(),
    this.temperatureSource = const Value.absent(),
  }) : sessionId = Value(sessionId),
       timestamp = Value(timestamp);
  static Insertable<SensorSampleRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<DateTime>? timestamp,
    Expression<double>? accelMean,
    Expression<double>? accelPeak,
    Expression<int>? stepCount,
    Expression<double>? cadenceSpm,
    Expression<String>? gait,
    Expression<String>? gaitSource,
    Expression<double>? noiseDb,
    Expression<double>? pressureHpa,
    Expression<double>? temperatureC,
    Expression<String>? temperatureSource,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (timestamp != null) 'timestamp': timestamp,
      if (accelMean != null) 'accel_mean': accelMean,
      if (accelPeak != null) 'accel_peak': accelPeak,
      if (stepCount != null) 'step_count': stepCount,
      if (cadenceSpm != null) 'cadence_spm': cadenceSpm,
      if (gait != null) 'gait': gait,
      if (gaitSource != null) 'gait_source': gaitSource,
      if (noiseDb != null) 'noise_db': noiseDb,
      if (pressureHpa != null) 'pressure_hpa': pressureHpa,
      if (temperatureC != null) 'temperature_c': temperatureC,
      if (temperatureSource != null) 'temperature_source': temperatureSource,
    });
  }

  SensorSamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<DateTime>? timestamp,
    Value<double?>? accelMean,
    Value<double?>? accelPeak,
    Value<int?>? stepCount,
    Value<double?>? cadenceSpm,
    Value<String?>? gait,
    Value<String>? gaitSource,
    Value<double?>? noiseDb,
    Value<double?>? pressureHpa,
    Value<double?>? temperatureC,
    Value<String?>? temperatureSource,
  }) {
    return SensorSamplesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      timestamp: timestamp ?? this.timestamp,
      accelMean: accelMean ?? this.accelMean,
      accelPeak: accelPeak ?? this.accelPeak,
      stepCount: stepCount ?? this.stepCount,
      cadenceSpm: cadenceSpm ?? this.cadenceSpm,
      gait: gait ?? this.gait,
      gaitSource: gaitSource ?? this.gaitSource,
      noiseDb: noiseDb ?? this.noiseDb,
      pressureHpa: pressureHpa ?? this.pressureHpa,
      temperatureC: temperatureC ?? this.temperatureC,
      temperatureSource: temperatureSource ?? this.temperatureSource,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (accelMean.present) {
      map['accel_mean'] = Variable<double>(accelMean.value);
    }
    if (accelPeak.present) {
      map['accel_peak'] = Variable<double>(accelPeak.value);
    }
    if (stepCount.present) {
      map['step_count'] = Variable<int>(stepCount.value);
    }
    if (cadenceSpm.present) {
      map['cadence_spm'] = Variable<double>(cadenceSpm.value);
    }
    if (gait.present) {
      map['gait'] = Variable<String>(gait.value);
    }
    if (gaitSource.present) {
      map['gait_source'] = Variable<String>(gaitSource.value);
    }
    if (noiseDb.present) {
      map['noise_db'] = Variable<double>(noiseDb.value);
    }
    if (pressureHpa.present) {
      map['pressure_hpa'] = Variable<double>(pressureHpa.value);
    }
    if (temperatureC.present) {
      map['temperature_c'] = Variable<double>(temperatureC.value);
    }
    if (temperatureSource.present) {
      map['temperature_source'] = Variable<String>(temperatureSource.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SensorSamplesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('accelMean: $accelMean, ')
          ..write('accelPeak: $accelPeak, ')
          ..write('stepCount: $stepCount, ')
          ..write('cadenceSpm: $cadenceSpm, ')
          ..write('gait: $gait, ')
          ..write('gaitSource: $gaitSource, ')
          ..write('noiseDb: $noiseDb, ')
          ..write('pressureHpa: $pressureHpa, ')
          ..write('temperatureC: $temperatureC, ')
          ..write('temperatureSource: $temperatureSource')
          ..write(')'))
        .toString();
  }
}

class $GaitSegmentsTable extends GaitSegments
    with TableInfo<$GaitSegmentsTable, GaitSegmentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GaitSegmentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gaitMeta = const VerificationMeta('gait');
  @override
  late final GeneratedColumn<String> gait = GeneratedColumn<String>(
    'gait',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gaitSourceMeta = const VerificationMeta(
    'gaitSource',
  );
  @override
  late final GeneratedColumn<String> gaitSource = GeneratedColumn<String>(
    'gait_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('auto'),
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    startTime,
    endTime,
    gait,
    gaitSource,
    distanceM,
    caloriesKcal,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gait_segments';
  @override
  VerificationContext validateIntegrity(
    Insertable<GaitSegmentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_endTimeMeta);
    }
    if (data.containsKey('gait')) {
      context.handle(
        _gaitMeta,
        gait.isAcceptableOrUnknown(data['gait']!, _gaitMeta),
      );
    } else if (isInserting) {
      context.missing(_gaitMeta);
    }
    if (data.containsKey('gait_source')) {
      context.handle(
        _gaitSourceMeta,
        gaitSource.isAcceptableOrUnknown(data['gait_source']!, _gaitSourceMeta),
      );
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GaitSegmentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GaitSegmentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      )!,
      gait: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gait'],
      )!,
      gaitSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gait_source'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      )!,
    );
  }

  @override
  $GaitSegmentsTable createAlias(String alias) {
    return $GaitSegmentsTable(attachedDatabase, alias);
  }
}

class GaitSegmentRow extends DataClass implements Insertable<GaitSegmentRow> {
  final int id;
  final int sessionId;
  final DateTime startTime;
  final DateTime endTime;
  final String gait;
  final String gaitSource;
  final double distanceM;
  final double caloriesKcal;
  const GaitSegmentRow({
    required this.id,
    required this.sessionId,
    required this.startTime,
    required this.endTime,
    required this.gait,
    required this.gaitSource,
    required this.distanceM,
    required this.caloriesKcal,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['start_time'] = Variable<DateTime>(startTime);
    map['end_time'] = Variable<DateTime>(endTime);
    map['gait'] = Variable<String>(gait);
    map['gait_source'] = Variable<String>(gaitSource);
    map['distance_m'] = Variable<double>(distanceM);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    return map;
  }

  GaitSegmentsCompanion toCompanion(bool nullToAbsent) {
    return GaitSegmentsCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      startTime: Value(startTime),
      endTime: Value(endTime),
      gait: Value(gait),
      gaitSource: Value(gaitSource),
      distanceM: Value(distanceM),
      caloriesKcal: Value(caloriesKcal),
    );
  }

  factory GaitSegmentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GaitSegmentRow(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime>(json['endTime']),
      gait: serializer.fromJson<String>(json['gait']),
      gaitSource: serializer.fromJson<String>(json['gaitSource']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime>(endTime),
      'gait': serializer.toJson<String>(gait),
      'gaitSource': serializer.toJson<String>(gaitSource),
      'distanceM': serializer.toJson<double>(distanceM),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
    };
  }

  GaitSegmentRow copyWith({
    int? id,
    int? sessionId,
    DateTime? startTime,
    DateTime? endTime,
    String? gait,
    String? gaitSource,
    double? distanceM,
    double? caloriesKcal,
  }) => GaitSegmentRow(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    startTime: startTime ?? this.startTime,
    endTime: endTime ?? this.endTime,
    gait: gait ?? this.gait,
    gaitSource: gaitSource ?? this.gaitSource,
    distanceM: distanceM ?? this.distanceM,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
  );
  GaitSegmentRow copyWithCompanion(GaitSegmentsCompanion data) {
    return GaitSegmentRow(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      gait: data.gait.present ? data.gait.value : this.gait,
      gaitSource: data.gaitSource.present
          ? data.gaitSource.value
          : this.gaitSource,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GaitSegmentRow(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('gait: $gait, ')
          ..write('gaitSource: $gaitSource, ')
          ..write('distanceM: $distanceM, ')
          ..write('caloriesKcal: $caloriesKcal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    startTime,
    endTime,
    gait,
    gaitSource,
    distanceM,
    caloriesKcal,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GaitSegmentRow &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.gait == this.gait &&
          other.gaitSource == this.gaitSource &&
          other.distanceM == this.distanceM &&
          other.caloriesKcal == this.caloriesKcal);
}

class GaitSegmentsCompanion extends UpdateCompanion<GaitSegmentRow> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<DateTime> startTime;
  final Value<DateTime> endTime;
  final Value<String> gait;
  final Value<String> gaitSource;
  final Value<double> distanceM;
  final Value<double> caloriesKcal;
  const GaitSegmentsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.gait = const Value.absent(),
    this.gaitSource = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
  });
  GaitSegmentsCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required DateTime startTime,
    required DateTime endTime,
    required String gait,
    this.gaitSource = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
  }) : sessionId = Value(sessionId),
       startTime = Value(startTime),
       endTime = Value(endTime),
       gait = Value(gait);
  static Insertable<GaitSegmentRow> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<String>? gait,
    Expression<String>? gaitSource,
    Expression<double>? distanceM,
    Expression<double>? caloriesKcal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (gait != null) 'gait': gait,
      if (gaitSource != null) 'gait_source': gaitSource,
      if (distanceM != null) 'distance_m': distanceM,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
    });
  }

  GaitSegmentsCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<DateTime>? startTime,
    Value<DateTime>? endTime,
    Value<String>? gait,
    Value<String>? gaitSource,
    Value<double>? distanceM,
    Value<double>? caloriesKcal,
  }) {
    return GaitSegmentsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      gait: gait ?? this.gait,
      gaitSource: gaitSource ?? this.gaitSource,
      distanceM: distanceM ?? this.distanceM,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (gait.present) {
      map['gait'] = Variable<String>(gait.value);
    }
    if (gaitSource.present) {
      map['gait_source'] = Variable<String>(gaitSource.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GaitSegmentsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('gait: $gait, ')
          ..write('gaitSource: $gaitSource, ')
          ..write('distanceM: $distanceM, ')
          ..write('caloriesKcal: $caloriesKcal')
          ..write(')'))
        .toString();
  }
}

class $DailyStatsTable extends DailyStats
    with TableInfo<$DailyStatsTable, DailyStatRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyStatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<String> date = GeneratedColumn<String>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _distanceMMeta = const VerificationMeta(
    'distanceM',
  );
  @override
  late final GeneratedColumn<double> distanceM = GeneratedColumn<double>(
    'distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _walkDistanceMMeta = const VerificationMeta(
    'walkDistanceM',
  );
  @override
  late final GeneratedColumn<double> walkDistanceM = GeneratedColumn<double>(
    'walk_distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runDistanceMMeta = const VerificationMeta(
    'runDistanceM',
  );
  @override
  late final GeneratedColumn<double> runDistanceM = GeneratedColumn<double>(
    'run_distance_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _durationSMeta = const VerificationMeta(
    'durationS',
  );
  @override
  late final GeneratedColumn<int> durationS = GeneratedColumn<int>(
    'duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _walkDurationSMeta = const VerificationMeta(
    'walkDurationS',
  );
  @override
  late final GeneratedColumn<int> walkDurationS = GeneratedColumn<int>(
    'walk_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _runDurationSMeta = const VerificationMeta(
    'runDurationS',
  );
  @override
  late final GeneratedColumn<int> runDurationS = GeneratedColumn<int>(
    'run_duration_s',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _caloriesKcalMeta = const VerificationMeta(
    'caloriesKcal',
  );
  @override
  late final GeneratedColumn<double> caloriesKcal = GeneratedColumn<double>(
    'calories_kcal',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sessionCountMeta = const VerificationMeta(
    'sessionCount',
  );
  @override
  late final GeneratedColumn<int> sessionCount = GeneratedColumn<int>(
    'session_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _elevationGainMMeta = const VerificationMeta(
    'elevationGainM',
  );
  @override
  late final GeneratedColumn<double> elevationGainM = GeneratedColumn<double>(
    'elevation_gain_m',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxSessionDistanceMMeta =
      const VerificationMeta('maxSessionDistanceM');
  @override
  late final GeneratedColumn<double> maxSessionDistanceM =
      GeneratedColumn<double>(
        'max_session_distance_m',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    date,
    distanceM,
    walkDistanceM,
    runDistanceM,
    durationS,
    walkDurationS,
    runDurationS,
    caloriesKcal,
    sessionCount,
    elevationGainM,
    maxSessionDistanceM,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_stats';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyStatRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('distance_m')) {
      context.handle(
        _distanceMMeta,
        distanceM.isAcceptableOrUnknown(data['distance_m']!, _distanceMMeta),
      );
    }
    if (data.containsKey('walk_distance_m')) {
      context.handle(
        _walkDistanceMMeta,
        walkDistanceM.isAcceptableOrUnknown(
          data['walk_distance_m']!,
          _walkDistanceMMeta,
        ),
      );
    }
    if (data.containsKey('run_distance_m')) {
      context.handle(
        _runDistanceMMeta,
        runDistanceM.isAcceptableOrUnknown(
          data['run_distance_m']!,
          _runDistanceMMeta,
        ),
      );
    }
    if (data.containsKey('duration_s')) {
      context.handle(
        _durationSMeta,
        durationS.isAcceptableOrUnknown(data['duration_s']!, _durationSMeta),
      );
    }
    if (data.containsKey('walk_duration_s')) {
      context.handle(
        _walkDurationSMeta,
        walkDurationS.isAcceptableOrUnknown(
          data['walk_duration_s']!,
          _walkDurationSMeta,
        ),
      );
    }
    if (data.containsKey('run_duration_s')) {
      context.handle(
        _runDurationSMeta,
        runDurationS.isAcceptableOrUnknown(
          data['run_duration_s']!,
          _runDurationSMeta,
        ),
      );
    }
    if (data.containsKey('calories_kcal')) {
      context.handle(
        _caloriesKcalMeta,
        caloriesKcal.isAcceptableOrUnknown(
          data['calories_kcal']!,
          _caloriesKcalMeta,
        ),
      );
    }
    if (data.containsKey('session_count')) {
      context.handle(
        _sessionCountMeta,
        sessionCount.isAcceptableOrUnknown(
          data['session_count']!,
          _sessionCountMeta,
        ),
      );
    }
    if (data.containsKey('elevation_gain_m')) {
      context.handle(
        _elevationGainMMeta,
        elevationGainM.isAcceptableOrUnknown(
          data['elevation_gain_m']!,
          _elevationGainMMeta,
        ),
      );
    }
    if (data.containsKey('max_session_distance_m')) {
      context.handle(
        _maxSessionDistanceMMeta,
        maxSessionDistanceM.isAcceptableOrUnknown(
          data['max_session_distance_m']!,
          _maxSessionDistanceMMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {date};
  @override
  DailyStatRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyStatRow(
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date'],
      )!,
      distanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}distance_m'],
      )!,
      walkDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}walk_distance_m'],
      )!,
      runDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}run_distance_m'],
      )!,
      durationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_s'],
      )!,
      walkDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}walk_duration_s'],
      )!,
      runDurationS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}run_duration_s'],
      )!,
      caloriesKcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories_kcal'],
      )!,
      sessionCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_count'],
      )!,
      elevationGainM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}elevation_gain_m'],
      )!,
      maxSessionDistanceM: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}max_session_distance_m'],
      )!,
    );
  }

  @override
  $DailyStatsTable createAlias(String alias) {
    return $DailyStatsTable(attachedDatabase, alias);
  }
}

class DailyStatRow extends DataClass implements Insertable<DailyStatRow> {
  final String date;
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
  const DailyStatRow({
    required this.date,
    required this.distanceM,
    required this.walkDistanceM,
    required this.runDistanceM,
    required this.durationS,
    required this.walkDurationS,
    required this.runDurationS,
    required this.caloriesKcal,
    required this.sessionCount,
    required this.elevationGainM,
    required this.maxSessionDistanceM,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date'] = Variable<String>(date);
    map['distance_m'] = Variable<double>(distanceM);
    map['walk_distance_m'] = Variable<double>(walkDistanceM);
    map['run_distance_m'] = Variable<double>(runDistanceM);
    map['duration_s'] = Variable<int>(durationS);
    map['walk_duration_s'] = Variable<int>(walkDurationS);
    map['run_duration_s'] = Variable<int>(runDurationS);
    map['calories_kcal'] = Variable<double>(caloriesKcal);
    map['session_count'] = Variable<int>(sessionCount);
    map['elevation_gain_m'] = Variable<double>(elevationGainM);
    map['max_session_distance_m'] = Variable<double>(maxSessionDistanceM);
    return map;
  }

  DailyStatsCompanion toCompanion(bool nullToAbsent) {
    return DailyStatsCompanion(
      date: Value(date),
      distanceM: Value(distanceM),
      walkDistanceM: Value(walkDistanceM),
      runDistanceM: Value(runDistanceM),
      durationS: Value(durationS),
      walkDurationS: Value(walkDurationS),
      runDurationS: Value(runDurationS),
      caloriesKcal: Value(caloriesKcal),
      sessionCount: Value(sessionCount),
      elevationGainM: Value(elevationGainM),
      maxSessionDistanceM: Value(maxSessionDistanceM),
    );
  }

  factory DailyStatRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyStatRow(
      date: serializer.fromJson<String>(json['date']),
      distanceM: serializer.fromJson<double>(json['distanceM']),
      walkDistanceM: serializer.fromJson<double>(json['walkDistanceM']),
      runDistanceM: serializer.fromJson<double>(json['runDistanceM']),
      durationS: serializer.fromJson<int>(json['durationS']),
      walkDurationS: serializer.fromJson<int>(json['walkDurationS']),
      runDurationS: serializer.fromJson<int>(json['runDurationS']),
      caloriesKcal: serializer.fromJson<double>(json['caloriesKcal']),
      sessionCount: serializer.fromJson<int>(json['sessionCount']),
      elevationGainM: serializer.fromJson<double>(json['elevationGainM']),
      maxSessionDistanceM: serializer.fromJson<double>(
        json['maxSessionDistanceM'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'date': serializer.toJson<String>(date),
      'distanceM': serializer.toJson<double>(distanceM),
      'walkDistanceM': serializer.toJson<double>(walkDistanceM),
      'runDistanceM': serializer.toJson<double>(runDistanceM),
      'durationS': serializer.toJson<int>(durationS),
      'walkDurationS': serializer.toJson<int>(walkDurationS),
      'runDurationS': serializer.toJson<int>(runDurationS),
      'caloriesKcal': serializer.toJson<double>(caloriesKcal),
      'sessionCount': serializer.toJson<int>(sessionCount),
      'elevationGainM': serializer.toJson<double>(elevationGainM),
      'maxSessionDistanceM': serializer.toJson<double>(maxSessionDistanceM),
    };
  }

  DailyStatRow copyWith({
    String? date,
    double? distanceM,
    double? walkDistanceM,
    double? runDistanceM,
    int? durationS,
    int? walkDurationS,
    int? runDurationS,
    double? caloriesKcal,
    int? sessionCount,
    double? elevationGainM,
    double? maxSessionDistanceM,
  }) => DailyStatRow(
    date: date ?? this.date,
    distanceM: distanceM ?? this.distanceM,
    walkDistanceM: walkDistanceM ?? this.walkDistanceM,
    runDistanceM: runDistanceM ?? this.runDistanceM,
    durationS: durationS ?? this.durationS,
    walkDurationS: walkDurationS ?? this.walkDurationS,
    runDurationS: runDurationS ?? this.runDurationS,
    caloriesKcal: caloriesKcal ?? this.caloriesKcal,
    sessionCount: sessionCount ?? this.sessionCount,
    elevationGainM: elevationGainM ?? this.elevationGainM,
    maxSessionDistanceM: maxSessionDistanceM ?? this.maxSessionDistanceM,
  );
  DailyStatRow copyWithCompanion(DailyStatsCompanion data) {
    return DailyStatRow(
      date: data.date.present ? data.date.value : this.date,
      distanceM: data.distanceM.present ? data.distanceM.value : this.distanceM,
      walkDistanceM: data.walkDistanceM.present
          ? data.walkDistanceM.value
          : this.walkDistanceM,
      runDistanceM: data.runDistanceM.present
          ? data.runDistanceM.value
          : this.runDistanceM,
      durationS: data.durationS.present ? data.durationS.value : this.durationS,
      walkDurationS: data.walkDurationS.present
          ? data.walkDurationS.value
          : this.walkDurationS,
      runDurationS: data.runDurationS.present
          ? data.runDurationS.value
          : this.runDurationS,
      caloriesKcal: data.caloriesKcal.present
          ? data.caloriesKcal.value
          : this.caloriesKcal,
      sessionCount: data.sessionCount.present
          ? data.sessionCount.value
          : this.sessionCount,
      elevationGainM: data.elevationGainM.present
          ? data.elevationGainM.value
          : this.elevationGainM,
      maxSessionDistanceM: data.maxSessionDistanceM.present
          ? data.maxSessionDistanceM.value
          : this.maxSessionDistanceM,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatRow(')
          ..write('date: $date, ')
          ..write('distanceM: $distanceM, ')
          ..write('walkDistanceM: $walkDistanceM, ')
          ..write('runDistanceM: $runDistanceM, ')
          ..write('durationS: $durationS, ')
          ..write('walkDurationS: $walkDurationS, ')
          ..write('runDurationS: $runDurationS, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('sessionCount: $sessionCount, ')
          ..write('elevationGainM: $elevationGainM, ')
          ..write('maxSessionDistanceM: $maxSessionDistanceM')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    date,
    distanceM,
    walkDistanceM,
    runDistanceM,
    durationS,
    walkDurationS,
    runDurationS,
    caloriesKcal,
    sessionCount,
    elevationGainM,
    maxSessionDistanceM,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyStatRow &&
          other.date == this.date &&
          other.distanceM == this.distanceM &&
          other.walkDistanceM == this.walkDistanceM &&
          other.runDistanceM == this.runDistanceM &&
          other.durationS == this.durationS &&
          other.walkDurationS == this.walkDurationS &&
          other.runDurationS == this.runDurationS &&
          other.caloriesKcal == this.caloriesKcal &&
          other.sessionCount == this.sessionCount &&
          other.elevationGainM == this.elevationGainM &&
          other.maxSessionDistanceM == this.maxSessionDistanceM);
}

class DailyStatsCompanion extends UpdateCompanion<DailyStatRow> {
  final Value<String> date;
  final Value<double> distanceM;
  final Value<double> walkDistanceM;
  final Value<double> runDistanceM;
  final Value<int> durationS;
  final Value<int> walkDurationS;
  final Value<int> runDurationS;
  final Value<double> caloriesKcal;
  final Value<int> sessionCount;
  final Value<double> elevationGainM;
  final Value<double> maxSessionDistanceM;
  final Value<int> rowid;
  const DailyStatsCompanion({
    this.date = const Value.absent(),
    this.distanceM = const Value.absent(),
    this.walkDistanceM = const Value.absent(),
    this.runDistanceM = const Value.absent(),
    this.durationS = const Value.absent(),
    this.walkDurationS = const Value.absent(),
    this.runDurationS = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.sessionCount = const Value.absent(),
    this.elevationGainM = const Value.absent(),
    this.maxSessionDistanceM = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyStatsCompanion.insert({
    required String date,
    this.distanceM = const Value.absent(),
    this.walkDistanceM = const Value.absent(),
    this.runDistanceM = const Value.absent(),
    this.durationS = const Value.absent(),
    this.walkDurationS = const Value.absent(),
    this.runDurationS = const Value.absent(),
    this.caloriesKcal = const Value.absent(),
    this.sessionCount = const Value.absent(),
    this.elevationGainM = const Value.absent(),
    this.maxSessionDistanceM = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : date = Value(date);
  static Insertable<DailyStatRow> custom({
    Expression<String>? date,
    Expression<double>? distanceM,
    Expression<double>? walkDistanceM,
    Expression<double>? runDistanceM,
    Expression<int>? durationS,
    Expression<int>? walkDurationS,
    Expression<int>? runDurationS,
    Expression<double>? caloriesKcal,
    Expression<int>? sessionCount,
    Expression<double>? elevationGainM,
    Expression<double>? maxSessionDistanceM,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (date != null) 'date': date,
      if (distanceM != null) 'distance_m': distanceM,
      if (walkDistanceM != null) 'walk_distance_m': walkDistanceM,
      if (runDistanceM != null) 'run_distance_m': runDistanceM,
      if (durationS != null) 'duration_s': durationS,
      if (walkDurationS != null) 'walk_duration_s': walkDurationS,
      if (runDurationS != null) 'run_duration_s': runDurationS,
      if (caloriesKcal != null) 'calories_kcal': caloriesKcal,
      if (sessionCount != null) 'session_count': sessionCount,
      if (elevationGainM != null) 'elevation_gain_m': elevationGainM,
      if (maxSessionDistanceM != null)
        'max_session_distance_m': maxSessionDistanceM,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyStatsCompanion copyWith({
    Value<String>? date,
    Value<double>? distanceM,
    Value<double>? walkDistanceM,
    Value<double>? runDistanceM,
    Value<int>? durationS,
    Value<int>? walkDurationS,
    Value<int>? runDurationS,
    Value<double>? caloriesKcal,
    Value<int>? sessionCount,
    Value<double>? elevationGainM,
    Value<double>? maxSessionDistanceM,
    Value<int>? rowid,
  }) {
    return DailyStatsCompanion(
      date: date ?? this.date,
      distanceM: distanceM ?? this.distanceM,
      walkDistanceM: walkDistanceM ?? this.walkDistanceM,
      runDistanceM: runDistanceM ?? this.runDistanceM,
      durationS: durationS ?? this.durationS,
      walkDurationS: walkDurationS ?? this.walkDurationS,
      runDurationS: runDurationS ?? this.runDurationS,
      caloriesKcal: caloriesKcal ?? this.caloriesKcal,
      sessionCount: sessionCount ?? this.sessionCount,
      elevationGainM: elevationGainM ?? this.elevationGainM,
      maxSessionDistanceM: maxSessionDistanceM ?? this.maxSessionDistanceM,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (date.present) {
      map['date'] = Variable<String>(date.value);
    }
    if (distanceM.present) {
      map['distance_m'] = Variable<double>(distanceM.value);
    }
    if (walkDistanceM.present) {
      map['walk_distance_m'] = Variable<double>(walkDistanceM.value);
    }
    if (runDistanceM.present) {
      map['run_distance_m'] = Variable<double>(runDistanceM.value);
    }
    if (durationS.present) {
      map['duration_s'] = Variable<int>(durationS.value);
    }
    if (walkDurationS.present) {
      map['walk_duration_s'] = Variable<int>(walkDurationS.value);
    }
    if (runDurationS.present) {
      map['run_duration_s'] = Variable<int>(runDurationS.value);
    }
    if (caloriesKcal.present) {
      map['calories_kcal'] = Variable<double>(caloriesKcal.value);
    }
    if (sessionCount.present) {
      map['session_count'] = Variable<int>(sessionCount.value);
    }
    if (elevationGainM.present) {
      map['elevation_gain_m'] = Variable<double>(elevationGainM.value);
    }
    if (maxSessionDistanceM.present) {
      map['max_session_distance_m'] = Variable<double>(
        maxSessionDistanceM.value,
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyStatsCompanion(')
          ..write('date: $date, ')
          ..write('distanceM: $distanceM, ')
          ..write('walkDistanceM: $walkDistanceM, ')
          ..write('runDistanceM: $runDistanceM, ')
          ..write('durationS: $durationS, ')
          ..write('walkDurationS: $walkDurationS, ')
          ..write('runDurationS: $runDurationS, ')
          ..write('caloriesKcal: $caloriesKcal, ')
          ..write('sessionCount: $sessionCount, ')
          ..write('elevationGainM: $elevationGainM, ')
          ..write('maxSessionDistanceM: $maxSessionDistanceM, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfileRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitSystemMeta = const VerificationMeta(
    'unitSystem',
  );
  @override
  late final GeneratedColumn<String> unitSystem = GeneratedColumn<String>(
    'unit_system',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('metric'),
  );
  static const VerificationMeta _noiseEnabledMeta = const VerificationMeta(
    'noiseEnabled',
  );
  @override
  late final GeneratedColumn<bool> noiseEnabled = GeneratedColumn<bool>(
    'noise_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("noise_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _temperatureEnabledMeta =
      const VerificationMeta('temperatureEnabled');
  @override
  late final GeneratedColumn<bool> temperatureEnabled = GeneratedColumn<bool>(
    'temperature_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("temperature_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _autoGaitEnabledMeta = const VerificationMeta(
    'autoGaitEnabled',
  );
  @override
  late final GeneratedColumn<bool> autoGaitEnabled = GeneratedColumn<bool>(
    'auto_gait_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_gait_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _splitAtMidnightMeta = const VerificationMeta(
    'splitAtMidnight',
  );
  @override
  late final GeneratedColumn<bool> splitAtMidnight = GeneratedColumn<bool>(
    'split_at_midnight',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("split_at_midnight" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    weightKg,
    heightCm,
    age,
    sex,
    unitSystem,
    noiseEnabled,
    temperatureEnabled,
    autoGaitEnabled,
    splitAtMidnight,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('unit_system')) {
      context.handle(
        _unitSystemMeta,
        unitSystem.isAcceptableOrUnknown(data['unit_system']!, _unitSystemMeta),
      );
    }
    if (data.containsKey('noise_enabled')) {
      context.handle(
        _noiseEnabledMeta,
        noiseEnabled.isAcceptableOrUnknown(
          data['noise_enabled']!,
          _noiseEnabledMeta,
        ),
      );
    }
    if (data.containsKey('temperature_enabled')) {
      context.handle(
        _temperatureEnabledMeta,
        temperatureEnabled.isAcceptableOrUnknown(
          data['temperature_enabled']!,
          _temperatureEnabledMeta,
        ),
      );
    }
    if (data.containsKey('auto_gait_enabled')) {
      context.handle(
        _autoGaitEnabledMeta,
        autoGaitEnabled.isAcceptableOrUnknown(
          data['auto_gait_enabled']!,
          _autoGaitEnabledMeta,
        ),
      );
    }
    if (data.containsKey('split_at_midnight')) {
      context.handle(
        _splitAtMidnightMeta,
        splitAtMidnight.isAcceptableOrUnknown(
          data['split_at_midnight']!,
          _splitAtMidnightMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserProfileRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      ),
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      ),
      unitSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_system'],
      )!,
      noiseEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}noise_enabled'],
      )!,
      temperatureEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}temperature_enabled'],
      )!,
      autoGaitEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_gait_enabled'],
      )!,
      splitAtMidnight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}split_at_midnight'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfileRow extends DataClass implements Insertable<UserProfileRow> {
  final int id;
  final double weightKg;
  final double? heightCm;
  final int? age;
  final String? sex;
  final String unitSystem;
  final bool noiseEnabled;
  final bool temperatureEnabled;
  final bool autoGaitEnabled;
  final bool splitAtMidnight;
  const UserProfileRow({
    required this.id,
    required this.weightKg,
    this.heightCm,
    this.age,
    this.sex,
    required this.unitSystem,
    required this.noiseEnabled,
    required this.temperatureEnabled,
    required this.autoGaitEnabled,
    required this.splitAtMidnight,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    if (!nullToAbsent || age != null) {
      map['age'] = Variable<int>(age);
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>(sex);
    }
    map['unit_system'] = Variable<String>(unitSystem);
    map['noise_enabled'] = Variable<bool>(noiseEnabled);
    map['temperature_enabled'] = Variable<bool>(temperatureEnabled);
    map['auto_gait_enabled'] = Variable<bool>(autoGaitEnabled);
    map['split_at_midnight'] = Variable<bool>(splitAtMidnight);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      id: Value(id),
      weightKg: Value(weightKg),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      age: age == null && nullToAbsent ? const Value.absent() : Value(age),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      unitSystem: Value(unitSystem),
      noiseEnabled: Value(noiseEnabled),
      temperatureEnabled: Value(temperatureEnabled),
      autoGaitEnabled: Value(autoGaitEnabled),
      splitAtMidnight: Value(splitAtMidnight),
    );
  }

  factory UserProfileRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRow(
      id: serializer.fromJson<int>(json['id']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      age: serializer.fromJson<int?>(json['age']),
      sex: serializer.fromJson<String?>(json['sex']),
      unitSystem: serializer.fromJson<String>(json['unitSystem']),
      noiseEnabled: serializer.fromJson<bool>(json['noiseEnabled']),
      temperatureEnabled: serializer.fromJson<bool>(json['temperatureEnabled']),
      autoGaitEnabled: serializer.fromJson<bool>(json['autoGaitEnabled']),
      splitAtMidnight: serializer.fromJson<bool>(json['splitAtMidnight']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'weightKg': serializer.toJson<double>(weightKg),
      'heightCm': serializer.toJson<double?>(heightCm),
      'age': serializer.toJson<int?>(age),
      'sex': serializer.toJson<String?>(sex),
      'unitSystem': serializer.toJson<String>(unitSystem),
      'noiseEnabled': serializer.toJson<bool>(noiseEnabled),
      'temperatureEnabled': serializer.toJson<bool>(temperatureEnabled),
      'autoGaitEnabled': serializer.toJson<bool>(autoGaitEnabled),
      'splitAtMidnight': serializer.toJson<bool>(splitAtMidnight),
    };
  }

  UserProfileRow copyWith({
    int? id,
    double? weightKg,
    Value<double?> heightCm = const Value.absent(),
    Value<int?> age = const Value.absent(),
    Value<String?> sex = const Value.absent(),
    String? unitSystem,
    bool? noiseEnabled,
    bool? temperatureEnabled,
    bool? autoGaitEnabled,
    bool? splitAtMidnight,
  }) => UserProfileRow(
    id: id ?? this.id,
    weightKg: weightKg ?? this.weightKg,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    age: age.present ? age.value : this.age,
    sex: sex.present ? sex.value : this.sex,
    unitSystem: unitSystem ?? this.unitSystem,
    noiseEnabled: noiseEnabled ?? this.noiseEnabled,
    temperatureEnabled: temperatureEnabled ?? this.temperatureEnabled,
    autoGaitEnabled: autoGaitEnabled ?? this.autoGaitEnabled,
    splitAtMidnight: splitAtMidnight ?? this.splitAtMidnight,
  );
  UserProfileRow copyWithCompanion(UserProfilesCompanion data) {
    return UserProfileRow(
      id: data.id.present ? data.id.value : this.id,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      age: data.age.present ? data.age.value : this.age,
      sex: data.sex.present ? data.sex.value : this.sex,
      unitSystem: data.unitSystem.present
          ? data.unitSystem.value
          : this.unitSystem,
      noiseEnabled: data.noiseEnabled.present
          ? data.noiseEnabled.value
          : this.noiseEnabled,
      temperatureEnabled: data.temperatureEnabled.present
          ? data.temperatureEnabled.value
          : this.temperatureEnabled,
      autoGaitEnabled: data.autoGaitEnabled.present
          ? data.autoGaitEnabled.value
          : this.autoGaitEnabled,
      splitAtMidnight: data.splitAtMidnight.present
          ? data.splitAtMidnight.value
          : this.splitAtMidnight,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRow(')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('heightCm: $heightCm, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('noiseEnabled: $noiseEnabled, ')
          ..write('temperatureEnabled: $temperatureEnabled, ')
          ..write('autoGaitEnabled: $autoGaitEnabled, ')
          ..write('splitAtMidnight: $splitAtMidnight')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    weightKg,
    heightCm,
    age,
    sex,
    unitSystem,
    noiseEnabled,
    temperatureEnabled,
    autoGaitEnabled,
    splitAtMidnight,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRow &&
          other.id == this.id &&
          other.weightKg == this.weightKg &&
          other.heightCm == this.heightCm &&
          other.age == this.age &&
          other.sex == this.sex &&
          other.unitSystem == this.unitSystem &&
          other.noiseEnabled == this.noiseEnabled &&
          other.temperatureEnabled == this.temperatureEnabled &&
          other.autoGaitEnabled == this.autoGaitEnabled &&
          other.splitAtMidnight == this.splitAtMidnight);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfileRow> {
  final Value<int> id;
  final Value<double> weightKg;
  final Value<double?> heightCm;
  final Value<int?> age;
  final Value<String?> sex;
  final Value<String> unitSystem;
  final Value<bool> noiseEnabled;
  final Value<bool> temperatureEnabled;
  final Value<bool> autoGaitEnabled;
  final Value<bool> splitAtMidnight;
  const UserProfilesCompanion({
    this.id = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.noiseEnabled = const Value.absent(),
    this.temperatureEnabled = const Value.absent(),
    this.autoGaitEnabled = const Value.absent(),
    this.splitAtMidnight = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    this.id = const Value.absent(),
    required double weightKg,
    this.heightCm = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.noiseEnabled = const Value.absent(),
    this.temperatureEnabled = const Value.absent(),
    this.autoGaitEnabled = const Value.absent(),
    this.splitAtMidnight = const Value.absent(),
  }) : weightKg = Value(weightKg);
  static Insertable<UserProfileRow> custom({
    Expression<int>? id,
    Expression<double>? weightKg,
    Expression<double>? heightCm,
    Expression<int>? age,
    Expression<String>? sex,
    Expression<String>? unitSystem,
    Expression<bool>? noiseEnabled,
    Expression<bool>? temperatureEnabled,
    Expression<bool>? autoGaitEnabled,
    Expression<bool>? splitAtMidnight,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (weightKg != null) 'weight_kg': weightKg,
      if (heightCm != null) 'height_cm': heightCm,
      if (age != null) 'age': age,
      if (sex != null) 'sex': sex,
      if (unitSystem != null) 'unit_system': unitSystem,
      if (noiseEnabled != null) 'noise_enabled': noiseEnabled,
      if (temperatureEnabled != null) 'temperature_enabled': temperatureEnabled,
      if (autoGaitEnabled != null) 'auto_gait_enabled': autoGaitEnabled,
      if (splitAtMidnight != null) 'split_at_midnight': splitAtMidnight,
    });
  }

  UserProfilesCompanion copyWith({
    Value<int>? id,
    Value<double>? weightKg,
    Value<double?>? heightCm,
    Value<int?>? age,
    Value<String?>? sex,
    Value<String>? unitSystem,
    Value<bool>? noiseEnabled,
    Value<bool>? temperatureEnabled,
    Value<bool>? autoGaitEnabled,
    Value<bool>? splitAtMidnight,
  }) {
    return UserProfilesCompanion(
      id: id ?? this.id,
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

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (unitSystem.present) {
      map['unit_system'] = Variable<String>(unitSystem.value);
    }
    if (noiseEnabled.present) {
      map['noise_enabled'] = Variable<bool>(noiseEnabled.value);
    }
    if (temperatureEnabled.present) {
      map['temperature_enabled'] = Variable<bool>(temperatureEnabled.value);
    }
    if (autoGaitEnabled.present) {
      map['auto_gait_enabled'] = Variable<bool>(autoGaitEnabled.value);
    }
    if (splitAtMidnight.present) {
      map['split_at_midnight'] = Variable<bool>(splitAtMidnight.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('id: $id, ')
          ..write('weightKg: $weightKg, ')
          ..write('heightCm: $heightCm, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('noiseEnabled: $noiseEnabled, ')
          ..write('temperatureEnabled: $temperatureEnabled, ')
          ..write('autoGaitEnabled: $autoGaitEnabled, ')
          ..write('splitAtMidnight: $splitAtMidnight')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $TrackPointsTable trackPoints = $TrackPointsTable(this);
  late final $SensorSamplesTable sensorSamples = $SensorSamplesTable(this);
  late final $GaitSegmentsTable gaitSegments = $GaitSegmentsTable(this);
  late final $DailyStatsTable dailyStats = $DailyStatsTable(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final Index idxTrackSessionTime = Index(
    'idx_track_session_time',
    'CREATE INDEX idx_track_session_time ON track_points (session_id, timestamp)',
  );
  late final Index idxSampleSessionTime = Index(
    'idx_sample_session_time',
    'CREATE INDEX idx_sample_session_time ON sensor_samples (session_id, timestamp)',
  );
  late final Index idxGaitSession = Index(
    'idx_gait_session',
    'CREATE INDEX idx_gait_session ON gait_segments (session_id, start_time)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sessions,
    trackPoints,
    sensorSamples,
    gaitSegments,
    dailyStats,
    userProfiles,
    idxTrackSessionTime,
    idxSampleSessionTime,
    idxGaitSession,
  ];
}

typedef $$SessionsTableCreateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> activityType,
  required DateTime startTime,
  Value<DateTime?> endTime,
  required String timezone,
  required String localDate,
  Value<String> status,
  Value<int> movingDurationS,
  Value<int> totalDurationS,
  Value<double> distanceM,
  Value<double> avgSpeedMps,
  Value<double> maxSpeedMps,
  Value<double> elevationGainM,
  Value<double> elevationLossM,
  Value<double> caloriesKcal,
  Value<double?> avgNoiseDb,
  Value<double?> avgTemperatureC,
  required double userWeightKg,
  Value<int> walkDurationS,
  Value<int> runDurationS,
  Value<double> walkDistanceM,
  Value<double> runDistanceM,
  Value<String?> userId,
  Value<String> syncStatus,
});
typedef $$SessionsTableUpdateCompanionBuilder = SessionsCompanion Function({
  Value<int> id,
  Value<String> activityType,
  Value<DateTime> startTime,
  Value<DateTime?> endTime,
  Value<String> timezone,
  Value<String> localDate,
  Value<String> status,
  Value<int> movingDurationS,
  Value<int> totalDurationS,
  Value<double> distanceM,
  Value<double> avgSpeedMps,
  Value<double> maxSpeedMps,
  Value<double> elevationGainM,
  Value<double> elevationLossM,
  Value<double> caloriesKcal,
  Value<double?> avgNoiseDb,
  Value<double?> avgTemperatureC,
  Value<double> userWeightKg,
  Value<int> walkDurationS,
  Value<int> runDurationS,
  Value<double> walkDistanceM,
  Value<double> runDistanceM,
  Value<String?> userId,
  Value<String> syncStatus,
});

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get movingDurationS => $composableBuilder(
    column: $table.movingDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalDurationS => $composableBuilder(
    column: $table.totalDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgSpeedMps => $composableBuilder(
    column: $table.avgSpeedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSpeedMps => $composableBuilder(
    column: $table.maxSpeedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationLossM => $composableBuilder(
    column: $table.elevationLossM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgNoiseDb => $composableBuilder(
    column: $table.avgNoiseDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get avgTemperatureC => $composableBuilder(
    column: $table.avgTemperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get userWeightKg => $composableBuilder(
    column: $table.userWeightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timezone => $composableBuilder(
    column: $table.timezone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get movingDurationS => $composableBuilder(
    column: $table.movingDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalDurationS => $composableBuilder(
    column: $table.totalDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgSpeedMps => $composableBuilder(
    column: $table.avgSpeedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSpeedMps => $composableBuilder(
    column: $table.maxSpeedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationLossM => $composableBuilder(
    column: $table.elevationLossM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgNoiseDb => $composableBuilder(
    column: $table.avgNoiseDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get avgTemperatureC => $composableBuilder(
    column: $table.avgTemperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get userWeightKg => $composableBuilder(
    column: $table.userWeightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get timezone =>
      $composableBuilder(column: $table.timezone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get movingDurationS => $composableBuilder(
    column: $table.movingDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalDurationS => $composableBuilder(
    column: $table.totalDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<double> get avgSpeedMps => $composableBuilder(
    column: $table.avgSpeedMps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSpeedMps => $composableBuilder(
    column: $table.maxSpeedMps,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationLossM => $composableBuilder(
    column: $table.elevationLossM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgNoiseDb => $composableBuilder(
    column: $table.avgNoiseDb,
    builder: (column) => column,
  );

  GeneratedColumn<double> get avgTemperatureC => $composableBuilder(
    column: $table.avgTemperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<double> get userWeightKg => $composableBuilder(
    column: $table.userWeightKg,
    builder: (column) => column,
  );

  GeneratedColumn<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          SessionRow,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (
            SessionRow,
            BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>,
          ),
          SessionRow,
          PrefetchHooks Function()
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityType = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<String> timezone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> movingDurationS = const Value.absent(),
                Value<int> totalDurationS = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> avgSpeedMps = const Value.absent(),
                Value<double> maxSpeedMps = const Value.absent(),
                Value<double> elevationGainM = const Value.absent(),
                Value<double> elevationLossM = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<double?> avgNoiseDb = const Value.absent(),
                Value<double?> avgTemperatureC = const Value.absent(),
                Value<double> userWeightKg = const Value.absent(),
                Value<int> walkDurationS = const Value.absent(),
                Value<int> runDurationS = const Value.absent(),
                Value<double> walkDistanceM = const Value.absent(),
                Value<double> runDistanceM = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                activityType: activityType,
                startTime: startTime,
                endTime: endTime,
                timezone: timezone,
                localDate: localDate,
                status: status,
                movingDurationS: movingDurationS,
                totalDurationS: totalDurationS,
                distanceM: distanceM,
                avgSpeedMps: avgSpeedMps,
                maxSpeedMps: maxSpeedMps,
                elevationGainM: elevationGainM,
                elevationLossM: elevationLossM,
                caloriesKcal: caloriesKcal,
                avgNoiseDb: avgNoiseDb,
                avgTemperatureC: avgTemperatureC,
                userWeightKg: userWeightKg,
                walkDurationS: walkDurationS,
                runDurationS: runDurationS,
                walkDistanceM: walkDistanceM,
                runDistanceM: runDistanceM,
                userId: userId,
                syncStatus: syncStatus,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> activityType = const Value.absent(),
                required DateTime startTime,
                Value<DateTime?> endTime = const Value.absent(),
                required String timezone,
                required String localDate,
                Value<String> status = const Value.absent(),
                Value<int> movingDurationS = const Value.absent(),
                Value<int> totalDurationS = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> avgSpeedMps = const Value.absent(),
                Value<double> maxSpeedMps = const Value.absent(),
                Value<double> elevationGainM = const Value.absent(),
                Value<double> elevationLossM = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<double?> avgNoiseDb = const Value.absent(),
                Value<double?> avgTemperatureC = const Value.absent(),
                required double userWeightKg,
                Value<int> walkDurationS = const Value.absent(),
                Value<int> runDurationS = const Value.absent(),
                Value<double> walkDistanceM = const Value.absent(),
                Value<double> runDistanceM = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                activityType: activityType,
                startTime: startTime,
                endTime: endTime,
                timezone: timezone,
                localDate: localDate,
                status: status,
                movingDurationS: movingDurationS,
                totalDurationS: totalDurationS,
                distanceM: distanceM,
                avgSpeedMps: avgSpeedMps,
                maxSpeedMps: maxSpeedMps,
                elevationGainM: elevationGainM,
                elevationLossM: elevationLossM,
                caloriesKcal: caloriesKcal,
                avgNoiseDb: avgNoiseDb,
                avgTemperatureC: avgTemperatureC,
                userWeightKg: userWeightKg,
                walkDurationS: walkDurationS,
                runDurationS: runDurationS,
                walkDistanceM: walkDistanceM,
                runDistanceM: runDistanceM,
                userId: userId,
                syncStatus: syncStatus,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      SessionRow,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (SessionRow, BaseReferences<_$AppDatabase, $SessionsTable, SessionRow>),
      SessionRow,
      PrefetchHooks Function()
    >;
typedef $$TrackPointsTableCreateCompanionBuilder =
    TrackPointsCompanion Function({
      Value<int> id,
      required int sessionId,
      required DateTime timestamp,
      required double latitude,
      required double longitude,
      Value<double?> altitudeM,
      Value<double?> horizontalAccuracyM,
      Value<double?> speedMps,
      Value<double?> bearing,
      Value<bool> isFiltered,
      Value<bool> segmentBreak,
    });
typedef $$TrackPointsTableUpdateCompanionBuilder =
    TrackPointsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<DateTime> timestamp,
      Value<double> latitude,
      Value<double> longitude,
      Value<double?> altitudeM,
      Value<double?> horizontalAccuracyM,
      Value<double?> speedMps,
      Value<double?> bearing,
      Value<bool> isFiltered,
      Value<bool> segmentBreak,
    });

class $$TrackPointsTableFilterComposer
    extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get horizontalAccuracyM => $composableBuilder(
    column: $table.horizontalAccuracyM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get segmentBreak => $composableBuilder(
    column: $table.segmentBreak,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TrackPointsTableOrderingComposer
    extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get altitudeM => $composableBuilder(
    column: $table.altitudeM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get horizontalAccuracyM => $composableBuilder(
    column: $table.horizontalAccuracyM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speedMps => $composableBuilder(
    column: $table.speedMps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bearing => $composableBuilder(
    column: $table.bearing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get segmentBreak => $composableBuilder(
    column: $table.segmentBreak,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TrackPointsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrackPointsTable> {
  $$TrackPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<double> get altitudeM =>
      $composableBuilder(column: $table.altitudeM, builder: (column) => column);

  GeneratedColumn<double> get horizontalAccuracyM => $composableBuilder(
    column: $table.horizontalAccuracyM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get speedMps =>
      $composableBuilder(column: $table.speedMps, builder: (column) => column);

  GeneratedColumn<double> get bearing =>
      $composableBuilder(column: $table.bearing, builder: (column) => column);

  GeneratedColumn<bool> get isFiltered => $composableBuilder(
    column: $table.isFiltered,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get segmentBreak => $composableBuilder(
    column: $table.segmentBreak,
    builder: (column) => column,
  );
}

class $$TrackPointsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrackPointsTable,
          TrackPointRow,
          $$TrackPointsTableFilterComposer,
          $$TrackPointsTableOrderingComposer,
          $$TrackPointsTableAnnotationComposer,
          $$TrackPointsTableCreateCompanionBuilder,
          $$TrackPointsTableUpdateCompanionBuilder,
          (
            TrackPointRow,
            BaseReferences<_$AppDatabase, $TrackPointsTable, TrackPointRow>,
          ),
          TrackPointRow,
          PrefetchHooks Function()
        > {
  $$TrackPointsTableTableManager(_$AppDatabase db, $TrackPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrackPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrackPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrackPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> horizontalAccuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<bool> isFiltered = const Value.absent(),
                Value<bool> segmentBreak = const Value.absent(),
              }) => TrackPointsCompanion(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                latitude: latitude,
                longitude: longitude,
                altitudeM: altitudeM,
                horizontalAccuracyM: horizontalAccuracyM,
                speedMps: speedMps,
                bearing: bearing,
                isFiltered: isFiltered,
                segmentBreak: segmentBreak,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required DateTime timestamp,
                required double latitude,
                required double longitude,
                Value<double?> altitudeM = const Value.absent(),
                Value<double?> horizontalAccuracyM = const Value.absent(),
                Value<double?> speedMps = const Value.absent(),
                Value<double?> bearing = const Value.absent(),
                Value<bool> isFiltered = const Value.absent(),
                Value<bool> segmentBreak = const Value.absent(),
              }) => TrackPointsCompanion.insert(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                latitude: latitude,
                longitude: longitude,
                altitudeM: altitudeM,
                horizontalAccuracyM: horizontalAccuracyM,
                speedMps: speedMps,
                bearing: bearing,
                isFiltered: isFiltered,
                segmentBreak: segmentBreak,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TrackPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrackPointsTable,
      TrackPointRow,
      $$TrackPointsTableFilterComposer,
      $$TrackPointsTableOrderingComposer,
      $$TrackPointsTableAnnotationComposer,
      $$TrackPointsTableCreateCompanionBuilder,
      $$TrackPointsTableUpdateCompanionBuilder,
      (
        TrackPointRow,
        BaseReferences<_$AppDatabase, $TrackPointsTable, TrackPointRow>,
      ),
      TrackPointRow,
      PrefetchHooks Function()
    >;
typedef $$SensorSamplesTableCreateCompanionBuilder =
    SensorSamplesCompanion Function({
      Value<int> id,
      required int sessionId,
      required DateTime timestamp,
      Value<double?> accelMean,
      Value<double?> accelPeak,
      Value<int?> stepCount,
      Value<double?> cadenceSpm,
      Value<String?> gait,
      Value<String> gaitSource,
      Value<double?> noiseDb,
      Value<double?> pressureHpa,
      Value<double?> temperatureC,
      Value<String?> temperatureSource,
    });
typedef $$SensorSamplesTableUpdateCompanionBuilder =
    SensorSamplesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<DateTime> timestamp,
      Value<double?> accelMean,
      Value<double?> accelPeak,
      Value<int?> stepCount,
      Value<double?> cadenceSpm,
      Value<String?> gait,
      Value<String> gaitSource,
      Value<double?> noiseDb,
      Value<double?> pressureHpa,
      Value<double?> temperatureC,
      Value<String?> temperatureSource,
    });

class $$SensorSamplesTableFilterComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accelMean => $composableBuilder(
    column: $table.accelMean,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get accelPeak => $composableBuilder(
    column: $table.accelPeak,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gait => $composableBuilder(
    column: $table.gait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get noiseDb => $composableBuilder(
    column: $table.noiseDb,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get temperatureSource => $composableBuilder(
    column: $table.temperatureSource,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SensorSamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accelMean => $composableBuilder(
    column: $table.accelMean,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get accelPeak => $composableBuilder(
    column: $table.accelPeak,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stepCount => $composableBuilder(
    column: $table.stepCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gait => $composableBuilder(
    column: $table.gait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get noiseDb => $composableBuilder(
    column: $table.noiseDb,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get temperatureSource => $composableBuilder(
    column: $table.temperatureSource,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SensorSamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SensorSamplesTable> {
  $$SensorSamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<double> get accelMean =>
      $composableBuilder(column: $table.accelMean, builder: (column) => column);

  GeneratedColumn<double> get accelPeak =>
      $composableBuilder(column: $table.accelPeak, builder: (column) => column);

  GeneratedColumn<int> get stepCount =>
      $composableBuilder(column: $table.stepCount, builder: (column) => column);

  GeneratedColumn<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gait =>
      $composableBuilder(column: $table.gait, builder: (column) => column);

  GeneratedColumn<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get noiseDb =>
      $composableBuilder(column: $table.noiseDb, builder: (column) => column);

  GeneratedColumn<double> get pressureHpa => $composableBuilder(
    column: $table.pressureHpa,
    builder: (column) => column,
  );

  GeneratedColumn<double> get temperatureC => $composableBuilder(
    column: $table.temperatureC,
    builder: (column) => column,
  );

  GeneratedColumn<String> get temperatureSource => $composableBuilder(
    column: $table.temperatureSource,
    builder: (column) => column,
  );
}

class $$SensorSamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SensorSamplesTable,
          SensorSampleRow,
          $$SensorSamplesTableFilterComposer,
          $$SensorSamplesTableOrderingComposer,
          $$SensorSamplesTableAnnotationComposer,
          $$SensorSamplesTableCreateCompanionBuilder,
          $$SensorSamplesTableUpdateCompanionBuilder,
          (
            SensorSampleRow,
            BaseReferences<_$AppDatabase, $SensorSamplesTable, SensorSampleRow>,
          ),
          SensorSampleRow,
          PrefetchHooks Function()
        > {
  $$SensorSamplesTableTableManager(_$AppDatabase db, $SensorSamplesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SensorSamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SensorSamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SensorSamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<double?> accelMean = const Value.absent(),
                Value<double?> accelPeak = const Value.absent(),
                Value<int?> stepCount = const Value.absent(),
                Value<double?> cadenceSpm = const Value.absent(),
                Value<String?> gait = const Value.absent(),
                Value<String> gaitSource = const Value.absent(),
                Value<double?> noiseDb = const Value.absent(),
                Value<double?> pressureHpa = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<String?> temperatureSource = const Value.absent(),
              }) => SensorSamplesCompanion(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                accelMean: accelMean,
                accelPeak: accelPeak,
                stepCount: stepCount,
                cadenceSpm: cadenceSpm,
                gait: gait,
                gaitSource: gaitSource,
                noiseDb: noiseDb,
                pressureHpa: pressureHpa,
                temperatureC: temperatureC,
                temperatureSource: temperatureSource,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required DateTime timestamp,
                Value<double?> accelMean = const Value.absent(),
                Value<double?> accelPeak = const Value.absent(),
                Value<int?> stepCount = const Value.absent(),
                Value<double?> cadenceSpm = const Value.absent(),
                Value<String?> gait = const Value.absent(),
                Value<String> gaitSource = const Value.absent(),
                Value<double?> noiseDb = const Value.absent(),
                Value<double?> pressureHpa = const Value.absent(),
                Value<double?> temperatureC = const Value.absent(),
                Value<String?> temperatureSource = const Value.absent(),
              }) => SensorSamplesCompanion.insert(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                accelMean: accelMean,
                accelPeak: accelPeak,
                stepCount: stepCount,
                cadenceSpm: cadenceSpm,
                gait: gait,
                gaitSource: gaitSource,
                noiseDb: noiseDb,
                pressureHpa: pressureHpa,
                temperatureC: temperatureC,
                temperatureSource: temperatureSource,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SensorSamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SensorSamplesTable,
      SensorSampleRow,
      $$SensorSamplesTableFilterComposer,
      $$SensorSamplesTableOrderingComposer,
      $$SensorSamplesTableAnnotationComposer,
      $$SensorSamplesTableCreateCompanionBuilder,
      $$SensorSamplesTableUpdateCompanionBuilder,
      (
        SensorSampleRow,
        BaseReferences<_$AppDatabase, $SensorSamplesTable, SensorSampleRow>,
      ),
      SensorSampleRow,
      PrefetchHooks Function()
    >;
typedef $$GaitSegmentsTableCreateCompanionBuilder =
    GaitSegmentsCompanion Function({
      Value<int> id,
      required int sessionId,
      required DateTime startTime,
      required DateTime endTime,
      required String gait,
      Value<String> gaitSource,
      Value<double> distanceM,
      Value<double> caloriesKcal,
    });
typedef $$GaitSegmentsTableUpdateCompanionBuilder =
    GaitSegmentsCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<DateTime> startTime,
      Value<DateTime> endTime,
      Value<String> gait,
      Value<String> gaitSource,
      Value<double> distanceM,
      Value<double> caloriesKcal,
    });

class $$GaitSegmentsTableFilterComposer
    extends Composer<_$AppDatabase, $GaitSegmentsTable> {
  $$GaitSegmentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gait => $composableBuilder(
    column: $table.gait,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GaitSegmentsTableOrderingComposer
    extends Composer<_$AppDatabase, $GaitSegmentsTable> {
  $$GaitSegmentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionId => $composableBuilder(
    column: $table.sessionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gait => $composableBuilder(
    column: $table.gait,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GaitSegmentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GaitSegmentsTable> {
  $$GaitSegmentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get sessionId =>
      $composableBuilder(column: $table.sessionId, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get gait =>
      $composableBuilder(column: $table.gait, builder: (column) => column);

  GeneratedColumn<String> get gaitSource => $composableBuilder(
    column: $table.gaitSource,
    builder: (column) => column,
  );

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );
}

class $$GaitSegmentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GaitSegmentsTable,
          GaitSegmentRow,
          $$GaitSegmentsTableFilterComposer,
          $$GaitSegmentsTableOrderingComposer,
          $$GaitSegmentsTableAnnotationComposer,
          $$GaitSegmentsTableCreateCompanionBuilder,
          $$GaitSegmentsTableUpdateCompanionBuilder,
          (
            GaitSegmentRow,
            BaseReferences<_$AppDatabase, $GaitSegmentsTable, GaitSegmentRow>,
          ),
          GaitSegmentRow,
          PrefetchHooks Function()
        > {
  $$GaitSegmentsTableTableManager(_$AppDatabase db, $GaitSegmentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GaitSegmentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GaitSegmentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GaitSegmentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime> endTime = const Value.absent(),
                Value<String> gait = const Value.absent(),
                Value<String> gaitSource = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
              }) => GaitSegmentsCompanion(
                id: id,
                sessionId: sessionId,
                startTime: startTime,
                endTime: endTime,
                gait: gait,
                gaitSource: gaitSource,
                distanceM: distanceM,
                caloriesKcal: caloriesKcal,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required DateTime startTime,
                required DateTime endTime,
                required String gait,
                Value<String> gaitSource = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
              }) => GaitSegmentsCompanion.insert(
                id: id,
                sessionId: sessionId,
                startTime: startTime,
                endTime: endTime,
                gait: gait,
                gaitSource: gaitSource,
                distanceM: distanceM,
                caloriesKcal: caloriesKcal,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GaitSegmentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GaitSegmentsTable,
      GaitSegmentRow,
      $$GaitSegmentsTableFilterComposer,
      $$GaitSegmentsTableOrderingComposer,
      $$GaitSegmentsTableAnnotationComposer,
      $$GaitSegmentsTableCreateCompanionBuilder,
      $$GaitSegmentsTableUpdateCompanionBuilder,
      (
        GaitSegmentRow,
        BaseReferences<_$AppDatabase, $GaitSegmentsTable, GaitSegmentRow>,
      ),
      GaitSegmentRow,
      PrefetchHooks Function()
    >;
typedef $$DailyStatsTableCreateCompanionBuilder = DailyStatsCompanion Function({
  required String date,
  Value<double> distanceM,
  Value<double> walkDistanceM,
  Value<double> runDistanceM,
  Value<int> durationS,
  Value<int> walkDurationS,
  Value<int> runDurationS,
  Value<double> caloriesKcal,
  Value<int> sessionCount,
  Value<double> elevationGainM,
  Value<double> maxSessionDistanceM,
  Value<int> rowid,
});
typedef $$DailyStatsTableUpdateCompanionBuilder = DailyStatsCompanion Function({
  Value<String> date,
  Value<double> distanceM,
  Value<double> walkDistanceM,
  Value<double> runDistanceM,
  Value<int> durationS,
  Value<int> walkDurationS,
  Value<int> runDurationS,
  Value<double> caloriesKcal,
  Value<int> sessionCount,
  Value<double> elevationGainM,
  Value<double> maxSessionDistanceM,
  Value<int> rowid,
});

class $$DailyStatsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyStatsTable> {
  $$DailyStatsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationS => $composableBuilder(
    column: $table.durationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get maxSessionDistanceM => $composableBuilder(
    column: $table.maxSessionDistanceM,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyStatsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyStatsTable> {
  $$DailyStatsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get distanceM => $composableBuilder(
    column: $table.distanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationS => $composableBuilder(
    column: $table.durationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get maxSessionDistanceM => $composableBuilder(
    column: $table.maxSessionDistanceM,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyStatsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyStatsTable> {
  $$DailyStatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get distanceM =>
      $composableBuilder(column: $table.distanceM, builder: (column) => column);

  GeneratedColumn<double> get walkDistanceM => $composableBuilder(
    column: $table.walkDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get runDistanceM => $composableBuilder(
    column: $table.runDistanceM,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationS =>
      $composableBuilder(column: $table.durationS, builder: (column) => column);

  GeneratedColumn<int> get walkDurationS => $composableBuilder(
    column: $table.walkDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get runDurationS => $composableBuilder(
    column: $table.runDurationS,
    builder: (column) => column,
  );

  GeneratedColumn<double> get caloriesKcal => $composableBuilder(
    column: $table.caloriesKcal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sessionCount => $composableBuilder(
    column: $table.sessionCount,
    builder: (column) => column,
  );

  GeneratedColumn<double> get elevationGainM => $composableBuilder(
    column: $table.elevationGainM,
    builder: (column) => column,
  );

  GeneratedColumn<double> get maxSessionDistanceM => $composableBuilder(
    column: $table.maxSessionDistanceM,
    builder: (column) => column,
  );
}

class $$DailyStatsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyStatsTable,
          DailyStatRow,
          $$DailyStatsTableFilterComposer,
          $$DailyStatsTableOrderingComposer,
          $$DailyStatsTableAnnotationComposer,
          $$DailyStatsTableCreateCompanionBuilder,
          $$DailyStatsTableUpdateCompanionBuilder,
          (
            DailyStatRow,
            BaseReferences<_$AppDatabase, $DailyStatsTable, DailyStatRow>,
          ),
          DailyStatRow,
          PrefetchHooks Function()
        > {
  $$DailyStatsTableTableManager(_$AppDatabase db, $DailyStatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyStatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyStatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyStatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> date = const Value.absent(),
                Value<double> distanceM = const Value.absent(),
                Value<double> walkDistanceM = const Value.absent(),
                Value<double> runDistanceM = const Value.absent(),
                Value<int> durationS = const Value.absent(),
                Value<int> walkDurationS = const Value.absent(),
                Value<int> runDurationS = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<int> sessionCount = const Value.absent(),
                Value<double> elevationGainM = const Value.absent(),
                Value<double> maxSessionDistanceM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion(
                date: date,
                distanceM: distanceM,
                walkDistanceM: walkDistanceM,
                runDistanceM: runDistanceM,
                durationS: durationS,
                walkDurationS: walkDurationS,
                runDurationS: runDurationS,
                caloriesKcal: caloriesKcal,
                sessionCount: sessionCount,
                elevationGainM: elevationGainM,
                maxSessionDistanceM: maxSessionDistanceM,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String date,
                Value<double> distanceM = const Value.absent(),
                Value<double> walkDistanceM = const Value.absent(),
                Value<double> runDistanceM = const Value.absent(),
                Value<int> durationS = const Value.absent(),
                Value<int> walkDurationS = const Value.absent(),
                Value<int> runDurationS = const Value.absent(),
                Value<double> caloriesKcal = const Value.absent(),
                Value<int> sessionCount = const Value.absent(),
                Value<double> elevationGainM = const Value.absent(),
                Value<double> maxSessionDistanceM = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyStatsCompanion.insert(
                date: date,
                distanceM: distanceM,
                walkDistanceM: walkDistanceM,
                runDistanceM: runDistanceM,
                durationS: durationS,
                walkDurationS: walkDurationS,
                runDurationS: runDurationS,
                caloriesKcal: caloriesKcal,
                sessionCount: sessionCount,
                elevationGainM: elevationGainM,
                maxSessionDistanceM: maxSessionDistanceM,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyStatsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyStatsTable,
      DailyStatRow,
      $$DailyStatsTableFilterComposer,
      $$DailyStatsTableOrderingComposer,
      $$DailyStatsTableAnnotationComposer,
      $$DailyStatsTableCreateCompanionBuilder,
      $$DailyStatsTableUpdateCompanionBuilder,
      (
        DailyStatRow,
        BaseReferences<_$AppDatabase, $DailyStatsTable, DailyStatRow>,
      ),
      DailyStatRow,
      PrefetchHooks Function()
    >;
typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      required double weightKg,
      Value<double?> heightCm,
      Value<int?> age,
      Value<String?> sex,
      Value<String> unitSystem,
      Value<bool> noiseEnabled,
      Value<bool> temperatureEnabled,
      Value<bool> autoGaitEnabled,
      Value<bool> splitAtMidnight,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<int> id,
      Value<double> weightKg,
      Value<double?> heightCm,
      Value<int?> age,
      Value<String?> sex,
      Value<String> unitSystem,
      Value<bool> noiseEnabled,
      Value<bool> temperatureEnabled,
      Value<bool> autoGaitEnabled,
      Value<bool> splitAtMidnight,
    });

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get noiseEnabled => $composableBuilder(
    column: $table.noiseEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get temperatureEnabled => $composableBuilder(
    column: $table.temperatureEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoGaitEnabled => $composableBuilder(
    column: $table.autoGaitEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get splitAtMidnight => $composableBuilder(
    column: $table.splitAtMidnight,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get noiseEnabled => $composableBuilder(
    column: $table.noiseEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get temperatureEnabled => $composableBuilder(
    column: $table.temperatureEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoGaitEnabled => $composableBuilder(
    column: $table.autoGaitEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get splitAtMidnight => $composableBuilder(
    column: $table.splitAtMidnight,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get noiseEnabled => $composableBuilder(
    column: $table.noiseEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get temperatureEnabled => $composableBuilder(
    column: $table.temperatureEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get autoGaitEnabled => $composableBuilder(
    column: $table.autoGaitEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get splitAtMidnight => $composableBuilder(
    column: $table.splitAtMidnight,
    builder: (column) => column,
  );
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfileRow,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (
            UserProfileRow,
            BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRow>,
          ),
          UserProfileRow,
          PrefetchHooks Function()
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String> unitSystem = const Value.absent(),
                Value<bool> noiseEnabled = const Value.absent(),
                Value<bool> temperatureEnabled = const Value.absent(),
                Value<bool> autoGaitEnabled = const Value.absent(),
                Value<bool> splitAtMidnight = const Value.absent(),
              }) => UserProfilesCompanion(
                id: id,
                weightKg: weightKg,
                heightCm: heightCm,
                age: age,
                sex: sex,
                unitSystem: unitSystem,
                noiseEnabled: noiseEnabled,
                temperatureEnabled: temperatureEnabled,
                autoGaitEnabled: autoGaitEnabled,
                splitAtMidnight: splitAtMidnight,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double weightKg,
                Value<double?> heightCm = const Value.absent(),
                Value<int?> age = const Value.absent(),
                Value<String?> sex = const Value.absent(),
                Value<String> unitSystem = const Value.absent(),
                Value<bool> noiseEnabled = const Value.absent(),
                Value<bool> temperatureEnabled = const Value.absent(),
                Value<bool> autoGaitEnabled = const Value.absent(),
                Value<bool> splitAtMidnight = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                id: id,
                weightKg: weightKg,
                heightCm: heightCm,
                age: age,
                sex: sex,
                unitSystem: unitSystem,
                noiseEnabled: noiseEnabled,
                temperatureEnabled: temperatureEnabled,
                autoGaitEnabled: autoGaitEnabled,
                splitAtMidnight: splitAtMidnight,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfileRow,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (
        UserProfileRow,
        BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfileRow>,
      ),
      UserProfileRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$TrackPointsTableTableManager get trackPoints =>
      $$TrackPointsTableTableManager(_db, _db.trackPoints);
  $$SensorSamplesTableTableManager get sensorSamples =>
      $$SensorSamplesTableTableManager(_db, _db.sensorSamples);
  $$GaitSegmentsTableTableManager get gaitSegments =>
      $$GaitSegmentsTableTableManager(_db, _db.gaitSegments);
  $$DailyStatsTableTableManager get dailyStats =>
      $$DailyStatsTableTableManager(_db, _db.dailyStats);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
}
