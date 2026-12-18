import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 引导的版本号。以后引导加了重要的新内容，把它加一，老用户会再看一次。
const int kOnboardingVersion = 1;

/// 「看过哪一版引导」的存储。抽成接口，测试时用内存实现。
abstract interface class OnboardingStorage {
  Future<int?> readVersion();
  Future<void> writeVersion(int version);
}

class SharedPreferencesOnboardingStorage implements OnboardingStorage {
  const SharedPreferencesOnboardingStorage();

  static const String key = 'onboarding_version';

  @override
  Future<int?> readVersion() async =>
      (await SharedPreferences.getInstance()).getInt(key);

  @override
  Future<void> writeVersion(int version) async {
    final ok = await (await SharedPreferences.getInstance()).setInt(
      key,
      version,
    );
    if (!ok) throw StateError('引导状态没能写入本机存储');
  }
}

class MemoryOnboardingStorage implements OnboardingStorage {
  MemoryOnboardingStorage([this.value]);

  int? value;

  @override
  Future<int?> readVersion() async => value;

  @override
  Future<void> writeVersion(int version) async => value = version;
}

/// 首次引导有没有完成。
class OnboardingSettings extends ChangeNotifier {
  OnboardingSettings(this._storage);

  final OnboardingStorage _storage;
  bool _completed = false;

  bool get completed => _completed;

  /// App 启动时读取一次。读取失败按「没看过」处理：多看一次引导没有坏处。
  Future<void> load() async {
    var done = false;
    try {
      done = ((await _storage.readVersion()) ?? 0) >= kOnboardingVersion;
    } catch (error) {
      debugPrint('读取引导状态失败：$error');
    }
    if (done == _completed) return;
    _completed = done;
    notifyListeners();
  }

  /// 完成引导。写入失败也放用户进 App，只是下次启动会再看一次。
  Future<void> markCompleted() async {
    try {
      await _storage.writeVersion(kOnboardingVersion);
    } catch (error) {
      debugPrint('保存引导状态失败：$error');
    }
    if (_completed) return;
    _completed = true;
    notifyListeners();
  }
}
