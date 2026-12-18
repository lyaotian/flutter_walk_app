import 'db/app_database.dart';
import 'db/open_connection.dart';
import 'repo/drift_repositories.dart';
import 'repo/repositories.dart';

/// 数据层的统一入口：持有数据库和五个 Repository。
/// App 启动时创建一次，整个生命周期复用。
///
///   final data = WalkData.open();
///   final profile = await data.profile.get();
///   ...
///   await data.close();   // App 退出或测试结束时
class WalkData {
  WalkData._(this._db, DriftRepositories repos)
    : sessions = repos.sessions,
      gait = repos.gait,
      stats = repos.stats,
      profile = repos.profile,
      maintenance = repos.maintenance;

  /// 打开正式数据库。同步返回，真正的文件在第一次查询时才创建。
  factory WalkData.open() =>
      WalkData.withDatabase(AppDatabase(openWalkConnection()));

  /// 用已有的数据库对象创建（测试、自定义存放位置）。
  factory WalkData.withDatabase(AppDatabase db) =>
      WalkData._(db, DriftRepositories(db));

  final AppDatabase _db;
  final SessionRepository sessions;
  final GaitRepository gait;
  final StatsRepository stats;
  final ProfileRepository profile;
  final DataMaintenanceRepository maintenance;

  Future<void> close() => _db.close();
}
