/// 基础增删查、轨迹点、暂停断点、用户资料。
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';

import 'test_support.dart';
import 'fixture_factory.dart';

void main() {
  late DbFixture db;

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  group('开始与结束记录', () {
    test('开始记录：状态 recording，体重快照与时区被保存', () async {
      final start = tokyoTime(2026, 12, 15, 18, 12);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68.5,
      );

      final s = (await db.sessions.getSession(id))!;

      expect(s.status, SessionStatus.recording);
      expect(s.startTime, start);
      expect(s.userWeightKg, 68.5);
      expect(s.timezone, tokyo);
      expect(s.activityType, ActivityType.walking);
      expect(s.endTime, isNull);
    });

    test('体重快照不随用户资料后来改变', () async {
      await db.profile.save(const UserProfileData(weightKg: 68));
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
        weightKg: 68,
      );

      await db.profile.save(const UserProfileData(weightKg: 72));

      expect((await db.sessions.getSession(id))!.userWeightKg, 68);
    });

    test('结束记录：状态 finished，汇总字段落库', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 30));

      final ok = await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(minutes: 58, seconds: 24)),
        summary: summary(
          distanceM: 4820,
          movingS: 3310,
          totalS: 3504,
          kcal: 264,
          walkM: 4820,
          walkS: 3310,
        ),
      );

      final s = (await db.sessions.getSession(id))!;
      expect(ok, isTrue);
      expect(s.status, SessionStatus.finished);
      expect(s.distanceM, 4820);
      expect(s.movingDurationS, 3310);
      expect(s.totalDurationS, 3504);
      expect(s.caloriesKcal, 264);
      expect(s.endTime, start.add(const Duration(minutes: 58, seconds: 24)));
    });

    test('activity_type 由步行 / 跑步占比推断', () async {
      final a = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 1, 8),
        sum: summary(walkS: 600, runS: 0, walkM: 1000, runM: 0),
      );
      final b = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 2, 8),
        sum: summary(
          walkS: 0,
          runS: 600,
          walkM: 0,
          runM: 1500,
          distanceM: 1500,
        ),
      );
      final c = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 3, 8),
        sum: summary(
          walkS: 500,
          runS: 100,
          walkM: 800,
          runM: 400,
          distanceM: 1200,
        ),
      );

      expect(
        (await db.sessions.getSession(a))!.activityType,
        ActivityType.walking,
      );
      expect(
        (await db.sessions.getSession(b))!.activityType,
        ActivityType.running,
      );
      expect(
        (await db.sessions.getSession(c))!.activityType,
        ActivityType.mixed,
      );
    });

    test('v1 预留字段：user_id 为 null，sync_status 为 local', () async {
      final id = await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 15, 8),
      );

      final s = (await db.sessions.getSession(id))!;
      expect(s.userId, isNull);
      expect(s.syncStatus, 'local');
    });

    test('读取不存在的记录返回 null', () async {
      expect(await db.sessions.getSession(424242), isNull);
    });
  });

  group('过短记录（7.3：距离 < 50 m 或时长 < 1 分钟）', () {
    test('距离 30 m：discardIfTooShort = true 时丢弃，返回 false，不留痕迹', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 20));

      final ok = await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(seconds: 100)),
        summary: summary(distanceM: 30, totalS: 100, movingS: 90, walkM: 30),
        discardIfTooShort: true,
      );

      expect(ok, isFalse);
      expect(await db.sessions.getSession(id), isNull);
      expect(
        await db.sessions.getTrackPoints(id),
        isEmpty,
        reason: '丢弃时轨迹点也要一并删除',
      );
      expect(await db.stats.daily(day(2026, 12, 15)), isNull);
    });

    test('时长 41 秒：同样视为过短', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );

      final ok = await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(seconds: 41)),
        summary: summary(distanceM: 500, totalS: 41, movingS: 41, walkM: 500),
        discardIfTooShort: true,
      );

      expect(ok, isFalse);
    });

    test('刚好 50 m 且 60 秒：不算过短', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );

      final ok = await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(seconds: 60)),
        summary: summary(distanceM: 50, totalS: 60, movingS: 60, walkM: 50),
        discardIfTooShort: true,
      );

      expect(ok, isTrue);
    });

    test('用户选择「保存」（discardIfTooShort = false）时，过短记录照常保存', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );

      final ok = await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(seconds: 41)),
        summary: summary(distanceM: 32, totalS: 41, movingS: 41, walkM: 32),
      );

      expect(ok, isTrue);
      expect(await db.sessions.getSession(id), isNotNull);
    });
  });

  group('轨迹点与样本', () {
    test('被过滤的点默认不返回，includeFiltered 时才返回（原始点同时保留，4.2）', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        id,
        makePoints(start, count: 30, filterEvery: true),
      ); // 第 5、15、25 个点被过滤

      expect(await db.sessions.getTrackPoints(id), hasLength(27));
      expect(
        await db.sessions.getTrackPoints(id, includeFiltered: true),
        hasLength(30),
      );
    });

    test('点的各字段原样读出', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, [
        TrackPointData(
          timestamp: start,
          latitude: 35.67,
          longitude: 139.704,
          altitudeM: 31.5,
          horizontalAccuracyM: 6.5,
          speedMps: 1.4,
          bearing: 90,
        ),
      ]);

      final p = (await db.sessions.getTrackPoints(id)).single;

      expect(p.latitude, 35.67);
      expect(p.longitude, 139.704);
      expect(p.altitudeM, 31.5);
      expect(p.horizontalAccuracyM, 6.5);
      expect(p.speedMps, 1.4);
      expect(p.bearing, 90);
      expect(p.timestamp, start);
    });

    test('可空字段缺失时读出 null（例如没开噪音）', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        id,
        makePoints(start, count: 1),
        samples: [SensorSampleData(timestamp: start, cadenceSpm: 118)],
      );

      final s = (await db.sessions.getSamples(id)).single;

      expect(s.cadenceSpm, 118);
      expect(s.noiseDb, isNull);
      expect(s.temperatureC, isNull);
    });

    test('样本里的步态与来源原样保存', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        id,
        makePoints(start, count: 1),
        samples: [
          SensorSampleData(
            timestamp: start,
            gait: Gait.run,
            gaitSource: GaitSource.manual,
            temperatureSource: TemperatureSource.weatherApi,
          ),
        ],
      );

      final s = (await db.sessions.getSamples(id)).single;

      expect(s.gait, Gait.run);
      expect(s.gaitSource, GaitSource.manual);
      expect(s.temperatureSource, TemperatureSource.weatherApi);
    });

    test('点按记录隔离：A 的点不会出现在 B 里', () async {
      final a = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 14, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      final b = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        a,
        makePoints(tokyoTime(2026, 12, 14, 8), count: 10),
      );
      await db.sessions.appendPoints(
        b,
        makePoints(tokyoTime(2026, 12, 15, 8), count: 20),
      );

      expect(await db.sessions.getTrackPoints(a), hasLength(10));
      expect(await db.sessions.getTrackPoints(b), hasLength(20));
    });
  });

  group('暂停与断点（7.3）', () {
    test('暂停后状态为 paused，继续后恢复 recording', () async {
      final id = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 18),
        timezone: tokyo,
        userWeightKg: 68,
      );

      await db.sessions.pauseSession(id);
      expect((await db.sessions.getSession(id))!.status, SessionStatus.paused);

      await db.sessions.resumeSession(id);
      expect(
        (await db.sessions.getSession(id))!.status,
        SessionStatus.recording,
      );
    });

    test('暂停时给最后一个点打上断点标记，轨迹在这里断开', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(id, makePoints(start, count: 10));

      await db.sessions.pauseSession(id);
      await db.sessions.resumeSession(id);
      await db.sessions.appendPoints(
        id,
        makePoints(start.add(const Duration(minutes: 5)), count: 10),
      );

      final pts = await db.sessions.getTrackPoints(id);
      expect(pts, hasLength(20));
      expect(pts[9].segmentBreak, isTrue);
      expect(pts.where((p) => p.segmentBreak), hasLength(1));
    });

    test('还没有点就暂停：不报错', () async {
      final id = await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 18),
        timezone: tokyo,
        userWeightKg: 68,
      );

      await db.sessions.pauseSession(id);

      expect((await db.sessions.getSession(id))!.status, SessionStatus.paused);
    });
  });

  group('历史列表', () {
    test('按开始时间倒序', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 13, 9));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 18));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 14, 19));

      final list = await db.sessions.listSessions();

      expect(list.map((s) => s.startTime).toList(), [
        tokyoTime(2026, 12, 15, 18),
        tokyoTime(2026, 12, 14, 19),
        tokyoTime(2026, 12, 13, 9),
      ]);
    });

    test('分页：limit 与 offset', () async {
      for (var d = 1; d <= 7; d++) {
        await addFinishedSession(db, start: tokyoTime(2026, 12, d, 8));
      }

      final p1 = await db.sessions.listSessions(limit: 3);
      final p2 = await db.sessions.listSessions(limit: 3, offset: 3);
      final p3 = await db.sessions.listSessions(limit: 3, offset: 6);

      expect([p1.length, p2.length, p3.length], [3, 3, 1]);
      final allIds = [...p1, ...p2, ...p3].map((s) => s.id).toSet();
      expect(allIds, hasLength(7), reason: '三页不应有重复或遗漏');
    });

    test('按运动类型过滤', () async {
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 1, 8),
        sum: summary(),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 2, 8),
        sum: summary(walkS: 0, runS: 600, walkM: 0, runM: 1000),
      );
      await addFinishedSession(
        db,
        start: tokyoTime(2026, 12, 3, 8),
        sum: summary(walkS: 500, runS: 100, walkM: 800, runM: 200),
      );

      expect(
        await db.sessions.listSessions(type: ActivityType.walking),
        hasLength(1),
      );
      expect(
        await db.sessions.listSessions(type: ActivityType.running),
        hasLength(1),
      );
      expect(
        await db.sessions.listSessions(type: ActivityType.mixed),
        hasLength(1),
      );
    });

    test('未结束的记录不出现在历史列表里', () async {
      await db.sessions.startSession(
        startTime: tokyoTime(2026, 12, 15, 8),
        timezone: tokyo,
        userWeightKg: 68,
      );
      await addFinishedSession(db, start: tokyoTime(2026, 12, 14, 8));

      expect(await db.sessions.listSessions(), hasLength(1));
    });

    test('sessionsOn 返回某本地日期的记录', () async {
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 8));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 18));
      await addFinishedSession(db, start: tokyoTime(2026, 12, 16, 8));

      expect(await db.sessions.sessionsOn(day(2026, 12, 15)), hasLength(2));
    });
  });

  group('删除', () {
    test('删除记录同时删除轨迹点和样本', () async {
      final start = tokyoTime(2026, 12, 15, 18);
      final id = await db.sessions.startSession(
        startTime: start,
        timezone: tokyo,
        userWeightKg: 68,
      );
      await db.sessions.appendPoints(
        id,
        makePoints(start, count: 30),
        samples: makeSamples(start, count: 30),
      );
      await db.sessions.finishSession(
        id,
        endTime: start.add(const Duration(minutes: 10)),
        summary: summary(),
      );

      await db.sessions.deleteSession(id);

      expect(await db.sessions.getSession(id), isNull);
      expect(
        await db.sessions.getTrackPoints(id, includeFiltered: true),
        isEmpty,
      );
      expect(await db.sessions.getSamples(id), isEmpty);
    });

    test('删除一条记录不影响其他记录的点', () async {
      final a = await addFinishedSession(db, start: tokyoTime(2026, 12, 14, 8));
      final b = await addFinishedSession(db, start: tokyoTime(2026, 12, 15, 8));

      await db.sessions.deleteSession(a);

      expect(await db.sessions.getTrackPoints(b), isNotEmpty);
    });
  });

  group('用户资料（9.5、7.2）', () {
    test('首次使用时没有资料，返回 null', () async {
      expect(await db.profile.get(), isNull);
    });

    test('保存后能读回全部字段', () async {
      await db.profile.save(
        const UserProfileData(
          weightKg: 68,
          heightCm: 172,
          age: 34,
          sex: Sex.male,
          unitSystem: UnitSystem.imperial,
          noiseEnabled: true,
          temperatureEnabled: false,
          autoGaitEnabled: false,
          splitAtMidnight: true,
        ),
      );

      final p = (await db.profile.get())!;

      expect(p.weightKg, 68);
      expect(p.heightCm, 172);
      expect(p.age, 34);
      expect(p.sex, Sex.male);
      expect(p.unitSystem, UnitSystem.imperial);
      expect(p.noiseEnabled, isTrue);
      expect(p.temperatureEnabled, isFalse);
      expect(p.autoGaitEnabled, isFalse);
      expect(p.splitAtMidnight, isTrue);
    });

    test('默认值：噪音关、气温开、自动判断开、不按午夜拆分、公制', () async {
      await db.profile.save(const UserProfileData(weightKg: 68));

      final p = (await db.profile.get())!;

      expect(p.noiseEnabled, isFalse, reason: '噪音采集耗电且涉及麦克风，默认关闭（4.4）');
      expect(p.temperatureEnabled, isTrue);
      expect(p.autoGaitEnabled, isTrue);
      expect(p.splitAtMidnight, isFalse);
      expect(p.unitSystem, UnitSystem.metric);
    });

    test('再次保存是更新，而不是新增一条', () async {
      await db.profile.save(const UserProfileData(weightKg: 68));
      await db.profile.save(const UserProfileData(weightKg: 70));

      expect((await db.profile.get())!.weightKg, 70);
      expect(await db.profileRowCount(), 1);
    });

    test('watch 在保存后推送新值', () async {
      final events = <double?>[];
      final sub = db.profile.watch().listen((p) => events.add(p?.weightKg));

      await db.profile.save(const UserProfileData(weightKg: 68));
      await db.profile.save(const UserProfileData(weightKg: 69));
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();

      expect(events.last, 69);
      expect(events, containsAllInOrder([68.0, 69.0]));
    });

    test('体重必须为正数，否则抛出 ArgumentError（卡路里依赖体重）', () async {
      await expectLater(
        db.profile.save(const UserProfileData(weightKg: 0)),
        throwsA(isA<ArgumentError>()),
      );
      await expectLater(
        db.profile.save(const UserProfileData(weightKg: -5)),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
