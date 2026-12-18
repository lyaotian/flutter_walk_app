import 'package:drift/drift.dart';

import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Sessions,
    TrackPoints,
    SensorSamples,
    GaitSegments,
    DailyStats,
    UserProfiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    beforeOpen: (details) async {
      // 注意：表里目前没有生成外键约束，这条 PRAGMA 暂时不起作用；
      // 删除记录时的子表清理在 drift_repositories.dart 的 _deleteSessionRows 里显式完成。
      await customStatement('PRAGMA foreign_keys = ON');
    },
    // 以后升级表结构时在这里加 onUpgrade，并为每个 schemaVersion 写迁移测试。
  );

  // ---- 仅供测试的后门（不要在业务代码里调用）----

  Future<void> debugCorruptDailyStat(DateTime date, double distanceM) async {
    final key = _fmtDate(date);
    await (update(dailyStats)..where((t) => t.date.equals(key))).write(
      DailyStatsCompanion(distanceM: Value(distanceM)),
    );
  }

  Future<int> debugProfileRowCount() async =>
      (await select(userProfiles).get()).length;

  static String _fmtDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
