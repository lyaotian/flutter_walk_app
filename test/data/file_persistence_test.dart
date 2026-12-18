/// 用真实的磁盘文件验证：关闭数据库后重新打开，数据仍然在。
/// 内存库测试里的 reopen() 复用同一个数据库对象，证明不了这一点。
library;

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/data/walk_data.dart';

import 'test_support.dart';

void main() {
  late Directory dir;
  late File file;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('walk_db_test_');
    file = File('${dir.path}/walk.sqlite');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  WalkData open() => WalkData.withDatabase(AppDatabase(NativeDatabase(file)));

  test('关闭后重新打开：未结束的记录、轨迹点和样本都还在', () async {
    final start = tokyoTime(2026, 12, 15, 18, 12);
    var data = open();
    final id = await data.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    await data.sessions.appendPoints(
      id,
      makePoints(start, count: 120),
      samples: makeSamples(start, count: 120),
    );
    await data.close();

    data = open();
    final unfinished = await data.sessions.findUnfinished();
    expect(unfinished.single.id, id);
    expect(await data.sessions.getTrackPoints(id), hasLength(120));
    expect(await data.sessions.getSamples(id), hasLength(120));
    await data.close();
  });

  test('重新打开后，用户资料与统计仍然存在', () async {
    var data = open();
    await data.profile.save(const UserProfileData(weightKg: 68, heightCm: 172));
    await addFinishedSession(
      DbFixture(
        sessions: data.sessions,
        gait: data.gait,
        stats: data.stats,
        profile: data.profile,
        close: data.close,
      ),
      start: tokyoTime(2026, 12, 15, 8),
      sum: summary(distanceM: 1200, walkM: 1200),
    );
    await data.close();

    data = open();
    expect((await data.profile.get())!.weightKg, 68);
    expect((await data.stats.daily(day(2026, 12, 15)))!.distanceM, 1200);
    await data.close();
  });

  test('重新打开后删除记录，会一并删除它的轨迹点', () async {
    final start = tokyoTime(2026, 12, 15, 18);
    var data = open();
    final id = await data.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    await data.sessions.appendPoints(id, makePoints(start, count: 30));
    await data.close();

    data = open();
    await data.sessions.deleteSession(id);

    expect(
      await data.sessions.getTrackPoints(id, includeFiltered: true),
      isEmpty,
    );
    await data.close();
  });
}
