import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/data/models.dart';
import 'package:flutter_walk_app/domain/recovery.dart';

import '../data/fixture_factory.dart';
import '../data/test_support.dart';

void main() {
  late DbFixture db;
  final start = tokyoTime(2026, 12, 11, 19, 2);

  setUp(() async => db = await createFixture());
  tearDown(() async => db.close());

  Future<int> unfinished({
    int points = 60,
    bool paused = false,
    DateTime? at,
  }) async {
    final t = at ?? start;
    final id = await db.sessions.startSession(
      startTime: t,
      timezone: tokyo,
      userWeightKg: 68,
    );
    if (points > 0) {
      await db.sessions.appendPoints(id, makePoints(t, count: points));
    }
    if (paused) await db.sessions.pauseSession(id);
    return id;
  }

  test('未结束的记录带着接着记要用的状态', () async {
    await unfinished();

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.pointCount, 60);
    expect(u.resume.distanceM, closeTo(82.7, 1.0));
    expect(u.resume.totalSeconds, 59);
    expect(u.resume.segments.single, hasLength(60));
  });

  test('被过滤的点不算进 pointCount，但算进总时长', () async {
    final id = await db.sessions.startSession(
      startTime: start,
      timezone: tokyo,
      userWeightKg: 68,
    );
    await db.sessions.appendPoints(
      id,
      makePoints(start, count: 60, filterEvery: true),
    );

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.pointCount, 54);
    expect(u.resume.totalSeconds, 59);
  });

  test('已暂停的记录：暂停时打的断点被识别，轨迹仍是一段', () async {
    await unfinished(paused: true);

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.resume.segments, hasLength(1));
    expect(u.resume.segments.single, hasLength(60));
  });

  test('没有任何点：汇总和接续状态都是空', () async {
    await unfinished(points: 0);

    final u = (await loadUnfinishedSessions(db.sessions)).single;

    expect(u.pointCount, 0);
    expect(u.resume.segments, isEmpty);
    expect(u.canResume(start), isFalse);
  });

  group('canResume', () {
    final lastPoint = start.add(const Duration(seconds: 59));

    test('刚中断不久：可以', () async {
      await unfinished();
      final u = (await loadUnfinishedSessions(db.sessions)).single;

      expect(u.canResume(lastPoint.add(const Duration(minutes: 10))), isTrue);
    });

    test('刚好 3 小时：可以；多一秒：不行', () async {
      await unfinished();
      final u = (await loadUnfinishedSessions(db.sessions)).single;

      expect(u.canResume(lastPoint.add(kMaxResumeAge)), isTrue);
      expect(
        u.canResume(lastPoint.add(kMaxResumeAge + const Duration(seconds: 1))),
        isFalse,
      );
    });

    test('隔了一天：不行', () async {
      await unfinished();
      final u = (await loadUnfinishedSessions(db.sessions)).single;

      expect(u.canResume(lastPoint.add(const Duration(days: 1))), isFalse);
    });

    test('手机时钟比最后一个点还早（时间被调过）：按可以处理', () async {
      await unfinished();
      final u = (await loadUnfinishedSessions(db.sessions)).single;

      expect(u.canResume(start.subtract(const Duration(hours: 1))), isTrue);
    });
  });

  test('接上之后：已暂停的记录还是未结束，恢复为「继续记录」后状态正常', () async {
    final id = await unfinished();
    await db.sessions.pauseSession(id);
    await db.sessions.resumeSession(id);

    expect((await db.sessions.getSession(id))!.status, SessionStatus.recording);
    expect(await db.sessions.findUnfinished(), hasLength(1));
  });
}
