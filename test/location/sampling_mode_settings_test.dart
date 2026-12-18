import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_walk_app/location/sampling_mode.dart';
import 'package:flutter_walk_app/location/sampling_mode_settings.dart';

class _ThrowingStorage implements SamplingModeStorage {
  _ThrowingStorage({this.failRead = false, this.failWrite = false});

  final bool failRead;
  final bool failWrite;

  @override
  Future<String?> read() async {
    if (failRead) throw StateError('读取失败');
    return null;
  }

  @override
  Future<void> write(String value) async {
    if (failWrite) throw StateError('写入失败');
  }
}

void main() {
  group('load', () {
    test('什么都没保存过：标准模式', () async {
      final s = SamplingModeSettings(MemorySamplingStorage());
      await s.load();

      expect(s.mode, WalkSamplingMode.standard);
    });

    test('读出保存过的模式，并通知监听者', () async {
      final s = SamplingModeSettings(MemorySamplingStorage('precise'));
      var notified = 0;
      s.addListener(() => notified++);

      await s.load();

      expect(s.mode, WalkSamplingMode.precise);
      expect(notified, 1);
    });

    test('保存的值不认识：回到标准，不通知', () async {
      final s = SamplingModeSettings(MemorySamplingStorage('turbo'));
      var notified = 0;
      s.addListener(() => notified++);

      await s.load();

      expect(s.mode, WalkSamplingMode.standard);
      expect(notified, 0);
    });

    test('读取失败：不抛异常，使用标准模式', () async {
      final s = SamplingModeSettings(_ThrowingStorage(failRead: true));

      await s.load();

      expect(s.mode, WalkSamplingMode.standard);
    });
  });

  group('setMode', () {
    test('写入存储、更新当前值、通知监听者', () async {
      final storage = MemorySamplingStorage();
      final s = SamplingModeSettings(storage);
      var notified = 0;
      s.addListener(() => notified++);

      await s.setMode(WalkSamplingMode.saver);

      expect(s.mode, WalkSamplingMode.saver);
      expect(storage.value, 'saver');
      expect(notified, 1);
    });

    test('选中当前模式：不写入也不通知', () async {
      final storage = MemorySamplingStorage();
      final s = SamplingModeSettings(storage);
      var notified = 0;
      s.addListener(() => notified++);

      await s.setMode(WalkSamplingMode.standard);

      expect(storage.value, isNull);
      expect(notified, 0);
    });

    test('写入失败：抛出异常，当前值不变，不通知', () async {
      final s = SamplingModeSettings(_ThrowingStorage(failWrite: true));
      var notified = 0;
      s.addListener(() => notified++);

      await expectLater(
        s.setMode(WalkSamplingMode.precise),
        throwsA(isA<StateError>()),
      );

      expect(s.mode, WalkSamplingMode.standard);
      expect(notified, 0);
    });

    test('保存后重新创建，能读回同一个模式', () async {
      final storage = MemorySamplingStorage();
      await SamplingModeSettings(storage).setMode(WalkSamplingMode.saver);

      final again = SamplingModeSettings(storage);
      await again.load();

      expect(again.mode, WalkSamplingMode.saver);
    });
  });
}
