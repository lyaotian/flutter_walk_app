import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 数据库文件名。放在应用私有的文档目录，卸载 App 时一并删除。
const String walkDatabaseFileName = 'walk.sqlite';

/// 打开指定文件的数据库（后台 isolate 中运行，不阻塞界面）。
/// 测试可传入临时目录里的文件。
QueryExecutor openWalkConnectionAt(File file) =>
    NativeDatabase.createInBackground(file);

/// 正式环境：打开应用文档目录下的数据库。首次调用时才真正创建文件。
QueryExecutor openWalkConnection({String fileName = walkDatabaseFileName}) {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    return openWalkConnectionAt(File(p.join(dir.path, fileName)));
  });
}
