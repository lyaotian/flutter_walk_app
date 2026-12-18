/// 测试夹具工厂：在这里把 Repository 接口接到真正的实现上。
///
/// 测试文件只依赖这里的 [createFixture]，以及 [DbFixture] 上的几个测试专用扩展
/// （reopen / corruptDailyStat / profileRowCount）。
library;

import 'package:drift/native.dart';
import 'package:flutter_walk_app/data/db/app_database.dart';
import 'package:flutter_walk_app/data/repo/drift_repositories.dart';

import 'test_support.dart';

/// 创建一套全新的内存数据库。
Future<DbFixture> createFixture() async =>
    _build(AppDatabase(NativeDatabase.memory()));

extension DbFixtureTestHooks on DbFixture {
  /// 模拟 App 被杀后重新启动：在同一份数据上再开一个连接。
  /// 内存库不能跨连接共享，所以这里复用同一个底层数据库对象，仅重建 Repository。
  Future<DbFixture> reopen() async => _build(_dbOf(this), ownsDb: false);

  /// 测试后门：直接篡改某天的预聚合值，用来验证 recomputeDay 能修复。
  Future<void> corruptDailyStat(DateTime date, {required double distanceM}) =>
      _dbOf(this).debugCorruptDailyStat(date, distanceM);

  /// 测试后门：资料表的行数。
  Future<int> profileRowCount() => _dbOf(this).debugProfileRowCount();
}

final _dbs = Expando<AppDatabase>();
AppDatabase _dbOf(DbFixture f) => _dbs[f]!;

DbFixture _build(AppDatabase db, {bool ownsDb = true}) {
  final repos = DriftRepositories(db);
  final f = DbFixture(
    sessions: repos.sessions,
    gait: repos.gait,
    stats: repos.stats,
    profile: repos.profile,
    close: () async {
      if (ownsDb) await db.close();
    },
  );
  _dbs[f] = db;
  return f;
}
