import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'sampling_mode.dart';

/// 采集精度的存储。抽成接口，测试时用内存实现，不依赖原生插件。
abstract interface class SamplingModeStorage {
  Future<String?> read();
  Future<void> write(String value);
}

/// 正式环境：存在 shared_preferences 里。
///
/// 没有放进个人资料表：那一行必须有体重才能保存，
/// 用户还没填体重时就没法保存采集精度了。
class SharedPreferencesSamplingStorage implements SamplingModeStorage {
  const SharedPreferencesSamplingStorage();

  static const String key = 'sampling_mode';

  @override
  Future<String?> read() async =>
      (await SharedPreferences.getInstance()).getString(key);

  @override
  Future<void> write(String value) async {
    final saved = await (await SharedPreferences.getInstance()).setString(
      key,
      value,
    );
    if (!saved) throw StateError('采集精度没能写入本机存储');
  }
}

/// 内存实现：测试，以及没有传入存储时的默认值。
class MemorySamplingStorage implements SamplingModeStorage {
  MemorySamplingStorage([this.value]);

  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<void> write(String value) async => this.value = value;
}

/// 当前的采集精度。记录页和设置页都监听它。
///
/// 修改只对「下一次开始或继续记录」生效，正在进行的定位不会被打断。
class SamplingModeSettings extends ChangeNotifier {
  SamplingModeSettings(this._storage);

  final SamplingModeStorage _storage;
  WalkSamplingMode _mode = WalkSamplingMode.standard;

  WalkSamplingMode get mode => _mode;

  /// App 启动时读取一次。读取失败不影响使用，回到标准模式。
  Future<void> load() async {
    var loaded = WalkSamplingMode.standard;
    try {
      loaded = WalkSamplingMode.fromName(await _storage.read());
    } catch (error) {
      debugPrint('读取采集精度失败，使用标准模式：$error');
    }
    if (loaded == _mode) return;
    _mode = loaded;
    notifyListeners();
  }

  /// 先写入存储，成功后才更新。写入失败时抛出异常，当前值不变。
  Future<void> setMode(WalkSamplingMode mode) async {
    if (mode == _mode) return;
    await _storage.write(mode.name);
    _mode = mode;
    notifyListeners();
  }
}
