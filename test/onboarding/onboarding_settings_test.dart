import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/onboarding/onboarding_settings.dart';

class _BrokenStorage implements OnboardingStorage {
  @override
  Future<int?> readVersion() async => throw StateError('读不出来');

  @override
  Future<void> writeVersion(int version) async => throw StateError('写不进去');
}

void main() {
  test('还没读取时：没完成', () {
    expect(OnboardingSettings(MemoryOnboardingStorage()).completed, isFalse);
  });

  test('第一次打开（存储里没有值）：没完成', () async {
    final s = OnboardingSettings(MemoryOnboardingStorage());
    await s.load();
    expect(s.completed, isFalse);
  });

  test('看过当前这一版：完成', () async {
    final s = OnboardingSettings(MemoryOnboardingStorage(kOnboardingVersion));
    await s.load();
    expect(s.completed, isTrue);
  });

  test('只看过旧版引导：要再看一次', () async {
    final s = OnboardingSettings(MemoryOnboardingStorage(kOnboardingVersion - 1));
    await s.load();
    expect(s.completed, isFalse);
  });

  test('读取失败：按没看过处理，不抛异常', () async {
    final s = OnboardingSettings(_BrokenStorage());
    await s.load();
    expect(s.completed, isFalse);
  });

  test('完成引导：写入版本号并通知', () async {
    final storage = MemoryOnboardingStorage();
    final s = OnboardingSettings(storage);
    var notified = 0;
    s.addListener(() => notified++);

    await s.markCompleted();

    expect(s.completed, isTrue);
    expect(storage.value, kOnboardingVersion);
    expect(notified, 1);
  });

  test('写入失败也放用户进 App，不卡在引导里', () async {
    final s = OnboardingSettings(_BrokenStorage());
    await s.markCompleted();
    expect(s.completed, isTrue);
  });

  test('重复完成不会重复通知', () async {
    final s = OnboardingSettings(MemoryOnboardingStorage());
    var notified = 0;
    s.addListener(() => notified++);
    await s.markCompleted();
    await s.markCompleted();
    expect(notified, 1);
  });
}
